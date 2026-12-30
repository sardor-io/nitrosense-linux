// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// Fan Custom "Auto" checkbox-tugmasi — INTERFEYS §3.3, xaml AutoCheckBoxStyle.
// 80×20 olti burchakli kontur (chamfer 10), stroke 1 (WPF Stretch=Fill: stroke shakl ichida).
// Matn doim markazda; CPU/GPU dagi joylashuvni (HorizontalAlignment) sahifa beradi.
// Animatsiya yo'q. Disabled — vizual o'zgarmaydi (xaml da IsEnabled trigger bo'sh).
Item {
    id: root

    implicitWidth: 80
    implicitHeight: 20

    property bool checked: false
    property string text: "Auto"
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed

    signal clicked()
    signal toggled(bool checked)

    activeFocusOnTab: true

    function activate() {
        const want = !root.checked
        root.toggled(want)
        if (root.checked !== want)     // backend bog'lanishini uzmaslik uchun
            root.checked = want
        root.clicked()
    }

    Keys.onSpacePressed: if (enabled) activate()
    Keys.onReturnPressed: if (enabled) activate()
    Keys.onEnterPressed: if (enabled) activate()

    // Hover IsChecked dan keyin — ustun
    Shape {
        width: 80
        height: 20
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.hovered ? Theme.autoHoverFill : root.checked ? Theme.autoCheckedFill : "transparent"
            strokeColor: root.hovered ? Theme.autoHoverStroke : root.checked ? Theme.autoCheckedStroke : Theme.autoStroke
            strokeWidth: 1
            joinStyle: ShapePath.MiterJoin
            PathSvg { path: "M79.5,10 L69.625,19.5 L10.375,19.5 L0.5,10 L10.375,0.5 L69.625,0.5 Z" }
        }
    }

    Text {
        anchors.centerIn: parent
        text: root.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontAuto
        color: root.hovered ? Theme.autoHoverText : root.checked ? Theme.autoCheckedText : Theme.autoText
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        onClicked: root.activate()
    }
}
