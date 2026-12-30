// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// Matnli tugma (INTERFEYS §9.4): "basic" yoki "keyboardMoreColor".
// Shakl: o'ng-pastki va chap-pastki burchaklar 8 px qiya kesilgan (SVG dan).
Item {
    id: root

    property string variant: "basic"
    property string text: "OK"
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed
    readonly property bool isKmc: variant === "keyboardMoreColor"

    signal clicked()

    implicitWidth: isKmc ? 192.8 : 120
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    opacity: enabled ? 1.0 : Theme.disabledOpacity
    layer.enabled: !enabled   // xira holatda butun komponent bir butun sifatida
    activeFocusOnTab: true

    Keys.onSpacePressed: if (enabled) root.clicked()
    Keys.onReturnPressed: if (enabled) root.clicked()
    Keys.onEnterPressed: if (enabled) root.clicked()

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            // stroke 1 px (SVG dagi qiymat), yo'l yarim piksel ichkariga surilgan
            strokeWidth: 1
            fillColor: root.pressed ? (root.isKmc ? Theme.kmcPressedBg : Theme.buttonPressedBg)
                     : root.hovered ? Theme.buttonHoverBg : Theme.buttonBg
            strokeColor: root.pressed ? (root.isKmc ? Theme.kmcPressedBorder : Theme.buttonPressedBorder)
                       : root.hovered ? Theme.buttonHoverBorder : Theme.buttonBorder
            PathSvg {
                path: "M0.5,0.5 L" + (root.width - 0.5) + ",0.5 L" + (root.width - 0.5) + "," + (root.height - 8)
                    + " L" + (root.width - 8) + "," + (root.height - 0.5)
                    + " L8," + (root.height - 0.5) + " L0.5," + (root.height - 8) + " Z"
            }
        }
    }

    // more_color ikonkasi: SVG da vektor yo'q, PNG ishlatildi
    Image {
        visible: root.isKmc
        // PNG 32×32, mazmun (4,7)..(28,25) → tugmada 24×18 @(8,9)
        x: 4; y: 2
        width: 32; height: 32
        source: Qt.resolvedUrl("../../assets/ic_morecolor.png")
        fillMode: Image.Stretch
        smooth: true
    }

    Text {
        x: 0
        width: root.width
        height: root.height
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.text
        color: Theme.buttonText
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
        font.weight: Font.Normal
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        onClicked: root.clicked()
    }
}
