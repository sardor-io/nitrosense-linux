// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// Radio tugma — INTERFEYS §9.3, xaml SettingRadioButton_Style.
// Shakl: oltiburchak (28×20), ichida kichik oltiburchak. Animatsiya yo'q.
Item {
    id: root

    implicitWidth: 28
    implicitHeight: 20

    property bool checked: false
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed

    signal clicked()
    signal toggled(bool checked)

    activeFocusOnTab: true

    // Bosilganda faqat yoqiladi; o'chirish guruh tomonidan
    function activate() {
        root.clicked()
        if (!root.checked) {
            root.toggled(true)
            // backend bog'lanishi (checked: backend.x) yangilagan bo'lsa — tegmaymiz, aks holda bog'lanish uziladi
            if (!root.checked)
                root.checked = true
        }
    }

    Keys.onSpacePressed: if (enabled) activate()
    Keys.onReturnPressed: if (enabled) activate()
    Keys.onEnterPressed: if (enabled) activate()

    Shape {
        // checked: xaml `selected` Viewbox 0.5 siljishi (qurilma pikseliga yaxlitlanadi)
        x: root.checked ? Theme.snap(0.5) : 0
        y: root.checked ? Theme.snap(0.5) : 0
        width: 28
        height: 20
        preferredRendererType: Shape.CurveRenderer

        // Tashqi oltiburchak; hover (checked emas) da 1 px qizil kontur
        ShapePath {
            fillColor: Theme.radioOuter
            strokeColor: (root.hovered && !root.checked) ? Theme.accent : "transparent"
            strokeWidth: (root.hovered && !root.checked) ? 1 : 0
            PathSvg { path: "M8,0 L20,0 L28,10 L20,20 L8,20 L0,10 Z" }
        }

        // Ichki oltiburchak
        ShapePath {
            fillColor: root.checked ? Theme.accent : Theme.radioInner
            strokeColor: "transparent"
            strokeWidth: 0
            PathSvg { path: "M9.859,4 L18.116,4 L22.975,10 L18.116,16 L9.859,16 L5,10 Z" }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        onClicked: root.activate()
    }
}
