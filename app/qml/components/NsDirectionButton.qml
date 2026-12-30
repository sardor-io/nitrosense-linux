// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import ".."

// Yo'nalish tugmasi (yoritgich effekti) — INTERFEYS §9.6, xaml Drection4way{Left,Right}Style.
// Shakl 61×37.01, pastki burchaklar qiya. Animatsiya yo'q. Disabled — vizual o'zgarmaydi.
Item {
    id: root

    implicitWidth: 61
    implicitHeight: 37

    property string direction: "left"   // "left" | "right"
    property bool checked: false
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed
    readonly property bool showHover: hovered && !checked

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

    // Tugma shakli (SVG `btn`)
    Shape {
        width: 61
        height: 37.0139
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.checked ? Theme.dirCheckedBg : root.showHover ? Theme.dirHoverBg : Theme.dirBg
            strokeColor: root.checked ? Theme.dirCheckedBorder : root.showHover ? Theme.dirHoverBorder : Theme.dirBorder
            strokeWidth: 1
            PathSvg { path: "M0.5,0.5 L60.5,0.5 L60.5,30.6396 L54.6915,36.5139 L6.3085,36.5139 L0.5,30.6396 Z" }
        }
    }

    // Soya: strelka tagida (arrow ustida qayta chiziladi; software renderer da effekt yo'q — strelka baribir ko'rinadi)
    MultiEffect {
        anchors.fill: arrow
        visible: root.checked
        source: arrow
        autoPaddingEnabled: true
        shadowEnabled: true
        shadowColor: Theme.blue
        shadowOpacity: 0.6
        shadowBlur: 0.25
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 0
    }

    // Strelka (SVG `icon_Effect`); checked da DropShadow (xaml: #00AEC7, blur 8, opacity 0.6, depth 0)
    Shape {
        id: arrow
        x: Theme.snap(root.direction === "right" ? 17.5 : 16.5)
        y: Theme.snap(10.5)
        width: 27
        height: 16
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: root.checked ? Theme.dirCheckedArrow : root.showHover ? Theme.dirHoverArrow : Theme.dirArrow
            strokeColor: "transparent"
            strokeWidth: 0
            PathSvg {
                path: root.direction === "right"
                    ? "M-0.0001,5.9999 L1.9999,5.9999 L1.9999,9.9999 L-0.0001,9.9999 Z M4.0,5.9999 L8.0,5.9999 L8.0,9.9999 L4.0,9.9999 Z M14.9999,0.0 L26.9999,8.0 L14.9999,16.0 L18.0,10.0 L10.0,10.0 L9.9999,5.9999 L18.0,5.9999 Z"
                    : "M25.0,6.0 L27.0,6.0 L27.0,10.0 L25.0,10.0 Z M19.0,6.0 L23.0,6.0 L23.0,10.0 L19.0,10.0 Z M12.0,0.0 L9.0,6.0 L16.9999,6.0 L17.0001,10.0 L9.0,10.0 L12.0,16.0 L0.0,8.0 Z"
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
