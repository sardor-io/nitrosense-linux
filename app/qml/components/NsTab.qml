// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// Power Plan tabi (AC/Battery) — INTERFEYS §4.1, xaml PowerPlan_TabItem_ControlTemplate.
// Trapetsiya 120×32, kontur yo'q. Trigger tartibi: IsMouseOver, so'ng IsSelected (checked ustun).
// Hover'da matn rangi o'zgarmaydi. Animatsiya yo'q.
Item {
    id: root

    implicitWidth: 120
    implicitHeight: 32

    property string text: "AC"
    property bool checked: false
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed

    signal clicked()
    signal toggled(bool checked)

    activeFocusOnTab: true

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
        width: 120
        height: 32
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.checked ? Theme.tabSelected
                     : root.hovered ? Theme.tabHover : Theme.tabNormal
            strokeColor: "transparent"
            strokeWidth: 0
            PathSvg { path: "M0,12 L12,0 L108,0 L120,12 L120,32 L0,32 Z" }
        }
    }

    Text {
        x: Theme.snap((root.width - width) / 2)
        y: Theme.snap((root.height - height) / 2)
        text: root.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
        color: root.checked ? Theme.textWhite : Theme.textTab
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        onClicked: root.activate()
    }
}
