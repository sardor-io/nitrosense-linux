// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// Tumbler — INTERFEYS §9.2 (SettingCheckBox_ControlTemplate).
// Track va tugmacha — kesilgan burchakli olti burchak (SVG path), radius yo'q.
// Hover/pressed/focus vizuali yo'q; animatsiya yo'q.
Item {
    id: root

    property bool checked: false
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed

    signal toggled(bool checked)
    signal clicked()

    implicitWidth: 52
    implicitHeight: 20
    opacity: enabled ? 1.0 : Theme.disabledOpacity
    activeFocusOnTab: true
    layer.enabled: !enabled   // xira holatda butun komponent bir butun sifatida

    function toggle() {
        const want = !checked
        toggled(want)
        // backend bog'lanishi (checked: backend.x) yangilagan bo'lsa — tegmaymiz, aks holda bog'lanish uziladi
        // va keyin backend o'zgartirgan qiymat (masalan Auto → CoolBoost) tumblerda ko'rinmay qoladi
        if (checked !== want)
            checked = want
        clicked()
    }

    // Track 52x20
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            strokeWidth: 0
            fillColor: root.checked ? Theme.toggleOnBg : Theme.toggleOffBg
            PathSvg { path: "M10,0 L42,0 52,10 42,20 10,20 0,10 Z" }
        }
    }

    // Tugmacha 26x16, y=2; x=23 (yoqiq) / 3 (o'chiq)
    Shape {
        x: Theme.snap(root.checked ? 23 : 3)
        y: Theme.snap(2)
        width: 26
        height: 16
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            strokeWidth: 0
            fillColor: root.checked ? Theme.toggleOnKnob : Theme.toggleOffKnob
            PathSvg { path: "M8,0 L18,0 26,8 18,16 8,16 0,8 Z" }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        onClicked: root.toggle()
    }

    Keys.onSpacePressed: if (enabled) toggle()
    Keys.onReturnPressed: if (enabled) toggle()
    Keys.onEnterPressed: if (enabled) toggle()
}
