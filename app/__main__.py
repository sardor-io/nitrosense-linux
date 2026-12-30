# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 sardor-io
"""NitroSense UI — ishga tushirish: python3 -m app [--no-splash] [--gallery] [--backend=mock|fake|driver]"""
import os
import sys
from pathlib import Path

from PySide6.QtCore import QUrl
from PySide6.QtGui import QGuiApplication, QIcon
from PySide6.QtNetwork import QLocalServer, QLocalSocket
from PySide6.QtQml import QQmlApplicationEngine, QQmlComponent, QQmlEngine
from PySide6.QtQuick import QQuickView

QML_DIR = Path(__file__).resolve().parent / "qml"


def backend_kind(argv=None):
    """--backend=mock|fake|driver (yoki NITRO_BACKEND muhit o'zgaruvchisi); standart — mock."""
    for a in (argv if argv is not None else sys.argv[1:]):
        if a.startswith("--backend="):
            return a.split("=", 1)[1]
    return os.environ.get("NITRO_BACKEND", "mock")


def create_backend(engine, kind=None, settings=None):
    """UI ning yagona ma'lumot manbai. mock — QML MockBackend; fake/driver — Python DriverBackend."""
    kind = kind or backend_kind()
    if kind in ("fake", "driver"):
        from app.backend import make_client
        from app.backend.driver_backend import DriverBackend
        client = make_client(kind)
        if client is not None:
            backend = DriverBackend(client, settings=settings)
            backend._client_ref = client
            return backend
        print(f"backend: '{kind}' hali ulanmagan — mock ishlatiladi (BACKEND.md)", file=sys.stderr)
    component = QQmlComponent(engine, QUrl.fromLocalFile(str(QML_DIR / "MockBackend.qml")))
    backend = component.create()
    if backend is None:
        raise RuntimeError("\n".join(e.toString() for e in component.errors()))
    QQmlEngine.setObjectOwnership(backend, QQmlEngine.ObjectOwnership.CppOwnership)
    backend._component = component  # komponent backend bilan birga tirik tursin
    return backend


def _exec(app, *owners):
    """Hodisalar sikli; tugagach oynalar va QML dvigateli backend'dan OLDIN o'chiriladi — aks holda
    Python ularni tasodifiy tartibda yig'adi va yopilishda `backend` null bo'lib "of null" xatolari chiqadi."""
    code = app.exec()
    import shiboken6
    for o in owners:
        if o is not None and shiboken6.isValid(o):
            shiboken6.delete(o)
    return code


def main():
    # WPF matni kulrang antialiasing bilan — rangli (subpiksel) chetlar bo'lmasin
    os.environ.setdefault("QSG_DISTANCEFIELD_ANTIALIASING", "gray")
    app = QGuiApplication(sys.argv)
    app.setApplicationName("NitroSense")
    # Vazifalar paneli ikonkasi: Wayland oynani .desktop fayl nomi bo'yicha taniydi
    app.setDesktopFileName("damx")
    app.setWindowIcon(QIcon(str(Path(__file__).resolve().parent / "assets" / "nitrosense_icon.png")))

    # Bitta nusxa: N tugmasi/menyu qayta bosilsa ikkinchi oyna ochilmaydi (ikkalasi fanlarni boshqarardi) —
    # ochiq oyna oldinga chiqariladi
    server = None
    if "--gallery" not in sys.argv[1:]:
        name = f"nitrosense-ui-{os.getuid()}"
        probe = QLocalSocket()
        probe.connectToServer(name)
        if probe.waitForConnected(500):
            probe.write(b"show")
            probe.waitForBytesWritten(500)
            return 0
        QLocalServer.removeServer(name)        # oldingi nusxa yiqilgan bo'lsa qolgan soket
        server = QLocalServer(app)
        server.listen(name)

        def show_existing():
            conn = server.nextPendingConnection()
            if conn is not None:
                conn.deleteLater()
            for w in engine.rootObjects():
                if w.isWindowType() and w.isVisible():
                    w.showNormal()
                    w.raise_()
                    w.requestActivate()

        server.newConnection.connect(show_existing)

    engine = QQmlApplicationEngine()
    engine.addImportPath(str(QML_DIR))
    backend = create_backend(engine)
    engine.rootContext().setContextProperty("backend", backend)

    if "--gallery" in sys.argv[1:]:
        # Komponentlar galereyasi — oddiy, o'lchami o'zgaradigan oynada
        view = QQuickView(engine, None)
        view.setResizeMode(QQuickView.ResizeMode.SizeRootObjectToView)
        view.setTitle("NitroSense — Gallery")
        view.setSource(QUrl.fromLocalFile(str(QML_DIR / "pages" / "Gallery.qml")))
        if view.status() == QQuickView.Status.Error:
            return 1
        view.show()
        return _exec(app, view, engine)

    def load_main():
        engine.load(QUrl.fromLocalFile(str(QML_DIR / "Main.qml")))
        return bool(engine.rootObjects())

    if "--no-splash" in sys.argv[1:]:
        if not load_main():
            return 1
        return _exec(app, engine)

    # Splash (§10): 30 kadr × 50 ms, keyin asosiy oyna ochiladi va splash yopiladi
    splash_component = QQmlComponent(engine, QUrl.fromLocalFile(str(QML_DIR / "pages" / "Splash.qml")))
    splash = splash_component.create()
    if splash is None:
        print("\n".join(e.toString() for e in splash_component.errors()), file=sys.stderr)
        return 1
    QQmlEngine.setObjectOwnership(splash, QQmlEngine.ObjectOwnership.CppOwnership)

    def on_splash_finished():
        if not load_main():
            app.exit(1)
            return
        splash.close()

    splash.finished.connect(on_splash_finished)
    splash.show()
    return _exec(app, splash, engine)


if __name__ == "__main__":
    sys.exit(main())
