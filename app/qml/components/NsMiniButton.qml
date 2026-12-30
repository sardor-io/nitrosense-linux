// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import ".."

// Splash burchagidagi kichik tugmalar — INTERFEYS §10, xaml mini_CloseButton / mini_MinimizeButton
// shablonlari (ikonkalar/mini_*_ControlTemplate.svg dagi `d`). Fill: normal #333333 / hover #666666 /
// pressed #E60000 (pressed hover'dan ustun). Animatsiya yo'q. Soya har holatda: #000, opacity 1,
// BlurRadius 8, ShadowDepth 0 (PSStyle_100.xaml 8372). Minimize path 14x10 (tugma 13x10, Canvas klip qilmaydi).
Item {
    id: root

    property string icon: "close"   // "close" | "minimize"
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed

    signal clicked()

    implicitWidth: 13
    implicitHeight: 10
    activeFocusOnTab: false

    readonly property var paths: ({
        "close": "M0,0 L2.93103408813477,0.00341996108181775 6.49998950958252,3.54675006866455 10.0689945220947,0.00341996108181775 13,0 7.963791847229,5 13,10 10.0689945220947,9.99660015106201 6.49998950958252,6.453200340271 2.93103408813477,9.99660015106201 0,10 5.03628730773926,5 0,0 z",
        "minimize": "M1.99989175796509,8 L14,8 11.9999885559082,10 0,10 1.99989175796509,8 z"
    })

    Shape {
        id: glyph
        width: 14
        height: 10
        layer.enabled: true
        visible: false
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.pressed ? Theme.accent : root.hovered ? Theme.textDark : Theme.panelDivider
            strokeColor: "transparent"
            strokeWidth: 0
            PathSvg { path: root.paths[root.icon] }
        }
    }

    MultiEffect {
        anchors.fill: glyph
        source: glyph
        autoPaddingEnabled: true
        shadowEnabled: true
        shadowColor: Theme.titleIconShadow
        shadowOpacity: 1
        shadowBlur: 0.25            // PSStyle_100.xaml 8372: BlurRadius 8 / 32, ShadowDepth 0
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        onClicked: root.clicked()
    }
}
