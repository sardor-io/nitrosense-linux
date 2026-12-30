// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// Rang katagi — INTERFEYS §9.5, xaml ColorRadioButtonStyle.
// Tashqi 24×24 maydon (hover/checked rangi), ichida 20×20 @(2,2) to'rtburchak:
// fill = swatchColor, 2 px kontur chetga markazlangan (1..3 va 21..23 oralig'i).
// Animatsiya yo'q.
Item {
    id: root

    implicitWidth: 24
    implicitHeight: 24

    property color swatchColor: Theme.accentLight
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

    // Tashqi maydon (out_side_Rectangle); disabled holatda chizilmaydi.
    // xaml: IsChecked trigger IsMouseOver'dan keyin — checked ustun.
    Rectangle {
        width: 24
        height: 24
        visible: root.enabled
        color: root.checked ? Theme.swatchChecked
             : root.hovered ? Theme.swatchHover
             : "transparent"
    }

    // content_Rectangle: 20×20 @(2,2), joyi WPF layout rounding bilan yaxlitlanadi.
    // WPF Stroke (2) geometriya ICHIDA va yaxlitlanmaydi — 125% da 2.5 px, chetida yarim aralash piksel.
    // Rectangle.border Qt da butun pikselga yaxlitlanadi (3 px), shuning uchun kontur Shape bilan.
    Item {
        x: Theme.snap(2)
        y: Theme.snap(2)
        width: 20
        height: 20

        Rectangle {
            anchors.fill: parent
            visible: root.enabled
            color: root.swatchColor
        }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: 0
                strokeColor: "transparent"
                fillColor: (root.checked && root.enabled) ? Theme.swatchCheckedInner : Theme.swatchBorder
                fillRule: ShapePath.OddEvenFill
                PathSvg { path: "M0,0 L20,0 L20,20 L0,20 Z M2,2 L18,2 L18,18 L2,18 Z" }
            }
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
