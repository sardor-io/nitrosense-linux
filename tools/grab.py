#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 sardor-io
"""Komponent yoki sahifani berilgan holatda PNG ga chizadi.

    QT_QPA_PLATFORM=offscreen python3 tools/grab.py <Nom> <holat> <out.png> [--scale 1.25] [--bg #000000]

<Nom>   — app/qml/components/, app/qml/pages/ yoki app/qml/ dagi <Nom>.qml
<holat> — "default" (hech narsa o'zgarmaydi), "<state nomi>" (root.state ga yoziladi)
          yoki "kalit=qiymat,kalit=qiymat" (root xususiyatlariga yoziladi; state=... ham bo'ladi;
          backend.<xususiyat>=qiymat — MockBackend ga, masalan backend.fanMode=custom)
--scale — masshtab (skrinshotlar 125% da: --scale 1.25 → 1320×760 dan 1650×950)
--bg    — komponent orqasidagi fon rangi (oyna uchun ahamiyatsiz)
--software — offscreen software renderer (MultiEffect soyalari chizilmaydi). Default: DISPLAY
             bo'lsa xcb + OpenGL, ko'rinmas oynada, haqiqiy DPR bilan (ilova bilan bir xil).
             QT_QPA_PLATFORM e'tiborga olinmaydi — platformani grab.py o'zi tanlaydi.

backend sifatida frozen MockBackend beriladi — suratlar takrorlanuvchan.
NITRO_BACKEND=fake — DriverBackend + FakeDriverClient (Python backend) bilan chiziladi.
Xato bo'lsa exit kodi 1 va QML xatolari stderr ga chiqadi.
"""
import argparse
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
QML_DIR = ROOT / "app" / "qml"
SEARCH_DIRS = [QML_DIR / "components", QML_DIR / "pages", QML_DIR]


_keep = []


def parse_args():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("name")
    p.add_argument("state")
    p.add_argument("out")
    p.add_argument("--scale", type=float, default=1.0)
    p.add_argument("--bg", default="#000000")
    p.add_argument("--software", action="store_true")
    return p.parse_args()


def find_qml(name):
    for d in SEARCH_DIRS:
        path = d / f"{name}.qml"
        if path.is_file():
            return path
    return None


def parse_value(text):
    if text in ("true", "false"):
        return text == "true"
    for cast in (int, float):
        try:
            return cast(text)
        except ValueError:
            pass
    return text


def parse_state(state):
    """Holat satrini {xususiyat: qiymat} ga aylantiradi."""
    if state in ("", "default"):
        return {}
    if "=" not in state:
        return {"state": state}
    props = {}
    for pair in state.split(","):
        key, _, value = pair.partition("=")
        props[key.strip()] = parse_value(value.strip())
    return props


def main():
    args = parse_args()
    # Haqiqiy ilova bilan bir xil natija uchun haqiqiy platforma oynasi (xcb, GL, haqiqiy DPR) ishlatiladi.
    # Oyna ko'rinmas: opacity 0, Tool, fokus olmaydi, sichqonni o'tkazadi — surat GL buferidan olinadi.
    # (offscreen + GL da framebuffer DPR ni hisobga olmaydi; QQuickRenderControl esa to'rtburchak
    # chetlarini haqiqiy oynadan boshqacha rasterlaydi — ikkalasi ham tekshirilib, rad etildi.)
    # DISPLAY bo'lmasa yoki --software bo'lsa: offscreen + software renderer (soyalar chizilmaydi).
    use_display = bool(os.environ.get("DISPLAY")) and not args.software
    os.environ["QT_QPA_PLATFORM"] = "xcb" if use_display else "offscreen"
    os.environ["QT_QUICK_BACKEND"] = "rhi" if use_display else "software"
    os.environ.setdefault("QSG_RHI_BACKEND", "opengl")
    os.environ.setdefault("QSG_DISTANCEFIELD_ANTIALIASING", "gray")   # app/__main__.py bilan bir xil
    os.environ["QT_SCALE_FACTOR"] = str(args.scale)
    if not use_display and not args.software:
        print("grab: DISPLAY yo'q — offscreen software renderer, soyalar (MultiEffect) chizilmaydi", file=sys.stderr)

    from PySide6.QtCore import QCoreApplication, QEventLoop, Qt, QUrl
    from PySide6.QtGui import QColor, QGuiApplication
    from PySide6.QtQml import QQmlComponent, QQmlEngine
    from PySide6.QtQuick import QQuickItem, QQuickWindow

    app = QGuiApplication(sys.argv)

    path = find_qml(args.name)
    if path is None:
        print(f"grab: {args.name}.qml topilmadi ({', '.join(str(d) for d in SEARCH_DIRS)})", file=sys.stderr)
        return 1

    engine = QQmlEngine()
    engine.addImportPath(str(QML_DIR))
    errors = []
    engine.warnings.connect(lambda ws: errors.extend(w.toString() for w in ws))

    components = []  # komponentlar va obyektlar oxirigacha tirik turishi kerak

    def create(qml_path, props=None):
        component = QQmlComponent(engine, QUrl.fromLocalFile(str(qml_path)))
        components.append(component)
        obj = component.createWithInitialProperties(props) if props else component.create()
        if obj is None:
            errors.extend(e.toString() for e in component.errors())
            return None
        QQmlEngine.setObjectOwnership(obj, QQmlEngine.ObjectOwnership.CppOwnership)
        return obj

    if os.environ.get("NITRO_BACKEND") == "fake":
        # DriverBackend + FakeDriverClient (API mosligini ko'z bilan tekshirish uchun)
        sys.path.insert(0, str(ROOT))
        import tempfile
        from PySide6.QtCore import QSettings
        from app.backend import FakeDriverClient
        from app.backend.driver_backend import DriverBackend
        backend = DriverBackend(FakeDriverClient(), frozen=True,
                                settings=QSettings(str(Path(tempfile.mkdtemp()) / "g.ini"), QSettings.Format.IniFormat))
        backend.wait_idle()       # drayver fon oqimida o'qiladi — boshlang'ich holatni kutamiz
        components.append(backend)
    else:
        backend = create(QML_DIR / "MockBackend.qml", {"frozen": True})
    if backend is None:
        print("\n".join(errors), file=sys.stderr)
        return 1
    engine.rootContext().setContextProperty("backend", backend)

    obj = create(path)
    if obj is None:
        print("\n".join(errors), file=sys.stderr)
        return 1

    for key, value in parse_state(args.state).items():
        # "backend.<xususiyat>" — MockBackend holatini o'zgartiradi (sahifalar uchun)
        target, prop = (backend, key[len("backend."):]) if key.startswith("backend.") else (obj, key)
        if target.metaObject().indexOfProperty(prop) < 0:
            print(f"grab: {'backend' if target is backend else args.name} da '{prop}' xususiyati yo'q", file=sys.stderr)
            return 1
        target.setProperty(prop, value)

    window = QQuickWindow()
    window.setFlags(Qt.WindowType.Tool | Qt.WindowType.FramelessWindowHint
                    | Qt.WindowType.WindowDoesNotAcceptFocus | Qt.WindowType.WindowTransparentForInput)
    window.setOpacity(0.0)
    if isinstance(obj, QQuickWindow):
        # Oyna: kontentini surat oynasiga ko'chiramiz, asl oyna ko'rsatilmaydi
        obj.setVisible(False)
        window.setColor(obj.color())
        width, height = obj.width(), obj.height()
        for child in list(obj.contentItem().childItems()):
            child.setParentItem(window.contentItem())
    elif isinstance(obj, QQuickItem):
        bg = QColor(args.bg if args.bg.startswith("#") or not all(c in "0123456789abcdefABCDEF" for c in args.bg) else "#" + args.bg)
        if not bg.isValid():
            print(f"grab: --bg '{args.bg}' noto'g'ri rang", file=sys.stderr)
            return 1
        window.setColor(bg)
        obj.setParentItem(window.contentItem())
        width, height = obj.width(), obj.height()
    else:
        print(f"grab: {args.name} Item ham, Window ham emas", file=sys.stderr)
        return 1
    if width <= 0 or height <= 0:
        print(f"grab: {args.name} o'lchami 0 — implicitWidth/Height bering", file=sys.stderr)
        return 1

    # Oyna 2 px zaxira bilan ochiladi, surat aniq round(o'lcham × masshtab) ga qirqiladi
    crop = (round(width * args.scale), round(height * args.scale))
    # Oyna o'lchami × masshtab butun bo'lishi shart — aks holda GL tasviri subpikselga siljiydi
    def device_exact(size):
        n = int(size) + 2
        while abs(n * args.scale - round(n * args.scale)) > 1e-6:
            n += 1
        return n
    window.resize(device_exact(width), device_exact(height))
    window.setPosition(-4000, -4000) if use_display else window.setPosition(200, 200)
    window.show()
    for _ in range(8):
        QCoreApplication.processEvents(QEventLoop.AllEvents, 50)

    image = window.grabWindow()
    if image.isNull():
        print("grab: grabWindow() bo'sh rasm qaytardi", file=sys.stderr)
        return 1
    image = image.copy(0, 0, *crop)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    image.save(str(out))
    print(f"{out} {image.width()}×{image.height()}")
    # Qt obyektlari os._exit gacha tirik qolsin
    _keep.extend([app, engine, components, backend, obj, window])
    return 0


if __name__ == "__main__":
    code = main()
    sys.stdout.flush()
    sys.stderr.flush()
    # Qt obyektlarini yo'q qilish tartibi (GL kontekst / render control) chiqishda segfault beradi —
    # surat allaqachon saqlangan, shuning uchun to'g'ridan-to'g'ri chiqamiz.
    os._exit(code)
