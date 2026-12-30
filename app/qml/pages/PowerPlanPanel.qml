// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import ".."
import "../components"

// Power Plan paneli — INTERFEYS §4.1. Koordinatalar mutlaq (§1.1). Ma'lumot faqat backend dan.
// Tab faqat ko'rinishni almashtiradi (qaysi manba rejimlari ko'rsatiladi); boshlanishda joriy manba.
// Har tab o'z tanlovini saqlaydi (xaml GroupName AC_level / Battery_level).
Item {
    id: root

    implicitWidth: Theme.windowWidth
    implicitHeight: Theme.windowHeight

    property string tab: backend.powerSource          // "ac" | "battery"
    readonly property string selectedPlan: tab === "ac" ? backend.powerPlanAc : backend.powerPlanBattery

    Text {
        x: Theme.snap(120.8); y: 388     // 01-skrinshot: json 121.6 dan 1 px chapda
        text: qsTr("Power Plan")
        color: Theme.textWhite
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontTitle
    }
    Text {
        x: Theme.snap(124.8); y: Theme.snap(420.8)
        text: qsTr("Mode")
        color: Theme.textMid
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
    }

    // Tablar va ostidagi 2 px chiziq (TabControl BorderThickness 0,2,0,0)
    NsTab {
        x: Theme.snap(109.6); y: Theme.snap(445.6)
        text: qsTr("AC")
        checked: root.tab === "ac"
        onClicked: root.tab = "ac"
    }
    NsTab {
        x: Theme.snap(229.6); y: Theme.snap(445.6)
        text: qsTr("Battery")
        checked: root.tab === "battery"
        onClicked: root.tab = "battery"
    }
    Rectangle {
        x: Theme.snap(101.6); y: Theme.snap(477.6)
        width: 256; height: 2
        color: Theme.panelDivider
    }

    // Rejimlar
    Repeater {
        model: ["saver", "balance", "performance"]
        NsPowerModeButton {
            required property string modelData
            required property int index
            x: Theme.snap(100.8)
            y: Theme.snap(485.6 + 72 * index)
            mode: modelData
            checked: root.selectedPlan === modelData
            onClicked: backend.setPowerPlan(root.tab, modelData)
        }
    }
    Repeater {
        model: [549.6, 621.6]   // 01-skrinshot: chiziq qatorlari 687–688 / 777–778 px
        Rectangle {
            required property real modelData
            x: Theme.snap(119.2)
            y: Theme.snap(modelData)
            width: 220
            height: 2
            color: Theme.fanModeSeparator
            opacity: Theme.fanModeSeparatorOpacity
        }
    }
}
