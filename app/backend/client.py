# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 sardor-io
"""Drayver bilan aloqa interfeysi.

UI hech qachon drayverga to'g'ridan-to'g'ri murojaat qilmaydi: QML → DriverBackend → DriverClient.
Haqiqiy drayverni ulash uchun `DriverClient` dan meros olib, metodlarini amalga oshiring
(sysfs, D-Bus, CLI — qaysi bo'lsa) va `app/backend/__init__.py` dagi `make_client("driver")` ga qo'shing.
Batafsil: BACKEND.md.
"""


class DriverClient:
    """Abstrakt drayver mijozi. Barcha qiymatlar UI birliklarida (RPM, °C, %).

    Barcha metodlar DriverBackend ning alohida fon oqimida chaqiriladi (UI oqimi kutmaydi); bir vaqtda faqat bittasi.
    Xatoda istisno ko'tarish mumkin — DriverBackend uni yutadi (UI dagi optimistik qiymat qoladi).
    """

    # --- Imkoniyatlar ----------------------------------------------------------
    def gfe_installed(self) -> bool:
        """GeForce Experience o'rnatilganmi (sarlavhadagi GFE tugmasi)."""
        return False

    def lcd_overdrive_supported(self) -> bool:
        """Ekran LCD Overdrive ni qo'llaydimi (sozlamalardagi qator)."""
        raise NotImplementedError

    # --- Boshlang'ich holat ------------------------------------------------------
    def read_state(self) -> dict:
        """Drayverdagi joriy sozlamalar. Kalitlar DriverBackend xususiyat nomlari bilan bir xil
        (fanMode, coolBoost, cpuFanAuto, gpuFanAuto, cpuFanLevel, gpuFanLevel, powerPlanAc,
        powerPlanBattery, stickyKeys, winMenuKey, lcdOverdrive, backlightTimeout, lightingMode,
        keyboardBrightness, zoneColors, zoneEnabled, lightEffect, lightSpeed, lightDirection,
        dynamicColor, soundMode). Berilmagan kalitlar standart qiymatda qoladi."""
        raise NotImplementedError

    # --- Sensorlar (davriy) ----------------------------------------------------
    def read_fans(self) -> tuple:
        """(cpu_rpm, gpu_rpm) — butun sonlar. Har 5 s chaqiriladi (§3.2)."""
        raise NotImplementedError

    def read_sensors(self) -> dict:
        """{"cpuTemp": int °C, "cpuLoad": int %, "gpuIdle": bool, "gpuTemp": int|None, "gpuLoad": int|None}.
        Har 4 s chaqiriladi (§4.2). gpuIdle=True bo'lsa gpuTemp/gpuLoad None."""
        raise NotImplementedError

    def read_power_source(self) -> str:
        """"ac" yoki "battery"."""
        raise NotImplementedError

    # --- Boshqaruv ---------------------------------------------------------------
    def set_fan_mode(self, mode: str) -> None:
        """"auto" | "max" | "custom"."""
        raise NotImplementedError

    def set_cool_boost(self, on: bool) -> None:
        raise NotImplementedError

    def set_fan_custom(self, fan: str, auto: bool, level: int) -> None:
        """Custom rejim: fan "cpu"|"gpu", auto — Auto tumbleri, level 0–10 (×10%)."""
        raise NotImplementedError

    def set_power_plan(self, source: str, plan: str) -> None:
        """source "ac"|"battery", plan "saver"|"balance"|"performance"."""
        raise NotImplementedError

    def set_setting(self, name: str, value) -> None:
        """Sozlamalar: "stickyKeys", "winMenuKey", "lcdOverdrive", "backlightTimeout" (bool)."""
        raise NotImplementedError

    def set_lighting(self, state: dict) -> None:
        """Yoritgichning to'liq holati (har o'zgarishda): lightingMode, keyboardBrightness (1–5),
        zoneColors (4× "#rrggbb"), zoneEnabled (4× bool), lightEffect, lightSpeed (1–9),
        lightDirection ("left"|"right"), dynamicColor ("#rrggbb")."""
        raise NotImplementedError

    def set_sound_mode(self, mode: str) -> None:
        """DTS: "shooter"|"rpg"|"strategy"|"movies"|"music"|"voice"|"automatic"|"custom"."""
        raise NotImplementedError


class FakeDriverClient(DriverClient):
    """Xotirada ishlaydigan soxta drayver — DriverBackend ni drayversiz tekshirish uchun.
    Qiymatlar MockBackend.qml bilan bir xil (01-skrinshot holati)."""

    CPU_IDLE, GPU_IDLE, CPU_MAX, GPU_MAX = 1554, 1851, 4918, 5769

    def __init__(self):
        self.state = {}
        self.calls = []          # (metod, argumentlar) — testlar uchun

    def gfe_installed(self):
        return False

    def lcd_overdrive_supported(self):
        return True

    def read_state(self):
        return dict(self.state)

    def _rpm(self, auto, level, idle, mx):
        mode = self.state.get("fanMode", "auto")
        if mode == "max":
            return mx
        if mode == "custom" and not auto:
            return round(mx * level / 10)
        return idle + 800 if self.state.get("coolBoost") else idle

    def read_fans(self):
        s = self.state
        return (self._rpm(s.get("cpuFanAuto", True), s.get("cpuFanLevel", 4), self.CPU_IDLE, self.CPU_MAX),
                self._rpm(s.get("gpuFanAuto", True), s.get("gpuFanLevel", 4), self.GPU_IDLE, self.GPU_MAX))

    def read_sensors(self):
        return {"cpuTemp": 54, "cpuLoad": 16, "gpuIdle": True, "gpuTemp": None, "gpuLoad": None}

    def read_power_source(self):
        return "ac"

    def set_fan_mode(self, mode):
        self.calls.append(("set_fan_mode", mode)); self.state["fanMode"] = mode

    def set_cool_boost(self, on):
        self.calls.append(("set_cool_boost", on)); self.state["coolBoost"] = on

    def set_fan_custom(self, fan, auto, level):
        self.calls.append(("set_fan_custom", fan, auto, level))
        self.state[f"{fan}FanAuto"] = auto
        self.state[f"{fan}FanLevel"] = level

    def set_power_plan(self, source, plan):
        self.calls.append(("set_power_plan", source, plan))
        self.state["powerPlanAc" if source == "ac" else "powerPlanBattery"] = plan

    def set_setting(self, name, value):
        self.calls.append(("set_setting", name, value)); self.state[name] = value

    def set_lighting(self, state):
        self.calls.append(("set_lighting", dict(state))); self.state.update(state)

    def set_sound_mode(self, mode):
        self.calls.append(("set_sound_mode", mode)); self.state["soundMode"] = mode
