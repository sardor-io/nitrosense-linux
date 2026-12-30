# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 sardor-io
"""DriverBackend — QML `backend` obyekti, MockBackend.qml bilan aynan bir xil API (BACKEND.md).

Xususiyatlar PROPS jadvalidan dinamik yaratiladi (har biriga <nom>Changed signali).
Drayverga murojaat faqat DriverClient orqali va faqat alohida oqimda (_DriverWorker): UI oqimi hech qachon
drayverni kutmaydi. Setterlar qiymatni darhol (optimistik) o'rnatadi va drayver chaqiruvini navbatga qo'yadi;
o'qish natijalari UI oqimiga `_result` signali orqali qaytadi. Faqat UI ga tegishli holat (°C/°F,
Recent ranglar, "Don't remind") QSettings da saqlanadi.
"""
import math
import threading
import time
from collections import OrderedDict

from PySide6.QtCore import QCoreApplication, Property, QObject, QSettings, QTimer, Signal, Slot
from PySide6.QtGui import QColor

HISTORY_LENGTH = 720          # 720 nuqta × 4 s (§4.2)
FAN_INTERVAL_MS = 5000        # RPM yangilanishi (§3.2)
SAMPLE_INTERVAL_MS = 4000     # grafik nuqtasi (§4.2)

# nom: (Qt turi, standart qiymat) — MockBackend.qml bilan bir xil
PROPS = {
    "frozen": (bool, False),
    # Fanlar (§3)
    "fanMode": (str, "auto"), "coolBoost": (bool, False),
    "cpuFanRpm": (int, 0), "gpuFanRpm": (int, 0),
    "cpuFanAuto": (bool, True), "gpuFanAuto": (bool, True),
    "cpuFanLevel": (int, 4), "gpuFanLevel": (int, 4),
    "cpuFanMaxRpm": (int, 4918), "gpuFanMaxRpm": (int, 5769),
    "cpuFanIdleRpm": (int, 1554), "gpuFanIdleRpm": (int, 1851),
    # Tizim / sozlamalar (§2, §5)
    "gfeInstalled": (bool, False),
    "stickyKeys": (bool, False), "winMenuKey": (bool, True),
    "lcdOverdriveSupported": (bool, True), "lcdOverdrive": (bool, False),
    "lcdReminderDismissed": (bool, False), "backlightTimeout": (bool, True),
    # Yoritgich (§7)
    "lightingMode": (str, "static"), "keyboardBrightness": (int, 5),
    "zoneColors": ("QVariantList", ["#ff0000"] * 4), "zoneEnabled": ("QVariantList", [True] * 4),
    "lightEffect": (str, "wave"), "lightSpeed": (int, 5), "lightDirection": (str, "left"),
    "dynamicColor": (QColor, QColor("#ff0000")), "recentColors": ("QVariantList", []),
    # Ovoz (§6)
    "soundMode": (str, "shooter"),
    # Monitoring (§4.2)
    "temperatureUnit": (str, "C"),
    "cpuTemp": (int, 0), "cpuTempMin": (int, 0), "cpuTempMax": (int, 0), "cpuLoad": (int, 0),
    "gpuIdle": (bool, True), "gpuTemp": ("QVariant", None), "gpuTempMin": ("QVariant", None),
    "gpuTempMax": ("QVariant", None), "gpuLoad": ("QVariant", None),
    "historyLength": (int, HISTORY_LENGTH),
    "cpuTempHistory": ("QVariantList", []), "cpuLoadHistory": ("QVariantList", []),
    "gpuTempHistory": ("QVariantList", []), "gpuLoadHistory": ("QVariantList", []),
    "lastSampleTime": (float, 0.0),
    # Power Plan (§4.1)
    "powerSource": (str, "ac"), "powerPlanAc": (str, "balance"), "powerPlanBattery": (str, "balance"),
    "powerPlan": (str, "balance"),
}

LIGHTING_KEYS = ("lightingMode", "keyboardBrightness", "zoneColors", "zoneEnabled",
                 "lightEffect", "lightSpeed", "lightDirection", "dynamicColor")
PERSISTED = ("temperatureUnit", "recentColors", "lcdReminderDismissed")


def _make_property(name, typ, notify):
    def getter(self):
        return self._values[name]

    def setter(self, value):
        self._set(name, value)

    return Property(typ, getter, setter, notify=notify)


class _DriverWorker:
    """Drayver chaqiruvlari uchun bitta fon oqimi. Navbat kalit bo'yicha birlashtiriladi: bir kalitning
    yangi topshirig'i eskisini almashtiradi va oxiriga o'tadi (slayder sudralganda sekin drayverda
    navbat o'smaydi, oxirgi qiymat yutadi). Bir oqim — yozishlar tartibi saqlanadi."""

    def __init__(self, deliver):
        self._deliver = deliver          # deliver(key, result) — fon oqimidan chaqiriladi (Qt signal emit)
        self._queue = OrderedDict()
        self._cv = threading.Condition()
        self._busy = False
        self._stopped = False
        # daemon: ilova yopilganda osilgan drayver chaqiruvi jarayonni ushlab turmasin
        self._thread = threading.Thread(target=self._run, name="nitro-driver", daemon=True)
        self._thread.start()

    def submit(self, key, fn):
        with self._cv:
            self._queue.pop(key, None)
            self._queue[key] = fn
            self._cv.notify()

    def wait_idle(self, timeout=5.0):
        """Navbat bo'shab, joriy chaqiruv tugaguncha kutadi (testlar va grab uchun)."""
        with self._cv:
            return self._cv.wait_for(lambda: not self._queue and not self._busy, timeout)

    def stop(self):
        with self._cv:
            self._stopped = True
            self._queue.clear()
            self._cv.notify_all()

    def _run(self):
        while True:
            with self._cv:
                self._cv.wait_for(lambda: self._queue or self._stopped)
                if self._stopped:
                    return
                key, fn = self._queue.popitem(last=False)
                self._busy = True
            try:
                result = fn()
                if result is not None:
                    self._deliver(key, result)
            finally:
                with self._cv:
                    self._busy = False
                    self._cv.notify_all()


class _DriverBackendImpl(QObject):
    """Mantiq va QML metodlari; xususiyatlar va signallar quyida DriverBackend yaratilganda qo'shiladi."""

    def __init__(self, client, parent=None, frozen=False, settings=None):
        QObject.__init__(self, parent)
        self._client = client
        self._values = {n: (list(d) if isinstance(d, list) else d) for n, (_, d) in PROPS.items()}
        self._values["frozen"] = frozen
        self._settings = settings if settings is not None else QSettings("NitroSenseUI", "NitroSenseUI")
        for key in PERSISTED:
            v = self._settings.value(key)
            if v is not None:
                self._values[key] = self._coerce(key, v)

        self._ready = False              # boshlang'ich holat drayverdan kelguncha
        self._update_plan()

        # Natijalar fon oqimidan signal orqali keladi — Qt ularni UI oqimiga navbat bilan yetkazadi
        self._result.connect(self._on_result)
        self._worker = _DriverWorker(lambda key, r: self._result.emit(key, r))
        app = QCoreApplication.instance()
        if app is not None:
            app.aboutToQuit.connect(self._worker.stop)

        self._fan_timer = QTimer(self, interval=FAN_INTERVAL_MS, timeout=self._poll_fans)
        self._sample_timer = QTimer(self, interval=SAMPLE_INTERVAL_MS, timeout=self._sample)
        self.frozenChanged.connect(self._apply_frozen)
        self._apply_frozen()
        self._submit("init", self._read_init)

    # --- fon oqimi (faqat drayver; self._values ga tegmaydi) -----------------------
    def _submit(self, key, fn, *args):
        """Drayver chaqiruvini fon oqimiga qo'yadi. args UI oqimida olinadi (holat nusxasi)."""
        self._worker.submit(key, lambda: self._safe(fn, *args))

    def _read_init(self):
        c = self._client
        return {"gfe": self._safe(c.gfe_installed), "lcd": self._safe(c.lcd_overdrive_supported),
                "state": self._safe(c.read_state), "fans": self._safe(c.read_fans),
                "sensors": self._read_sensors_raw()}

    def _read_sensors_raw(self):
        s = self._safe(self._client.read_sensors)
        if not isinstance(s, dict):
            return None
        return {"sensors": s, "source": self._safe(self._client.read_power_source)}

    def wait_idle(self, timeout=5.0):
        """Barcha navbatdagi drayver chaqiruvlari bajarilib, natijalari UI ga qo'llanguncha kutadi.
        Faqat testlar/grab uchun — oddiy ishda UI hech qachon drayverni kutmaydi."""
        done = self._worker.wait_idle(timeout)
        QCoreApplication.sendPostedEvents(self)
        return done

    # --- natijalar (UI oqimi) --------------------------------------------------------
    @Slot(str, object)
    def _on_result(self, key, r):
        try:
            if key == "init":
                self._apply_init(r)
            elif key == "fans":
                self._apply_fans(r)
            elif key == "sample":
                if self._apply_sensors(r):
                    self._push_sample()
        except Exception as e:                     # noto'g'ri drayver javobi UI ni yiqitmasin
            print(f"backend: {key}: {e}")

    def _apply_init(self, r):
        if r.get("gfe") is not None:
            self._set("gfeInstalled", bool(r["gfe"]))
        if r.get("lcd") is not None:
            self._set("lcdOverdriveSupported", bool(r["lcd"]))
        state = r.get("state")
        if isinstance(state, dict):
            for k, v in state.items():
                if k in PROPS and k not in PERSISTED:
                    try:
                        self._set(k, v)
                    except (TypeError, ValueError) as e:
                        print(f"backend: read_state {k}: {e}")
        self._update_plan()
        for apply, part in ((self._apply_fans, "fans"), (self._apply_sensors, "sensors")):
            try:
                apply(r.get(part))
            except Exception as e:  # noqa: BLE001
                print(f"backend: init {part}: {e}")
        self._ready = True
        self._seed_history()

    # --- ichki --------------------------------------------------------------
    def _coerce(self, name, value):
        typ = PROPS[name][0]
        if typ is bool:
            return value in (True, "true", "1", 1)
        if typ is int:
            return int(value)
        if typ is float:
            return float(value)
        if typ is QColor:
            return QColor(value)
        if typ == "QVariantList":
            return list(value) if isinstance(value, (list, tuple)) else ([] if value in (None, "") else [value])
        return value

    def _set(self, name, value):
        value = self._coerce(name, value)
        if self._values.get(name) == value:
            return
        self._values[name] = value
        getattr(self, name + "Changed").emit()
        if name in PERSISTED:
            self._settings.setValue(name, value if not isinstance(value, list) else list(value))
        if name in ("powerSource", "powerPlanAc", "powerPlanBattery"):
            self._update_plan()

    def _update_plan(self):
        v = self._values
        self._set("powerPlan", v["powerPlanAc"] if v["powerSource"] == "ac" else v["powerPlanBattery"])

    @staticmethod
    def _safe(fn, *args):
        try:
            return fn(*args)
        except NotImplementedError:
            return None
        except Exception as e:                     # drayver xatosi UI ni yiqitmasin
            print(f"backend: {getattr(fn, '__name__', fn)}: {e}")
            return None

    def _apply_frozen(self):
        frozen = self._values["frozen"]
        for t in (self._fan_timer, self._sample_timer):
            t.stop() if frozen else t.start()
        if frozen and self._ready and len(self._values["cpuTempHistory"]) <= 1:
            self._seed_history()      # MockBackend bilan bir xil barqaror tarix (grab/test); to'plangan tarix saqlanadi

    def _poll_fans(self):
        self._submit("fans", self._client.read_fans)

    def _apply_fans(self, r):
        if r:
            self._set("cpuFanRpm", r[0])
            self._set("gpuFanRpm", r[1])

    def _apply_sensors(self, r):
        if not r:
            return False
        s = r["sensors"]
        v = self._values
        self._set("cpuTemp", s["cpuTemp"])
        self._set("cpuLoad", s["cpuLoad"])
        first = v["cpuTempMax"] == 0
        self._set("cpuTempMin", s["cpuTemp"] if first else min(v["cpuTempMin"], s["cpuTemp"]))
        self._set("cpuTempMax", s["cpuTemp"] if first else max(v["cpuTempMax"], s["cpuTemp"]))
        idle = bool(s.get("gpuIdle"))
        self._set("gpuIdle", idle)
        gt = None if idle else s.get("gpuTemp")
        self._set("gpuTemp", gt)
        self._set("gpuLoad", None if idle else s.get("gpuLoad"))
        if gt is not None:
            self._set("gpuTempMin", gt if v["gpuTempMin"] is None else min(v["gpuTempMin"], gt))
            self._set("gpuTempMax", gt if v["gpuTempMax"] is None else max(v["gpuTempMax"], gt))
        src = r.get("source")
        if src in ("ac", "battery"):
            self._set("powerSource", src)
        return True

    def _push(self, name, value):
        h = list(self._values[name])[-(HISTORY_LENGTH - 1):]
        h.append(value)
        self._set(name, h)

    def _sample(self):
        self._submit("sample", self._read_sensors_raw)

    def _push_sample(self):
        v = self._values
        self._push("cpuTempHistory", v["cpuTemp"])
        self._push("cpuLoadHistory", v["cpuLoad"])
        self._push("gpuTempHistory", v["gpuTemp"])
        self._push("gpuLoadHistory", v["gpuLoad"])
        self._set("lastSampleTime", time.time() * 1000)

    def _seed_history(self):
        """Ochilishda (drayverdan birinchi o'lchov kelgach): frozen bo'lsa MockBackend bilan bir xil
        barqaror 30 nuqta (testlar va grab uchun), aks holda birinchi o'lchov bitta nuqta sifatida."""
        v = self._values
        if v["frozen"]:
            n = 30
            ct = [54 + round(3 * math.sin((n - 1 - i) * 1.7)) for i in range(n - 1)] + [v["cpuTemp"]]
            cl = [16 + round(4 * math.sin((n - 1 - i) * 2.3)) for i in range(n - 1)] + [v["cpuLoad"]]
            self._set("cpuTempMin", min(ct + [41]))
            self._set("cpuTempMax", max(ct + [57]))
            self._set("cpuTempHistory", ct)
            self._set("cpuLoadHistory", cl)
            self._set("gpuTempHistory", [None] * n)
            self._set("gpuLoadHistory", [None] * n)
            self._set("lastSampleTime", time.mktime((2024, 1, 1, 8, 47, 8, 0, 0, -1)) * 1000)
        else:
            for name, key in (("cpuTempHistory", "cpuTemp"), ("cpuLoadHistory", "cpuLoad"),
                              ("gpuTempHistory", "gpuTemp"), ("gpuLoadHistory", "gpuLoad")):
                self._set(name, [v[key]])
            self._set("lastSampleTime", time.time() * 1000)

    def _lighting(self):
        v = self._values
        state = {k: v[k] for k in LIGHTING_KEYS}
        state["dynamicColor"] = v["dynamicColor"].name()
        state["zoneColors"] = list(state["zoneColors"])
        state["zoneEnabled"] = list(state["zoneEnabled"])
        self._submit("set_lighting", self._client.set_lighting, state)

    def _fan_custom(self, fan):
        v = self._values
        self._submit("set_fan_custom:" + fan, self._client.set_fan_custom, fan, v[f"{fan}FanAuto"], v[f"{fan}FanLevel"])
        self._poll_fans()

    # --- QML metodlari (MockBackend bilan bir xil) ---------------------------------
    @Slot(str)
    def setFanMode(self, mode):
        self._set("fanMode", mode)
        if mode == "auto":
            self._set("coolBoost", True)
        elif mode == "max":
            self._set("coolBoost", False)
        self._submit("set_fan_mode", self._client.set_fan_mode, mode)
        self._poll_fans()

    @Slot(bool)
    def setCoolBoost(self, on):
        self._set("coolBoost", on)
        self._submit("set_cool_boost", self._client.set_cool_boost, on)
        self._poll_fans()

    @Slot(bool)
    def setCpuFanAuto(self, on):
        self._set("cpuFanAuto", on); self._fan_custom("cpu")

    @Slot(bool)
    def setGpuFanAuto(self, on):
        self._set("gpuFanAuto", on); self._fan_custom("gpu")

    @Slot(int)
    def setCpuFanLevel(self, level):
        self._set("cpuFanLevel", max(0, min(10, level))); self._fan_custom("cpu")

    @Slot(int)
    def setGpuFanLevel(self, level):
        self._set("gpuFanLevel", max(0, min(10, level))); self._fan_custom("gpu")

    @Slot(str)
    def setPowerSource(self, source):
        self._set("powerSource", source)

    @Slot(str, str)
    def setPowerPlan(self, source, plan):
        self._set("powerPlanBattery" if source == "battery" else "powerPlanAc", plan)
        self._submit("set_power_plan:" + source, self._client.set_power_plan, source, plan)

    @Slot(str)
    def setTemperatureUnit(self, unit):
        self._set("temperatureUnit", unit)

    def _setting(self, name, value):
        self._set(name, value)
        self._submit("set_setting:" + name, self._client.set_setting, name, value)

    @Slot(bool)
    def setStickyKeys(self, on):
        self._setting("stickyKeys", on)

    @Slot(bool)
    def setWinMenuKey(self, on):
        self._setting("winMenuKey", on)

    @Slot(bool)
    def setLcdOverdrive(self, on):
        self._setting("lcdOverdrive", on)

    @Slot(bool)
    def setBacklightTimeout(self, on):
        self._setting("backlightTimeout", on)

    @Slot(bool)
    def setLcdReminderDismissed(self, on):
        self._set("lcdReminderDismissed", on)

    @Slot(str)
    def setSoundMode(self, mode):
        self._set("soundMode", mode)
        self._submit("set_sound_mode", self._client.set_sound_mode, mode)

    @Slot(str)
    def setLightingMode(self, mode):
        self._set("lightingMode", mode); self._lighting()

    @Slot(int)
    def setKeyboardBrightness(self, v):
        self._set("keyboardBrightness", max(1, min(5, v))); self._lighting()

    @Slot(int, "QVariant")
    def setZoneColor(self, i, c):
        a = list(self._values["zoneColors"]); a[i] = QColor(c).name(); self._set("zoneColors", a); self._lighting()

    @Slot(int, bool)
    def setZoneEnabled(self, i, on):
        a = list(self._values["zoneEnabled"]); a[i] = on; self._set("zoneEnabled", a); self._lighting()

    @Slot(str)
    def setLightEffect(self, e):
        self._set("lightEffect", e); self._lighting()

    @Slot(int)
    def setLightSpeed(self, v):
        self._set("lightSpeed", max(1, min(9, v))); self._lighting()

    @Slot(str)
    def setLightDirection(self, d):
        self._set("lightDirection", d); self._lighting()

    @Slot("QVariant")
    def setDynamicColor(self, c):
        self._set("dynamicColor", QColor(c)); self._lighting()

    @Slot("QVariant")
    def addRecentColor(self, c):
        s = QColor(c).name()
        a = [x for x in self._values["recentColors"] if x != s]
        self._set("recentColors", ([s] + a)[:9])


# PySide6 meta-obyekti klass e'lon qilinganda quriladi — signallar va xususiyatlar bir lug'atda
_attrs = {"_result": Signal(str, object)}   # fon oqimi → UI oqimi (kalit, natija)
for _n, (_t, _d) in PROPS.items():
    _sig = Signal()
    _attrs[_n + "Changed"] = _sig
    _attrs[_n] = _make_property(_n, _t, _sig)
DriverBackend = type("DriverBackend", (_DriverBackendImpl,), _attrs)
