// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import ".."
import "../components"

// Splash (LoadingPage) — INTERFEYS §10, loadingpage.xaml.
// 380×120, ramkasiz, shaffof, ekran markazida; splash_01..30 har 50 ms, bir marta (1.5 s), keyin finished().
// Burchakda kichik minimize (322,16) va ✕ (342,16).
Window {
    id: root

    width: 380
    height: 120
    flags: Qt.Window | Qt.FramelessWindowHint
    color: "transparent"
    title: "NitroSense"
    x: (Screen.width - width) / 2
    y: (Screen.height - height) / 2

    property int frame: 1             // 1..30
    property bool playing: true       // grab.py: "frame=15,playing=false"
    signal finished()

    Image {
        width: 380; height: 120              // xaml Image 380×120
        source: "../../assets/splash/splash_%1.png".arg(String(root.frame).padStart(2, "0"))
        fillMode: Image.PreserveAspectFit       // xaml Stretch=Uniform
        smooth: false
    }

    Timer {
        interval: 50
        repeat: true
        running: root.playing && root.visible
        onTriggered: {
            if (root.frame < 30) {
                root.frame += 1
            } else {
                stop()
                root.finished()
            }
        }
    }

    NsMiniButton {
        x: 322; y: 16
        icon: "minimize"
        onClicked: root.showMinimized()
    }
    NsMiniButton {
        x: 342; y: 16
        icon: "close"
        onClicked: Qt.quit()
    }

    // Bo'sh joydan sudrash
    MouseArea {
        width: 380; height: 120
        z: -1
        onPressed: root.startSystemMove()
    }
}
