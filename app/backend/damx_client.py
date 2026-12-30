# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 sardor-io
"""DAMX demoni orqali haqiqiy drayver mijozi (linuwu_sense 25.701).

Power Plan — power-profiles-daemon (powerprofilesctl): AN515-55 da BIOS platform_profile I/O xato beradi.

Yozish — DAMX-Daemon ning /run/DAMX.sock unix soketi (JSON {"command", "params"}; root kerak emas).
O'qish — sysfs: fan RPM va haroratlar hwmon dan, yuklanish /proc/stat dan, GPU nvidia-smi dan.
Linux da ekvivalenti yo'q sozlamalar (Sticky Keys, Win/Menu, DTS, CoolBoost) faqat shu yerda saqlanadi.
"""
import json
import os
import socket
import subprocess
from pathlib import Path

from .client import DriverClient

SOCKET = "/run/DAMX.sock"
STATE_FILE = Path(os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config")) / "NitroSenseUI" / "damx.json"

PLAN_TO_PROFILE = {"saver": "low-power", "balance": "balanced", "performance": "performance"}
PLAN_TO_PPD = {"saver": "power-saver", "balance": "balanced", "performance": "performance"}
PPD_TO_PLAN = {v: k for k, v in PLAN_TO_PPD.items()}
PROFILE_TO_PLAN = {"low-power": "saver", "quiet": "saver", "balanced": "balance",
                   "balanced-performance": "performance", "performance": "performance"}
# four_zone_mode rejimlari: 0 static, 1 breathing, 2 neon, 3 wave, 4 shifting, 5 zoom
EFFECT_TO_MODE = {"breathing": 1, "neon": 2, "wave": 3, "shifting": 4, "zoom": 5}
MODE_TO_EFFECT = {v: k for k, v in EFFECT_TO_MODE.items()}
DIRECTION = {"left": 1, "right": 2}        # 1 — o'ngdan chapga, 2 — chapdan o'ngga


def _hwmon(name):
    for h in Path("/sys/class/hwmon").iterdir():
        try:
            if (h / "name").read_text().strip() == name:
                return h
        except OSError:
            pass
    return None


def _read_int(path, default=0):
    try:
        return int(Path(path).read_text().strip())
    except (OSError, ValueError):
        return default


class DamxClient(DriverClient):
    def __init__(self, sock=SOCKET):
        self._sock = sock
        self._acer = _hwmon("acer")
        self._coretemp = _hwmon("coretemp")
        self._cpu_prev = None
        self._source = None
        self._features = []
        self._local = {"cpuFanAuto": True, "gpuFanAuto": True, "cpuFanLevel": 4, "gpuFanLevel": 4,
                       "fanMode": "auto", "coolBoost": False, "powerPlanAc": "balance",
                       "powerPlanBattery": "balance", "stickyKeys": False, "winMenuKey": True,
                       "soundMode": "shooter", "zoneColors": None, "zoneEnabled": [True] * 4}
        try:
            self._local.update(json.loads(STATE_FILE.read_text()))
        except (OSError, ValueError):
            pass

    # --- yordamchi ------------------------------------------------------------
    def _call(self, command, **params):
        with socket.socket(socket.AF_UNIX) as s:
            s.settimeout(5)
            s.connect(self._sock)
            s.sendall(json.dumps({"command": command, "params": params}).encode())
            data = b""
            while True:
                chunk = s.recv(65536)
                if not chunk:
                    break
                data += chunk
                try:
                    reply = json.loads(data)
                    break
                except ValueError:
                    continue
            else:
                reply = json.loads(data)
        if not reply.get("success"):
            raise RuntimeError(f"DAMX {command}: {reply.get('error')}")
        return reply.get("data")

    def _save(self, **kw):
        self._local.update(kw)
        try:
            STATE_FILE.parent.mkdir(parents=True, exist_ok=True)
            STATE_FILE.write_text(json.dumps(self._local, indent=1))
        except OSError as e:
            print(f"damx: {STATE_FILE}: {e}")

    # --- imkoniyatlar ---------------------------------------------------------
    def lcd_overdrive_supported(self):
        if not self._features:
            self._features = self._call("get_supported_features").get("available_features", [])
        return "lcd_override" in self._features

    # --- boshlang'ich holat ---------------------------------------------------
    def read_state(self):
        d = self._call("get_all_settings")
        self._features = d.get("available_features", [])
        L = self._local
        st = {k: L[k] for k in ("cpuFanAuto", "gpuFanAuto", "cpuFanLevel", "gpuFanLevel", "coolBoost",
                                "powerPlanAc", "powerPlanBattery", "stickyKeys", "winMenuKey", "soundMode")}

        # Fanlar: 0 — avtomatik, 100 — maksimal, boshqasi — foiz
        fs = d.get("fan_speed") or {}
        cpu, gpu = int(fs.get("cpu", 0) or 0), int(fs.get("gpu", 0) or 0)
        if cpu == 0 and gpu == 0:
            st["fanMode"] = "custom" if L["fanMode"] == "custom" else "auto"
        elif cpu == 100 and gpu == 100 and L["fanMode"] != "custom":
            st["fanMode"] = "max"
        else:
            st["fanMode"] = "custom"
            st.update(cpuFanAuto=cpu == 0, gpuFanAuto=gpu == 0)
            if cpu:
                st["cpuFanLevel"] = round(cpu / 10)
            if gpu:
                st["gpuFanLevel"] = round(gpu / 10)
            L.update({k: st[k] for k in ("cpuFanAuto", "gpuFanAuto", "cpuFanLevel", "gpuFanLevel")})

        # Joriy ish rejimi — joriy quvvat manbaining rejasi
        prof = self._ppd_get()
        plan = PPD_TO_PLAN.get(prof) or PROFILE_TO_PLAN.get((d.get("thermal_profile") or {}).get("current"))
        if plan:
            st["powerPlanAc" if self.read_power_source() == "ac" else "powerPlanBattery"] = plan

        if "backlight_timeout" in d:
            st["backlightTimeout"] = str(d["backlight_timeout"]) == "1"
        # lcd_override AN515-55 da doim -1 qaytaradi (holatni bilmaydi) — unda saqlanganini olamiz
        lcd = str(d.get("lcd_override", "-1"))
        st["lcdOverdrive"] = lcd == "1" if lcd in ("0", "1") else bool(L.get("lcdOverdrive", False))

        # Yoritgich
        try:
            fz = [int(x) for x in str(d.get("four_zone_mode", "")).split(",")]
            pz = str(d.get("per_zone_mode", "")).split(",")
            mode = fz[0]
            # Ikkala rejimning saqlangan sozlamalari ham beriladi — rejim almashganda yo'qolmasin
            if L.get("zoneColors"):
                st.update(zoneColors=list(L["zoneColors"]), zoneEnabled=list(L.get("zoneEnabled") or [True] * 4))
            for k in ("lightEffect", "lightSpeed", "lightDirection", "dynamicColor"):
                if k in L:
                    st[k] = L[k]
            if mode == 0:
                bright = int(pz[4]) if len(pz) > 4 else fz[2]
                hw = ["#" + c.lower() for c in pz[:4]]
                saved = L.get("zoneColors") or hw
                enabled = list(L.get("zoneEnabled") or [True] * 4)
                # o'chirilgan zona qora yoziladi — asl rangni saqlangandan olamiz
                colors = [saved[i] if hw[i] == "#000000" and not enabled[i] else hw[i] for i in range(4)]
                enabled = [not (hw[i] == "#000000" and not enabled[i]) for i in range(4)]
                st.update(lightingMode="static", zoneColors=colors, zoneEnabled=enabled)
            else:
                bright = fz[2]
                effect = MODE_TO_EFFECT.get(mode, "wave")
                st["lightingMode"] = "dynamic"
                # Drayver ba'zi effektlarda tezlik/yo'nalish/rangni qaytarmaydi (0 beradi) — effekt
                # saqlangani bilan bir xil bo'lsa saqlangan qiymatlar to'g'ri, aks holda drayverdagini olamiz
                if L.get("lightEffect") != effect:
                    st.update(lightEffect=effect, lightSpeed=max(1, min(9, fz[1])),
                              lightDirection="right" if fz[3] == 2 else "left")
                    if any(fz[4:7]):
                        st["dynamicColor"] = "#%02x%02x%02x" % tuple(fz[4:7])
            st["keyboardBrightness"] = 1 if bright <= 0 else max(2, min(5, round(bright / 25) + 1))
        except (ValueError, IndexError):
            pass
        return st

    # --- ish rejimi -----------------------------------------------------------
    @staticmethod
    def _ppd_get():
        try:
            return subprocess.run(["powerprofilesctl", "get"], capture_output=True, text=True,
                                  timeout=3).stdout.strip()
        except (OSError, subprocess.TimeoutExpired):
            return None

    def _apply_plan(self, plan):
        try:
            r = subprocess.run(["powerprofilesctl", "set", PLAN_TO_PPD[plan]], capture_output=True,
                               text=True, timeout=5)
            if r.returncode == 0:
                return
            err = r.stderr.strip()
        except (OSError, subprocess.TimeoutExpired) as e:
            err = str(e)
        try:                           # power-profiles-daemon yo'q bo'lsa — BIOS profili
            self._call("set_thermal_profile", profile=PLAN_TO_PROFILE[plan])
        except Exception as e:  # noqa: BLE001
            raise RuntimeError(f"powerprofilesctl: {err}; {e}") from None

    # --- sensorlar ------------------------------------------------------------
    def read_fans(self):
        if self._acer is None:
            raise NotImplementedError
        return _read_int(self._acer / "fan1_input"), _read_int(self._acer / "fan2_input")

    def _cpu_load(self):
        with open("/proc/stat") as f:
            v = [int(x) for x in f.readline().split()[1:]]
        idle, total = v[3] + v[4], sum(v[:8])
        prev, self._cpu_prev = self._cpu_prev, (idle, total)
        if prev is None or total == prev[1]:
            return 0
        return round(100 * (1 - (idle - prev[0]) / (total - prev[1])))

    def _gpu(self):
        for dev in Path("/sys/bus/pci/devices").iterdir():
            try:
                if (dev / "vendor").read_text().strip() == "0x10de" and (dev / "class").read_text().startswith("0x03"):
                    if (dev / "power" / "runtime_status").read_text().strip() == "suspended":
                        return None
                    break
            except OSError:
                pass
        else:
            return None
        try:
            out = subprocess.run(["nvidia-smi", "--query-gpu=temperature.gpu,utilization.gpu",
                                  "--format=csv,noheader,nounits"], capture_output=True, text=True, timeout=3)
            t, u = (int(x) for x in out.stdout.strip().splitlines()[0].split(","))
            return t, u
        except (OSError, ValueError, IndexError, subprocess.TimeoutExpired):
            return None

    def read_sensors(self):
        cpu_t = _read_int(self._coretemp / "temp1_input") // 1000 if self._coretemp else 0
        gpu = self._gpu()
        return {"cpuTemp": cpu_t, "cpuLoad": self._cpu_load(), "gpuIdle": gpu is None,
                "gpuTemp": gpu[0] if gpu else None, "gpuLoad": gpu[1] if gpu else None}

    def read_power_source(self):
        src = "ac"
        for ps in Path("/sys/class/power_supply").iterdir():
            try:
                if (ps / "type").read_text().strip() == "Mains":
                    src = "ac" if _read_int(ps / "online") == 1 else "battery"
                    break
            except OSError:
                pass
        if self._source is not None and src != self._source:
            # manba almashdi — shu manbaning rejasini qo'llaymiz
            plan = self._local["powerPlanAc" if src == "ac" else "powerPlanBattery"]
            try:
                self._apply_plan(plan)
            except Exception as e:  # noqa: BLE001
                print(f"damx: {e}")
        self._source = src
        return src

    # --- boshqaruv -------------------------------------------------------------
    def _apply_fans(self):
        L = self._local
        mode = L["fanMode"]
        if mode == "max":
            cpu = gpu = 100
        elif mode == "custom":
            cpu = 0 if L["cpuFanAuto"] else max(10, L["cpuFanLevel"] * 10)
            gpu = 0 if L["gpuFanAuto"] else max(10, L["gpuFanLevel"] * 10)
        else:
            cpu = gpu = 0
        self._call("set_fan_speed", cpu=cpu, gpu=gpu)

    def set_fan_mode(self, mode):
        self._save(fanMode=mode, coolBoost=mode == "auto" or (mode != "max" and self._local["coolBoost"]))
        self._apply_fans()

    def set_cool_boost(self, on):
        self._save(coolBoost=on)      # Linux drayverida CoolBoost yo'q — faqat holat saqlanadi

    def set_fan_custom(self, fan, auto, level):
        self._save(**{f"{fan}FanAuto": auto, f"{fan}FanLevel": level})
        if self._local["fanMode"] == "custom":
            self._apply_fans()

    def set_power_plan(self, source, plan):
        self._save(**{"powerPlanAc" if source == "ac" else "powerPlanBattery": plan})
        if source == (self._source or self.read_power_source()):
            self._apply_plan(plan)

    def set_setting(self, name, value):
        if name == "backlightTimeout":
            self._call("set_backlight_timeout", enabled=bool(value))
        elif name == "lcdOverdrive":
            self._call("set_lcd_override", enabled=bool(value))
            self._save(lcdOverdrive=bool(value))
        else:
            self._save(**{name: value})

    def set_lighting(self, state):
        b = state["keyboardBrightness"]
        bright = 0 if b <= 1 else (b - 1) * 25
        if state["lightingMode"] == "static":
            colors, enabled = state["zoneColors"], state["zoneEnabled"]
            self._save(zoneColors=list(colors), zoneEnabled=list(enabled))
            z = [colors[i].lstrip("#").lower() if enabled[i] else "000000" for i in range(4)]
            self._call("set_per_zone_mode", zone1=z[0], zone2=z[1], zone3=z[2], zone4=z[3], brightness=bright)
        else:
            self._save(lightEffect=state["lightEffect"], lightSpeed=int(state["lightSpeed"]),
                       lightDirection=state["lightDirection"], dynamicColor=state["dynamicColor"])
            c = state["dynamicColor"].lstrip("#")
            self._call("set_four_zone_mode", mode=EFFECT_TO_MODE.get(state["lightEffect"], 3),
                       speed=int(state["lightSpeed"]), brightness=bright,
                       direction=DIRECTION.get(state["lightDirection"], 1),
                       red=int(c[0:2], 16), green=int(c[2:4], 16), blue=int(c[4:6], 16))

    def set_sound_mode(self, mode):
        self._save(soundMode=mode)    # DTS Linux da yo'q — faqat holat saqlanadi
