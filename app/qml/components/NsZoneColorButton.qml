// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// Zona rang tugmasi — INTERFEYS §9.4 color_button, xaml color_button_ControlTemplate.
// 20×20: ramka (pastki o'ng burchagi 45° kesilgan) + ichida 16×16 @(2,2) zona rangi (xuddi shunday kesilgan).
// Disabled: ramka #999999 (burchak uchburchagisiz), oq "taqiq" belgisi 10×10 @(14,12), opacity 0.4.
// Animatsiya yo'q. Popup ochuvchi — toggle mantiq tashqarida.
Item {
    id: root

    implicitWidth: 20
    implicitHeight: 20

    property color zoneColor: Theme.accentLight
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed

    signal clicked()

    activeFocusOnTab: true
    opacity: enabled ? 1.0 : 0.4

    Keys.onSpacePressed: if (enabled) root.clicked()
    Keys.onReturnPressed: if (enabled) root.clicked()
    Keys.onEnterPressed: if (enabled) root.clicked()

    Shape {
        x: 0
        y: 0
        width: 20
        height: 20
        preferredRendererType: Shape.CurveRenderer

        // Ramka
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: !root.enabled ? Theme.popupDivider
                     : root.pressed ? Theme.textWhite
                     : root.hovered ? Theme.iconHover
                     : Theme.popupDivider
            PathSvg { path: "M0,0 L20,0 L20,11 L11,20 L0,20 Z" }
        }
        // Burchakdagi kichik uchburchak (disabled'da yo'q)
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: root.pressed ? Theme.textWhite
                     : root.hovered ? Theme.iconHover
                     : Theme.popupDivider
            PathSvg { path: root.enabled ? "M20,15 L20,20 L15,20 Z" : "" }
        }
    }

    // Ichki zona rangi 16×16 @(2,2); WPF layout rounding bilan joyi yaxlitlanadi (125% da 2.5 -> 2 px)
    Shape {
        x: Theme.snap(2)
        y: Theme.snap(2)
        width: 16
        height: 16
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: root.zoneColor
            PathSvg { path: "M0,0 L16,0 L16,7 L7,16 L0,16 Z" }
        }
    }

    // Disabled belgisi (xaml: 10×10 @(14,12), oq; soya e'tiborsiz)
    Shape {
        visible: !root.enabled
        width: 24
        height: 22
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: Theme.textWhite
            PathSvg { path: "M21.7077,15.7067L17.7067,19.7076C18.0983,19.895 18.5369,20 19,20 19.4142,20 19.8089,19.9161 20.1678,19.7643 20.8856,19.4606 21.4607,18.8856 21.7643,18.1678 21.9161,17.8088 22,17.4142 22,17 22,16.5369 21.8951,16.0983 21.7077,15.7067Z M19,14C18.5858,14 18.1912,14.0839 17.8324,14.2357 17.4735,14.3875 17.1503,14.6072 16.8788,14.8786 16.6074,15.1501 16.3877,15.4733 16.2359,15.8322 16.0841,16.1911 16.0002,16.5858 16.0002,17 16.0002,17.4631 16.1051,17.9017 16.2925,18.2935L20.2936,14.2924C19.9019,14.105 19.4632,14 19,14Z M19,12C19.6904,12 20.3481,12.1399 20.9463,12.3929 21.5445,12.6459 22.0832,13.012 22.5356,13.4644 22.988,13.9168 23.3541,14.4555 23.6071,15.0537 23.8601,15.6519 24,16.3096 24,17 24,19.0711 22.741,20.848 20.9463,21.6071 20.3481,21.8601 19.6904,22 19,22 18.3097,22 17.652,21.8601 17.0538,21.6071 15.2593,20.848 14,19.0711 14,17 14,16.3096 14.1399,15.6519 14.3929,15.0537 14.899,13.8574 15.8575,12.8989 17.0538,12.3929 17.652,12.1399 18.3097,12 19,12Z" }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        onClicked: root.clicked()
    }
}
