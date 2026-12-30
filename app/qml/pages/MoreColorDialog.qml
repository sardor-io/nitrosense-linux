// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import ".."
import "../components"

// More color oynasi — INTERFEYS §7.6, more_color_picker.xaml, 16-skrinshot, olchamlar/09.
// 480×364 @(420,198.4), niqob ostida; OK — rang qo'llanadi va Recent ga qo'shiladi.
Item {
    id: root

    implicitWidth: Theme.windowWidth
    implicitHeight: Theme.windowHeight
    visible: opened

    property bool opened: false
    property color initialColor: Theme.accentLight
    signal accepted(color c)
    signal closed()
    function open(c) { initialColor = c; picker.color = c; opened = true }
    function close() { if (opened) { opened = false; closed() } }

    onOpenedChanged: if (opened) forceActiveFocus()
    Keys.onEscapePressed: close()

    Rectangle {
        anchors.fill: parent
        color: Theme.modalMask
        MouseArea { anchors.fill: parent }
    }

    Item {
        x: 420; y: Theme.snap(198.4)
        width: 480; height: 364

        // Fon va ramka — xaml path'lari (Stretch=Fill: data bbox 4.32..484.32 → 0..480)
        Item {
            x: -4.32; y: -4.28
            width: 488; height: 372
            Shape {
                id: bg
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                layer.enabled: true
                visible: false
                ShapePath {
                    strokeWidth: -1
                    fillColor: Theme.modalBg
                    PathSvg { path: "M464.82,4.28027L24.8196,4.28027 4.31976,24.2802 4.31976,348.28 24.8196,368.28 464.82,368.28 484.32,348.28 484.32,24.2802 464.82,4.28027z" }
                }
            }
            MultiEffect {
                anchors.fill: bg
                source: bg
                autoPaddingEnabled: true
                shadowEnabled: true
                shadowColor: Theme.popupShadow
                shadowOpacity: 0.6
                shadowBlur: 0.25
            }
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    fillColor: Theme.modalBorder
                    fillRule: ShapePath.OddEvenFill
                    PathSvg { path: "M464.82,4.28009L484.32,24.2799 484.32,348.28 464.82,368.28 24.8199,368.28 4.3201,348.28 4.3201,24.2799 24.8199,4.28009 124.32,4.28009 364.32,4.28009 464.82,4.28009z M483.32,347.866L483.32,24.6942 464.406,5.28009 362.82,5.28009 358.32,8.28009 130.32,8.28009 125.82,5.28009 25.2341,5.28009 5.31998,24.6942 5.31998,347.866 25.2341,367.28 464.406,367.28 483.32,347.866z M4.31985,352.28L20.32,368.28 12.32,368.28 4.31985,360.28 4.31985,352.28z M468.32,368.28L484.32,352.28 484.32,360.28 476.32,368.28 468.32,368.28z" }
                }
            }
        }
        MouseArea { anchors.fill: parent; z: -1 }

        Text {
            x: Theme.snap(44.8); y: Theme.snap(21.6)
            text: qsTr("Color")
            color: Theme.textWhite
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontLabel
        }

        // ✕ (content_close)
        Item {
            x: 440; y: Theme.snap(16)
            width: 20; height: 16
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    fillColor: closeMouse.pressed ? Theme.accent : closeMouse.containsMouse ? Theme.iconHover : Theme.textMid
                    PathSvg { path: "M0.000366270542144775,-1.19209289550781E-07L3.86241245269775,0.0068359375 10,6.08954000473022 16.1377773284912,0.0068359375 19.9997997283936,-1.19209289550781E-07 11.927661895752,7.99982023239136 20,16 16.1380767822266,15.993200302124 10,9.91016006469727 3.86192274093628,15.993200302124 0,16 8.07246780395508,7.99982023239136 0.000366270542144775,-1.19209289550781E-07z" }
                }
            }
            MouseArea { id: closeMouse; anchors.fill: parent; hoverEnabled: true; onClicked: root.close() }
        }

        NsColorPicker {
            id: picker
            x: Theme.snap(44.8); y: Theme.snap(60.8)
        }

        NsButton {
            x: 195.2; y: Theme.snap(300.8)
            text: qsTr("OK")
            onClicked: { root.accepted(picker.current); root.close() }
        }
        NsButton {
            x: Theme.snap(320.8); y: Theme.snap(300.8)
            text: qsTr("Cancel")
            onClicked: root.close()
        }
    }
}
