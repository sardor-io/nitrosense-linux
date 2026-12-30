#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 sardor-io
"""Stress va qattiq testlar (offscreen).

    python3 tools/stress.py [--quick]          # MockBackend
    NITRO_BACKEND=fake python3 tools/stress.py # DriverBackend + FakeDriverClient (+ nosoz drayver testlari)

Bo'limlar:
  1. fuzz      — minglab tasodifiy bosish/sudrash/tugma (popup, modal, slayder) — yiqilish yo'q, QML xatosi yo'q
  2. churn     — popup va modallarni 1000+ marta ochish/yopish — xotira (RSS) o'sishi chegarada
  3. extreme   — chegara/noto'g'ri qiymatlar (RPM 0/99999, harorat −40/150, null, uzun tarix) — xato yo'q
  4. history   — 2000 ta namuna: tarix 720 da kesiladi, grafik va hover ishlaydi
  5. perf      — to'liq tarix va ochiq modal bilan kadr render vaqti
  6. driver    — (faqat fake) xato tashlaydigan, sekin va noto'g'ri javob beradigan drayver
Har bo'lim OK/FAIL; birorta FAIL bo'lsa exit 1. Har qanday QML ogohlantirishi (warning) — FAIL.
"""
import gc
import os
import random
import resource
import sys
import tempfile
import time
from pathlib import Path

os.environ["QT_QPA_PLATFORM"] = "offscreen"
os.environ["QT_QUICK_BACKEND"] = "software"
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from PySide6.QtCore import QCoreApplication, QEventLoop, QPoint, QSettings, Qt, QUrl  # noqa: E402
from PySide6.QtGui import QGuiApplication  # noqa: E402
from PySide6.QtQml import QQmlApplicationEngine  # noqa: E402
from PySide6.QtQuick import QQuickItem, QQuickWindow  # noqa: E402,F401
from PySide6.QtTest import QTest  # noqa: E402

from app.__main__ import QML_DIR, backend_kind, create_backend  # noqa: E402

QUICK = "--quick" in sys.argv
KIND = backend_kind([])
random.seed(1234)

app = QGuiApplication(sys.argv)
engine = QQmlApplicationEngine()
engine.addImportPath(str(QML_DIR))
warnings = []
engine.warnings.connect(lambda ws: warnings.extend(w.toString() for w in ws))
settings = QSettings(str(Path(tempfile.mkdtemp()) / "stress.ini"), QSettings.Format.IniFormat)
b = create_backend(engine, settings=settings)
b.setProperty("frozen", True)
if hasattr(b, "wait_idle"):
    b.wait_idle()          # DriverBackend: boshlang'ich holat fon oqimidan
engine.rootContext().setContextProperty("backend", b)
engine.load(QUrl.fromLocalFile(str(QML_DIR / "Main.qml")))
w = engine.rootObjects()[0]
failed = []


def pump(n=2):
    for _ in range(n):
        QCoreApplication.processEvents(QEventLoop.AllEvents, 5)


def rss_mb():
    return resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1024


def section(name, ok, detail=""):
    print(f"{'OK  ' if ok else 'FAIL'} {name:8s} {detail}")
    if not ok:
        failed.append(name)


def take_warnings():
    out = list(warnings)
    warnings.clear()
    return out


def close_all():
    for _ in range(3):
        QTest.keyClick(w, Qt.Key_Escape)
        pump()
    w.setProperty("openPopup", "")


pump(5)
take_warnings()
print(f"backend: {type(b).__name__} ({KIND}), {'quick' if QUICK else 'full'}")

# --- 1. fuzz ---------------------------------------------------------------------
# Interaktiv zonalar (sarlavha tugmalari, rejimlar, slayderlar, popup ichlari) yaqinida ko'proq bosish
HOT = [(996, 68), (1042, 67), (1092, 67), (1138, 67), (230, 185), (230, 253), (230, 321), (492, 313),
       (1044, 135), (1178, 134), (290, 462), (170, 462), (230, 513), (230, 585), (230, 657),
       (1198, 152), (1191, 225), (1127, 225), (1199, 261), (1039, 216), (283, 287), (544, 287),
       (600, 463), (400, 563), (348, 563), (507, 533), (561, 617), (675, 517), (823, 440), (443, 440)]
n_events = 1500 if QUICK else 6000
t0 = time.time()
crash = None
try:
    for i in range(n_events):
        r = random.random()
        if r < 0.55:
            x, y = random.choice(HOT)
            x = max(0, min(1319, x + random.randint(-12, 12))); y = max(0, min(759, y + random.randint(-8, 8)))
        else:
            x, y = random.randint(0, 1319), random.randint(0, 759)
        pt = QPoint(x, y)
        if r < 0.80:
            QTest.mouseClick(w, Qt.LeftButton, Qt.NoModifier, pt)
        elif r < 0.88:
            QTest.mousePress(w, Qt.LeftButton, Qt.NoModifier, pt)
            clamp = lambda px, py: QPoint(max(0, min(1319, px)), max(0, min(759, py)))  # noqa: E731
            QTest.mouseMove(w, clamp(x + random.randint(-150, 150), y + random.randint(-20, 20)))
            QTest.mouseRelease(w, Qt.LeftButton, Qt.NoModifier, clamp(x + random.randint(-150, 150), y))
        elif r < 0.94:
            QTest.mouseMove(w, pt)
        else:
            QTest.keyClick(w, random.choice([Qt.Key_Escape, Qt.Key_Tab, Qt.Key_Space, Qt.Key_Return,
                                             Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down]))
        if i % 25 == 0:
            pump(1)
except Exception as e:  # noqa: BLE001
    crash = repr(e)
pump(5)
ws = take_warnings()
section("fuzz", crash is None and not ws,
        f"{n_events} hodisa, {time.time() - t0:.1f} s" + (f"; xato: {crash}" if crash else "")
        + (f"; {len(ws)} QML ogohlantirish, masalan: {ws[0]}" if ws else ""))
close_all()

# --- 2. churn (ochish/yopish, xotira) ------------------------------------------------
cycles = 300 if QUICK else 1200
gc.collect(); pump(5)
rss0 = rss_mb()
t0 = time.time()
for i in range(cycles):
    k = i % 6
    if k < 3:
        w.setProperty("openPopup", ["settings", "sound", "planet9"][k]); pump(1)
        w.setProperty("openPopup", ""); pump(1)
    elif k == 3:
        w.setProperty("lightingOpen", True); pump(1)
        w.setProperty("lightingZonePopup", i % 4); pump(2)
        w.setProperty("lightingZonePopup", -1)
        QTest.keyClick(w, Qt.Key_Escape); pump(1)
        w.setProperty("lightingOpen", False); pump(1)
    elif k == 4:
        w.setProperty("reminderOpen", True); pump(1)
        w.setProperty("reminderOpen", False); pump(1)
    else:
        b.setProperty("lightingMode", "dynamic" if i % 12 == 5 else "static"); pump(1)
gc.collect(); pump(5)
grow = rss_mb() - rss0
ws = take_warnings()
section("churn", grow < 60 and not ws,
        f"{cycles} sikl, {time.time() - t0:.1f} s, RSS o'sishi {grow:.1f} MB"
        + (f"; {len(ws)} ogohlantirish: {ws[0]}" if ws else ""))
close_all()

# --- 3. extreme qiymatlar -------------------------------------------------------------
cases = [
    ("cpuFanRpm", 0), ("cpuFanRpm", 99999), ("gpuFanRpm", -5), ("gpuFanRpm", 12000),
    ("cpuTemp", -40), ("cpuTemp", 150), ("cpuLoad", 0), ("cpuLoad", 100), ("cpuLoad", 250),
    ("cpuTempMin", -40), ("cpuTempMax", 150),
    ("gpuIdle", False), ("gpuTemp", 99), ("gpuLoad", 100), ("gpuTempMin", 30), ("gpuTempMax", 99),
    ("gpuTemp", None), ("gpuLoad", None), ("gpuIdle", True),
    ("temperatureUnit", "F"), ("cpuTemp", 150), ("temperatureUnit", "C"),
    ("fanMode", "custom"), ("cpuFanLevel", 10), ("gpuFanLevel", 0), ("fanMode", "auto"),
    ("powerSource", "battery"), ("powerSource", "ac"),
    ("keyboardBrightness", 1), ("keyboardBrightness", 5),
    ("lightEffect", "neon"), ("lightSpeed", 9), ("lightSpeed", 1),
    ("zoneEnabled", [False, False, False, False]), ("zoneEnabled", [True, True, True, True]),
    ("zoneColors", ["#000000", "#ffffff", "#00aec7", "#ff00ff"]),
    ("recentColors", ["#%06x" % random.randint(0, 0xFFFFFF) for _ in range(9)]),
    ("cpuTempHistory", [random.randint(-50, 200) for _ in range(720)]),
    ("cpuLoadHistory", [random.choice([None, 0, 100, 150]) for _ in range(720)]),
    ("gpuTempHistory", [None] * 720), ("gpuLoadHistory", []),
]
crash = None
w.setProperty("lightingOpen", True)
for name, value in cases:
    try:
        b.setProperty(name, value)
        pump(1)
        if name in ("cpuTemp", "cpuLoad", "gpuTemp"):
            QTest.mouseMove(w, QPoint(396 + 700, 444 + 50)); pump(1)
    except Exception as e:  # noqa: BLE001
        crash = f"{name}={value!r}: {e!r}"
        break
w.setProperty("lightingOpen", False); pump(2)
ws = take_warnings()
section("extreme", crash is None and not ws, f"{len(cases)} holat" + (f"; xato: {crash}" if crash else "")
        + (f"; {len(ws)} ogohlantirish: {ws[0]}" if ws else ""))

# --- 4. uzoq ish: tarix ----------------------------------------------------------------
samples = 800 if QUICK else 2000
b.setProperty("gpuIdle", False)
t0 = time.time()
ct, cl, gt, gl = [], [], [], []
for i in range(samples):
    # QML va Python backend'lar bir xil chegarani bajarishi: 720 dan oshmasin
    ct = (ct + [50 + i % 30])[-720:]; cl = (cl + [i % 101])[-720:]
    gt = (gt + [45 + i % 20])[-720:]; gl = (gl + [i % 50])[-720:]
    if i % 50 == 0 or i == samples - 1:
        b.setProperty("cpuTempHistory", ct); b.setProperty("cpuLoadHistory", cl)
        b.setProperty("gpuTempHistory", gt); b.setProperty("gpuLoadHistory", gl)
        pump(1)
# Backend'ning o'z kesishi: 760 ta haqiqiy namuna (_sample) — tarix 720 dan oshmasligi kerak
from PySide6.QtCore import QMetaObject  # noqa: E402
b.setProperty("frozen", False)
for _ in range(760):
    if hasattr(b, "_sample"):
        b._sample(); b.wait_idle()                    # DriverBackend (Python): o'qish fon oqimida
    else:
        QMetaObject.invokeMethod(b, "_sample")        # MockBackend (QML funksiya)
b.setProperty("frozen", True)
h = b.property("cpuTempHistory")
h = h.toVariant() if hasattr(h, "toVariant") else h
hist_ok = len(h) == 720
QTest.mouseMove(w, QPoint(396 + 300, 444 + 50)); pump(2)
QTest.mouseMove(w, QPoint(396 + 300, 576 + 50)); pump(2)
tips = [o for o in w.findChildren(QQuickItem)
        if o.metaObject().indexOfProperty("idle") >= 0 and o.metaObject().indexOfProperty("time") >= 0]
hover_ok = any(t.property("visible") for t in tips)
ws = take_warnings()
section("history", hist_ok and hover_ok and not ws,
        f"{samples} namuna, {time.time() - t0:.1f} s, backend tarixi 760 namunadan keyin {len(h)} (kutilgan 720), to'liq grafikda hover: {hover_ok}"
        + (f"; {len(ws)} ogohlantirish: {ws[0]}" if ws else ""))
QTest.mouseMove(w, QPoint(5, 5)); pump(1)

# --- 5. render tezligi --------------------------------------------------------------
frames = 30 if QUICK else 100
w.setProperty("lightingOpen", True); pump(3)
t0 = time.time()
for i in range(frames):
    b.setProperty("cpuFanRpm", 1500 + i)          # majburiy qayta chizish
    w.grabWindow()
dt = (time.time() - t0) / frames * 1000
w.setProperty("lightingOpen", False); pump(2)
t0 = time.time()
for i in range(frames):
    b.setProperty("cpuTempHistory", [50 + (j + i) % 40 for j in range(720)])
    w.grabWindow()
dt2 = (time.time() - t0) / frames * 1000
ws = take_warnings()
section("perf", dt < 120 and dt2 < 120 and not ws,
        f"kadr (modal ochiq) {dt:.1f} ms, kadr (720 nuqtali grafik yangilanishi) {dt2:.1f} ms (software renderer)"
        + (f"; {len(ws)} ogohlantirish: {ws[0]}" if ws else ""))

# --- 6. nosoz drayver (faqat DriverBackend) ---------------------------------------------
if KIND in ("fake", "driver"):
    from app.backend import FakeDriverClient
    from app.backend.driver_backend import DriverBackend

    class FlakyClient(FakeDriverClient):
        """Har chaqiruvda tasodifiy: istisno, noto'g'ri tur, kechikish, yoki to'g'ri javob."""
        def __init__(self):
            super().__init__()
            self.slow_ms = 0
            self.always_slow = False

        def _maybe(self, good):
            if self.always_slow:
                time.sleep(self.slow_ms / 1000)
                return good
            r = random.random()
            if r < 0.25:
                raise OSError("EIO: drayver javob bermadi")
            if r < 0.35:
                return None
            if r < 0.40:
                time.sleep(self.slow_ms / 1000)
            return good

        def read_fans(self):
            return self._maybe(super().read_fans())

        def read_sensors(self):
            return self._maybe(super().read_sensors())

        def read_power_source(self):
            return self._maybe(random.choice(["ac", "battery", "???"]))

        def set_fan_mode(self, mode):
            self._maybe(None); super().set_fan_mode(mode)

        def set_lighting(self, state):
            self._maybe(None); super().set_lighting(state)

        def read_state(self):
            raise RuntimeError("holat o'qilmadi")

    import contextlib
    import io
    crash = None
    flaky = FlakyClient()
    flaky.slow_ms = 30
    t0 = time.time()
    try:
        with contextlib.redirect_stdout(io.StringIO()):   # backend xatolarni konsolga yozadi — bu kutilgan
            fb = DriverBackend(flaky, frozen=True, settings=settings)
            for i in range(400 if QUICK else 1500):
                fb._poll_fans(); fb._sample()
                fb.setFanMode(random.choice(["auto", "max", "custom"]))
                fb.setZoneColor(random.randint(0, 3), "#%06x" % random.randint(0, 0xFFFFFF))
                fb.setKeyboardBrightness(random.randint(-5, 20))
                fb.setCpuFanLevel(random.randint(-5, 20))
            fb.wait_idle(30)
    except Exception as e:  # noqa: BLE001
        crash = repr(e)
    worst = 0
    if crash is None:
        # UI oqimi qancha bloklanadi: har chaqiruv 30 ms kechikadigan drayver bilan 1.5 s davomida
        # poll/sample/setterlar va natijalarni qabul qilish (processEvents) — eng uzun bitta qadam
        flaky.always_slow = True
        with contextlib.redirect_stdout(io.StringIO()):
            t_end = time.time() + 1.5
            while time.time() < t_end:
                t1 = time.time()
                fb._poll_fans(); fb._sample()
                fb.setFanMode(random.choice(["auto", "max", "custom"]))
                fb.setZoneColor(random.randint(0, 3), "#%06x" % random.randint(0, 0xFFFFFF))
                QCoreApplication.processEvents(QEventLoop.AllEvents, 5)
                worst = max(worst, (time.time() - t1) * 1000)
            fb.wait_idle(30)
        flaky.always_slow = False
    lvl = fb.property("cpuFanLevel") if crash is None else None
    bright = fb.property("keyboardBrightness") if crash is None else None
    ok = crash is None and 0 <= lvl <= 10 and 1 <= bright <= 5 and worst <= 16
    section("driver", ok,
            f"nosoz drayver bilan {time.time() - t0:.1f} s, yiqilish yo'q: {crash is None}, "
            f"diapazonlar saqlandi (level {lvl}, brightness {bright}); drayver 30 ms kechiksa UI oqimi "
            f"eng ko'pi {worst:.1f} ms bloklanadi (chegara 16 ms; drayver fon oqimida)"
            + (f"; xato: {crash}" if crash else ""))
else:
    print("SKIP driver   (NITRO_BACKEND=fake bilan ishga tushiring)")

print(f"--- {'hammasi o\'tdi' if not failed else 'FAIL: ' + ', '.join(failed)}")
sys.stdout.flush()
os._exit(1 if failed else 0)
