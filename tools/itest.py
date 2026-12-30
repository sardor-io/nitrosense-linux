#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 sardor-io
"""Asosiy oynaning o'zaro ta'sir testlari (sintetik sichqon/klaviatura, offscreen).

    python3 tools/itest.py                     # MockBackend (QML)
    NITRO_BACKEND=fake python3 tools/itest.py  # DriverBackend + FakeDriverClient — API mosligini tekshiradi

Har qator OK/FAIL chiqaradi; birorta FAIL bo'lsa exit kodi 1. Koordinatalar dizayn (logik) px da.
Testlar ketma-ket bajariladi — holat bir testdan keyingisiga o'tadi.
"""
import os
import sys
from pathlib import Path

os.environ["QT_QPA_PLATFORM"] = "offscreen"
os.environ["QT_QUICK_BACKEND"] = "software"
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import tempfile

from PySide6.QtCore import QCoreApplication, QEventLoop, QPoint, QSettings, Qt, QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtQuick import QQuickItem, QQuickWindow  # noqa: F401 (QQuickWindow — turini tanish uchun)
from PySide6.QtTest import QTest

from app.__main__ import QML_DIR, create_backend

app = QGuiApplication(sys.argv)
engine = QQmlApplicationEngine()
engine.addImportPath(str(QML_DIR))
# Test foydalanuvchi sozlamalarini buzmasin — vaqtinchalik QSettings fayli
settings = QSettings(str(Path(tempfile.mkdtemp()) / "itest.ini"), QSettings.Format.IniFormat)
b = create_backend(engine, settings=settings)
b.setProperty("frozen", True)
if hasattr(b, "wait_idle"):
    b.wait_idle()          # DriverBackend: boshlang'ich holat fon oqimidan
print("backend:", type(b).__name__)
engine.rootContext().setContextProperty("backend", b)
engine.load(QUrl.fromLocalFile(str(QML_DIR / "Main.qml")))
w = engine.rootObjects()[0]
failed = 0


def pump():
    for _ in range(3):
        QCoreApplication.processEvents(QEventLoop.AllEvents, 30)


def click(x, y):
    QTest.mouseClick(w, Qt.LeftButton, Qt.NoModifier, QPoint(round(x), round(y)))
    pump()


def key(k):
    QTest.keyClick(w, k)
    pump()


def ok(cond, msg):
    global failed
    print(("OK  " if cond else "FAIL"), msg)
    failed += 0 if cond else 1


def bp(name):
    v = b.property(name)
    return v.toVariant() if hasattr(v, "toVariant") else v


def items_with(prop):
    return [o for o in w.findChildren(QQuickItem) if o.metaObject().indexOfProperty(prop) >= 0]


pump()

# --- 2-bosqich: Fan Control
fan = items_with("coolBoostInfoOpen")[0]
click(230, 253); ok(b.property("fanMode") == "max", "Max -> fanMode=max")
click(230, 321); ok(b.property("fanMode") == "custom", "Custom -> custom")
ok(b.property("cpuFanAuto") is True, "cpuFanAuto boshlang'ich true")
click(492, 313); ok(b.property("cpuFanAuto") is False, "CPU Auto bosildi -> false")
click(372 + 8 + 14.4 * 2, 264.8 + 12); ok(b.property("cpuFanLevel") == 2, "slayderga bosish -> level 2 (%s)" % b.property("cpuFanLevel"))
click(230, 185); ok(b.property("fanMode") == "auto", "Auto -> auto")
cb = b.property("coolBoost"); click(1178, 134); ok(b.property("coolBoost") != cb, "CoolBoost tumbler almashtirdi")
click(1044, 135); ok(fan.property("coolBoostInfoOpen") is True, "ⓘ -> popup ochildi")
key(Qt.Key_Escape); ok(fan.property("coolBoostInfoOpen") is False, "Esc -> popup yopildi")
click(1044, 135); click(600, 600); ok(fan.property("coolBoostInfoOpen") is False, "tashqariga bosish -> yopildi")
fm = b.property("fanMode"); click(1044, 135); click(230, 253)
ok(fan.property("coolBoostInfoOpen") is False and b.property("fanMode") == fm, "popup ochiqda tashqi bosish faqat yopadi")
click(1044, 135); click(1044, 135); ok(fan.property("coolBoostInfoOpen") is False, "ⓘ ikkinchi bosish -> yopadi (toggle)")

# --- 3-bosqich: Power Plan va Monitoring
pp = items_with("selectedPlan")[0]
ok(pp.property("tab") == "ac", "boshlang'ich tab = AC")
click(290, 462); ok(pp.property("tab") == "battery", "Battery tab")
click(230, 513); ok(b.property("powerPlanBattery") == "saver" and b.property("powerPlanAc") == "balance", "Battery da Saver -> faqat battery tanlovi")
click(170, 462); ok(pp.property("tab") == "ac" and pp.property("selectedPlan") == "balance", "AC ga qaytish -> AC tanlovi saqlangan")
click(230, 657); ok(b.property("powerPlanAc") == "performance", "AC da High-Performance")
tips = [o for o in items_with("idle") if o.metaObject().indexOfProperty("time") >= 0]
QTest.mouseMove(w, QPoint(396 + 715, 444 + 50)); pump()
ok(any(t.property("visible") for t in tips), "CPU grafik ustida hover -> tooltip")
QTest.mouseMove(w, QPoint(396 + 100, 444 + 50)); pump()
ok(not any(t.property("visible") for t in tips), "ma'lumot yo'q joyda -> tooltip yo'q")

# --- 4-bosqich: popup'lar
def op():
    return w.property("openPopup")


click(1138, 67); ok(op() == "settings", "⚙ -> Sozlamalar")
click(1172.8 + 26, 142.4 + 10); ok(b.property("stickyKeys") is True, "Sticky keys -> true")
click(1177.6 + 14, 215.2 + 10); ok(b.property("temperatureUnit") == "F", "°F radiosi")
click(1113.6 + 14, 215.2 + 10); ok(b.property("temperatureUnit") == "C", "°C radiosi")
key(Qt.Key_Escape); ok(op() == "", "Esc -> yopildi")
fi = w.activeFocusItem(); ok(fi is not None and fi.property("icon") == "settings", "fokus ⚙ ga qaytdi")
click(1138, 67); click(1138, 67); ok(op() == "", "⚙ ikkinchi bosish -> yopildi")
click(1092, 67); ok(op() == "sound", "Sound -> DTS popup")
fi = w.activeFocusItem(); ok(fi is not None and fi.property("checked") is True and abs(fi.property("x") - 16) < 1, "fokus 'Shooter' da")
click(1039, 216); ok(b.property("soundMode") == "rpg", "RPG -> rpg")
click(996, 68); ok(op() == "", "ochiq popup paytida boshqa tugma faqat yopadi")
click(996, 68); ok(op() == "planet9", "Planet9 -> ochildi")
fi = w.activeFocusItem(); ok(fi is not None and fi.property("text") == "Join Now", "fokus 'Join Now' da")
click(600, 600); ok(op() == "", "tashqariga bosish -> yopildi")

# --- 5-bosqich: yoritgich
def lo():
    return w.property("lightingOpen")


click(1042, 67); ok(lo() is True, "Lighting -> modal")
key(Qt.Key_Escape); ok(lo() is False, "Esc -> modal yopildi")
click(1042, 67); click(1058, 164); ok(lo() is False, "✕ -> modal yopildi")
click(1042, 67)
click(348, 563); ok(bp("zoneEnabled")[0] is False, "Zona 1 tumbleri -> o'chdi")
click(348, 563); ok(bp("zoneEnabled")[0] is True, "Zona 1 tumbleri -> yondi")
click(400, 563)
zp = [o for o in items_with("tailY") if o.property("tailSide") == "left"][0]
ok(zp.property("opened") is True, "zona rang tugmasi -> rang popup'i")
click(507, 533); ok(bp("zoneColors")[0].lower() == "#ffff00" and zp.property("opened") is False, "sariq katak -> zona 1 sariq")
click(400, 563); click(561, 617)
md = items_with("initialColor")[0]
ok(md.property("opened") is True, "More color -> Color oynasi")
click(675, 517); ok(md.property("opened") is False and len(bp("recentColors")) == 1, "OK -> Recent ga qo'shildi")
click(420, 220); ok(b.property("lightingMode") == "dynamic", "Dynamic")
click(283, 287); ok(b.property("lightEffect") == "breathing", "Breathing")
click(544, 287); ok(b.property("lightEffect") == "shifting", "Shifting")
click(600, 463); ok(b.property("lightDirection") == "right", "Direction o'ng")
click(304, 558); ok(b.property("dynamicColor").name().lower() == "#ffa000", "Basic to'q sariq -> dinamik rang")
key(Qt.Key_Escape); ok(lo() is False, "Esc -> yopildi")

# --- 6-bosqich: LCD Overdrive eslatmasi
def ro():
    return w.property("reminderOpen")


click(1138, 67); click(1199, 261); ok(b.property("lcdOverdrive") is True and ro() is True, "LCD Overdrive -> eslatma")
click(823, 440); ok(ro() is False, "OK -> yopildi")
click(1138, 67); click(1199, 261); ok(ro() is True, "LCD qayta -> eslatma")
key(Qt.Key_Escape); ok(ro() is False, "Esc -> yopildi")
click(1138, 67); click(1199, 261); click(910, 303); ok(ro() is False, "✕ -> yopildi")
click(1138, 67); click(1199, 261); click(443, 440); ok(b.property("lcdReminderDismissed") is True, "'Don't remind' -> saqlandi")
click(823, 440); click(1138, 67); click(1199, 261); ok(ro() is False, "keyingi o'zgarishda eslatma chiqmadi")

print(f"--- {'hammasi o\'tdi' if failed == 0 else f'{failed} ta FAIL'}")
sys.stdout.flush()
os._exit(1 if failed else 0)
