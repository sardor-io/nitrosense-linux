// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import ".."
import "../components"

// ⚙ Sozlamalar popup'i — INTERFEYS §5, 11/12-skrinshotlar.
// Popup (894.4, 85): dum 15 px (uchi ⚙ markazida), gövda (894.4, 100) 340×240.
// Ichki koordinatalar gövdaga nisbatan (abs − (894.4, 100)).
NsPopup {
    id: popup

    x: Theme.snap(894.4); y: Theme.snap(85)
    width: 340; height: 255
    tailX: 244
    tailWidth: 15; tailHeight: 15

    component Row: Text {
        x: Theme.snap(15.2)
        color: Theme.textPopupBlack
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
    }
    component Divider: Rectangle {
        x: Theme.snap(15.2)
        width: 315; height: Theme.popupDividerWidth
        color: Theme.popupDivider
    }
    component Unit: Text {
        y: Theme.snap(114.4)
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontTitle
        property bool selected
        color: selected ? Theme.accent : Theme.textMid
    }

    Row { y: Theme.snap(12.8); text: qsTr("Advanced Settings"); font.bold: true }

    Row { y: 44; text: qsTr("Sticky keys") }
    NsToggle {
        x: Theme.snap(278.4); y: Theme.snap(42.4)
        checked: backend.stickyKeys
        onToggled: on => backend.setStickyKeys(on)
    }
    Divider { y: Theme.snap(70.2) }

    Row { y: 80; text: qsTr("Windows and menu key") }
    NsToggle {
        x: Theme.snap(278.4); y: Theme.snap(79.2)
        checked: backend.winMenuKey
        onToggled: on => backend.setWinMenuKey(on)
    }
    Divider { y: Theme.snap(106.2) }

    Row { y: 116; text: qsTr("Temperature units") }
    NsRadio {
        x: Theme.snap(219.2); y: Theme.snap(115.2)
        checked: backend.temperatureUnit === "C"
        onClicked: backend.setTemperatureUnit("C")
    }
    Unit { x: Theme.snap(248); text: "˚C"; selected: backend.temperatureUnit === "C" }
    NsRadio {
        x: Theme.snap(283.2); y: Theme.snap(115.2)
        checked: backend.temperatureUnit === "F"
        onClicked: backend.setTemperatureUnit("F")
    }
    Unit { x: Theme.snap(312); text: "˚F"; selected: backend.temperatureUnit === "F" }
    Divider { y: Theme.snap(142.2) }

    Row { y: 152; text: qsTr("LCD Overdrive"); visible: backend.lcdOverdriveSupported }
    NsToggle {
        x: Theme.snap(278.4); y: Theme.snap(151.2)
        visible: backend.lcdOverdriveSupported
        checked: backend.lcdOverdrive
        onToggled: on => backend.setLcdOverdrive(on)
    }

    Row { y: Theme.snap(182.4); text: qsTr("Keyboard Settings"); font.bold: true }

    Row {
        y: Theme.snap(212.8)
        width: 230
        wrapMode: Text.WordWrap
        text: qsTr("Backlight off after 30 seconds")
    }
    NsToggle {
        x: Theme.snap(278.4); y: 212
        checked: backend.backlightTimeout
        onToggled: on => backend.setBacklightTimeout(on)
    }
}
