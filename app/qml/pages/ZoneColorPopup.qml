// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import ".."
import "../components"

// Zona rang popup'i — INTERFEYS §7.5, 15-skrinshot, olchamlar/08.
// Zona rang tugmasining o'ng tomonida: (tugma.x + 25, tugma.y − 60), 280×140, dum chapda (uch (0,70)).
// Ichki koordinatalar gövdaga nisbatan (gövda = popup.x + 12).
NsPopup {
    id: popup

    property int zone: -1
    signal moreColorRequested(int zone)

    width: 280; height: 140
    tailSide: "left"
    tailY: 70
    tailWidth: 12; tailHeight: 12

    component Heading: Text {
        color: Theme.textPopup
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
    }

    Heading { x: 12; y: Theme.snap(4.8); text: qsTr("Basic colors") }
    Repeater {
        model: Theme.basicColors
        NsColorSwatch {
            required property string modelData
            required property int index
            x: Theme.snap(13.6 + 27.2 * index); y: Theme.snap(27.2)
            swatchColor: modelData
            checked: popup.zone >= 0 && Qt.colorEqual(backend.zoneColors[popup.zone], modelData)
            onClicked: { backend.setZoneColor(popup.zone, modelData); popup.close() }
        }
    }

    Heading { x: 12; y: Theme.snap(59.2); text: qsTr("Recent colors") }
    Repeater {
        model: 9
        NsColorSwatch {
            required property int index
            readonly property var c: backend.recentColors[index]
            x: Theme.snap(13.6 + 27.2 * index); y: Theme.snap(81.6)
            enabled: c !== undefined
            swatchColor: c !== undefined ? c : Theme.textHover
            checked: c !== undefined && popup.zone >= 0 && Qt.colorEqual(backend.zoneColors[popup.zone], c)
            onClicked: { backend.setZoneColor(popup.zone, c); popup.close() }
        }
    }

    NsMoreColorButton {
        x: 0; y: 108
        onClicked: popup.moreColorRequested(popup.zone)
    }
}
