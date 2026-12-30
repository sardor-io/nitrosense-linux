// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// Zona rang popup'idagi "More color..." tugmasi — INTERFEYS §7.5, xaml More_Color_Button.
// 268x32, tepasida 1 px chiziq; hover #B2B2B2, pressed #FF0000 + oq matn. Animatsiya yo'q.
Item {
    id: root

    implicitWidth: 268
    implicitHeight: 32

    property string text: "More color..."
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed

    signal clicked()

    activeFocusOnTab: true
    Keys.onSpacePressed: if (enabled) root.clicked()
    Keys.onReturnPressed: if (enabled) root.clicked()
    Keys.onEnterPressed: if (enabled) root.clicked()

    // Fon (pressed ustun)
    Rectangle {
        anchors.fill: parent
        color: root.pressed ? Theme.accentLight
             : root.hovered ? Theme.textHover
             : "transparent"
        opacity: root.enabled ? 1 : 0.4
    }

    // Tepa chiziq
    Rectangle {
        x: 0; y: 0
        width: root.width
        height: Theme.popupDividerWidth
        color: Theme.popupDivider
    }

    // PNG 32x32, mazmun (4,7)..(28,25) → tugmada 24x18 @(12,7)
    Image {
        x: 8; y: 0
        width: 32; height: 32
        source: Qt.resolvedUrl("../../assets/ic_morecolor.png")
        fillMode: Image.Stretch
        smooth: true
        opacity: root.enabled ? 1 : 0.4
    }

    Text {
        x: 45
        y: Theme.snap((root.height - height) / 2)
        text: root.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
        color: root.pressed ? Theme.textWhite : Theme.textPopup
        opacity: root.enabled ? 1 : 0.4
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        onClicked: root.clicked()
    }
}
