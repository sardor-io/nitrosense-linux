// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import ".."
import "../components"

// Planet9 popup'i — INTERFEYS §8, 23-skrinshot.
// Popup (866.4, 92): dum 12 px (23-skrinshot; uchi Planet9 markazida), gövda (866.4, 104) 260×184.
NsPopup {
    id: popup

    x: Theme.snap(866.4); y: 92
    width: 260; height: 196
    tailX: 130
    tailWidth: 12; tailHeight: 12

    // §1.4: fokus "Join Now" ga (NsPopup o'zi fokus olgandan keyin)
    onOpenedChanged: if (opened) Qt.callLater(() => joinNow.forceActiveFocus())

    Image {
        x: Theme.snap(8.8); y: Theme.snap(8.8)
        width: 240; height: 60
        source: "../../assets/img_planet9_small.png"
    }
    Text {
        x: 8; y: Theme.snap(77.6)
        width: 240
        wrapMode: Text.WordWrap
        text: qsTr("Team up, level up or choose your battlefield at PLANET9 esports social platform.")
        color: Theme.textDark
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall
    }
    NsOutlineButton {
        id: joinNow
        x: Theme.snap(59.2); y: Theme.snap(143.2)
        text: qsTr("Join Now")
        onClicked: Qt.openUrlExternally("https://p9.gg/NitroSense")
    }
}
