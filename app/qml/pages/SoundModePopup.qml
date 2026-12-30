// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import ".."
import "../components"

// Ovoz rejimi (DTS) popup'i — INTERFEYS §6, 13-skrinshot. Sound tugmasi ochadi (NOANIQLIK #10).
// Popup (964, 84.8): dum 12 px (13-skrinshot; uchi Sound markazida), gövda (964, 96.8) 260×415.2.
NsPopup {
    id: popup

    x: 964; y: Theme.snap(84.8)
    width: 260; height: 427.2
    tailX: Theme.snap(129.2)
    tailWidth: 12; tailHeight: 12

    // §1.4: fokus "Shooter" ga (NsPopup o'zi fokus olgandan keyin)
    onOpenedChanged: if (opened) Qt.callLater(() => modes.itemAt(0).forceActiveFocus())

    NsTrueHarmonyLogo { x: Theme.snap(38.4); y: 8 }

    Text {
        x: Theme.snap(2.8); y: 48   // matn markazi abs 1096.8 (json)
        width: 260
        horizontalAlignment: Text.AlignHCenter
        text: qsTr("Content Mode")
        color: Theme.textPopupBlack
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
        font.bold: true
    }

    Repeater {
        id: modes
        model: [
            { key: "shooter", text: qsTr("Shooter") },
            { key: "rpg", text: qsTr("RPG") },
            { key: "strategy", text: qsTr("Strategy") },
            { key: "movies", text: qsTr("Movies") },
            { key: "music", text: qsTr("Music") },
            { key: "voice", text: qsTr("Voice") },
            { key: "automatic", text: qsTr("Automatic") },
            { key: "custom", text: qsTr("Custom Audio") }
        ]
        NsRadio {
            id: radio
            required property var modelData
            required property int index
            readonly property bool selected: backend.soundMode === modelData.key
            x: 16
            y: Theme.snap(76.8 + 33.6 * index)
            checked: selected
            onClicked: backend.setSoundMode(modelData.key)

            Text {
                x: Theme.snap(39.2); y: Theme.snap(-0.8)
                text: radio.modelData.text
                // Tanlangan matn moviy (§6, 13-skrinshot), qolganlari #666666
                color: radio.selected ? Theme.blue : Theme.textDark
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontTitle
                MouseArea {
                    anchors.fill: parent
                    onClicked: backend.setSoundMode(radio.modelData.key)
                }
            }
        }
    }

    Text {
        x: 16; y: Theme.snap(344.8)
        width: 228   // xaml 210.4 — Selawik kengroq; satr bo'linishi originaldagidek ("...internal" / "speaker ... only")
        wrapMode: Text.WordWrap
        text: qsTr("* Acer TrueHarmony supports internal speaker and 3.5mm output devices only")
        color: Theme.textDark
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall
    }
}
