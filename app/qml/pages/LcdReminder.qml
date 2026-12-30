// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import ".."
import "../components"

// LCD Overdrive eslatmasi (Reminder) — INTERFEYS §10, popup_historyclear.xaml.
// 560×200, asosiy oyna markazida (CenterOwner → 380,280). WPF da alohida modal oyna:
// niqob yo'q, lekin ostidagi oynaga bosish o'tmaydi. ✕, OK va Esc yopadi.
// Grid: ustunlar 47 | 473 | 20 | 20; qatorlar 15 | 16 | 3 | 108 | 36 | 22.
Item {
    id: root

    implicitWidth: Theme.windowWidth
    implicitHeight: Theme.windowHeight
    visible: opened

    property bool opened: false
    signal closed()
    function open() { opened = true }
    function close() { if (opened) { opened = false; closed() } }

    // Fokus kechiktiriladi: yopilayotgan popup fokusni o'z tugmasiga qaytargandan keyin olinadi
    onOpenedChanged: if (opened) Qt.callLater(() => forceActiveFocus())
    Keys.onEscapePressed: close()

    // Modal: ostidagi oyna bosilmaydi (niqobsiz)
    MouseArea { anchors.fill: parent }

    Item {
        id: dialog
        x: 380; y: 280
        width: 560; height: 200

        // Fon: xaml path 560×340 da chizilgan va Stretch=Fill bilan 560×200 ga siqilgan.
        // Soya WPF oynasi (560×200) chegarasida kesiladi — shuning uchun clip.
        Item {
            anchors.fill: parent
            clip: true
        Item {
            id: bgSource
            anchors.fill: parent
            layer.enabled: true
            visible: false
            Shape {
                x: -4.99976 * 1; y: -4.00006 * 200 / 340
                width: 570; height: 348
                preferredRendererType: Shape.CurveRenderer
                transform: Scale { yScale: 200 / 340 }
                ShapePath {
                    strokeWidth: -1
                    fillColor: Theme.modalBg
                    PathSvg { path: "M545.499,4.00006L25.4997,4.00006 4.99976,23.9999 4.99991,323.999 25.4998,343.999 545.5,343.999 565,323.999 565,23.9999 545.499,4.00006z" }
                }
            }
        }
        MultiEffect {
            anchors.fill: bgSource
            source: bgSource
            autoPaddingEnabled: true
            shadowEnabled: true
            shadowColor: Theme.popupShadow
            shadowOpacity: 0.6
            shadowBlur: 0.25            // BlurRadius 8
        }
        }
        // Ramka #72706C — o'z o'lchamida (data bbox 4.16..564.16 × 4.28..204.28)
        Shape {
            x: -4.16; y: -4.28
            width: 570; height: 210
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                fillColor: Theme.modalBorder
                fillRule: ShapePath.OddEvenFill
                PathSvg { path: "M544.66,4.28L564.16,24.2798 564.16,184.28 544.66,204.28 24.6598,204.28 4.15997,184.28 4.15985,24.2798 24.6597,4.28 164.16,4.28 404.16,4.28 544.66,4.28z M563.16,183.866L563.16,24.6942 544.245,5.28 402.659,5.28 398.16,8.28 170.16,8.28 165.66,5.28 25.0739,5.28 5.15973,24.6942 5.15985,183.866 25.074,203.28 544.245,203.28 563.16,183.866z M4.15973,188.28L20.1599,204.28 12.1599,204.28 4.15973,196.28 4.15973,188.28z M548.16,204.28L564.16,188.28 564.16,196.28 556.16,204.28 548.16,204.28z" }
            }
        }

        // Ogohlantirish belgisi (uchburchak ichida "!"), #67000000, 180.019×151.999 @(47,27)
        Shape {
            x: 47; y: 27
            width: 180.019; height: 151.999
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                fillColor: Theme.modalContent
                fillRule: ShapePath.WindingFill
                PathSvg { path: "M90.0095,-1.52588E-05L180.019,151.999 0,151.999 90.0095,-1.52588E-05z M80.9984,53.0037L80.9984,107.995 98.9958,107.995 98.9958,53.0037 80.9984,53.0037z M80.9983,117.979L80.9983,136.007 98.9957,136.007 98.9957,117.979 80.9983,117.979z" }
            }
        }

        // ✕ — content_close 20×16 @(520,15)
        Item {
            x: 520; y: 15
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

        // Sarlavha (qator 34..68, vertikal markaz) va matn (y 68 dan, eni 473, o'raladi)
        Text {
            x: 47; y: 34
            height: 34
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Reminder")
            color: Theme.textWhite
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontLabel
        }
        Text {
            x: 47; y: 68
            width: 473
            wrapMode: Text.WordWrap
            text: qsTr("To get the best Overdrive performance, please keep maximum screen refresh rate.")
            color: Theme.textTab
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
        }

        // "Don't remind me again" — qator 142..178, vertikal markaz; Label padding 5
        NsReminderCheckBox {
            id: dontRemind
            x: 47; y: 148
            checked: backend.lcdReminderDismissed
            onToggled: on => backend.setLcdReminderDismissed(on)
        }
        Text {
            x: 84; y: 142
            height: 36
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Don't remind me again")
            color: Theme.textMid
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
            MouseArea { anchors.fill: parent; onClicked: dontRemind.toggled(dontRemind.checked = !dontRemind.checked) }
        }

        // OK — xaml Grid.Column="2" (yo'q ustun → oxirgi ustun 367..520), markazda
        NsButton {
            x: Theme.snap(383.5); y: 142
            text: qsTr("OK")
            onClicked: root.close()
        }
    }
}
