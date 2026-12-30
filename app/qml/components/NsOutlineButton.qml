// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// "Join Now" konturli tugma — INTERFEYS §8, xaml Mobile_button_Get_Started_ControlTemplate.
// Kontur 1 px (ichkariga), hover/pressed fon #666666 ning 10% / 52/255 qismi. Animatsiya yo'q.
Item {
    id: root

    implicitWidth: 140
    implicitHeight: 29

    property string text: "Join Now"
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed

    signal clicked()

    activeFocusOnTab: true
    Keys.onSpacePressed: if (enabled) root.clicked()
    Keys.onReturnPressed: if (enabled) root.clicked()
    Keys.onEnterPressed: if (enabled) root.clicked()

    // Fon (hover/pressed); pressed ustun
    Rectangle {
        anchors.fill: parent
        color: root.pressed ? Qt.alpha(Theme.textDark, 52 / 255)
             : root.hovered ? Qt.alpha(Theme.textDark, 0.1)
             : "transparent"
        opacity: root.enabled ? 1 : 0.4
    }

    // Kontur: tashqi to'rtburchak minus ichki (1 px)
    Shape {
        anchors.fill: parent
        opacity: root.enabled ? 1 : 0.4
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: Theme.popupDivider
            fillRule: ShapePath.OddEvenFill
            PathSvg {
                path: "M0,0 L" + root.width + ",0 L" + root.width + "," + root.height + " L0," + root.height
                    + " Z M1,1 L" + (root.width - 1) + ",1 L" + (root.width - 1) + "," + (root.height - 1)
                    + " L1," + (root.height - 1) + " Z"
            }
        }
    }

    Text {
        anchors.centerIn: parent
        text: root.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall
        color: Theme.textDark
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
