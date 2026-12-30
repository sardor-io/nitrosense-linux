// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import ".."

// Barcha Ns* komponentlarni barcha holatlarda ko'rsatadi — ko'z bilan tekshirish uchun.
// Ochish: python3 -m app --gallery   Surat: tools/grab.py Gallery default out.png
// Yangi komponent qo'shish — faqat `entries` ga yozuv qo'shish.
Item {
    id: root

    implicitWidth: Theme.windowWidth
    implicitHeight: Theme.windowHeight

    // { name: "NsX", states: [{ label, props }] } — props Loader.setSource ga beriladi.
    // Har qator oxirida qo'shimcha "jonli" nusxa (props: live) — sichqon bilan sinash uchun.
    readonly property var entries: [
        { name: "NsToggle", states: [
            { label: "off", props: {} },
            { label: "on", props: { checked: true } },
            { label: "off disabled", props: { enabled: false } },
            { label: "on disabled", props: { checked: true, enabled: false } }
        ] },
        { name: "NsRadio", states: [
            { label: "normal", props: {} },
            { label: "hover", props: { forceHover: true } },
            { label: "checked", props: { checked: true } },
            { label: "checked hover", props: { checked: true, forceHover: true } }
        ] },
        { name: "NsButton", states: [
            { label: "normal", props: { text: "OK" } },
            { label: "hover", props: { text: "OK", forceHover: true } },
            { label: "pressed", props: { text: "OK", forcePressed: true } },
            { label: "disabled", props: { text: "Cancel", enabled: false } }
        ], live: { text: "Cancel" } },
        { name: "NsButton", states: [
            { label: "kmc normal", props: { variant: "keyboardMoreColor", text: "More color..." } },
            { label: "kmc hover", props: { variant: "keyboardMoreColor", text: "More color...", forceHover: true } },
            { label: "kmc pressed", props: { variant: "keyboardMoreColor", text: "More color...", forcePressed: true } },
            { label: "kmc disabled", props: { variant: "keyboardMoreColor", text: "More color...", enabled: false } }
        ], live: { variant: "keyboardMoreColor", text: "More color..." } },
        { name: "NsColorSwatch", states: [
            { label: "normal", props: { swatchColor: Theme.blue } },
            { label: "hover", props: { swatchColor: Theme.blue, forceHover: true } },
            { label: "checked", props: { swatchColor: Theme.blue, checked: true } },
            { label: "checked hover", props: { swatchColor: Theme.blue, checked: true, forceHover: true } },
            { label: "disabled", props: { swatchColor: Theme.blue, enabled: false } },
            { label: "qizil", props: { swatchColor: Theme.basicColors[0] } },
            { label: "oq checked", props: { swatchColor: Theme.basicColors[8], checked: true } }
        ], live: { swatchColor: Theme.basicColors[1] } },
        { name: "NsDirectionButton", states: [
            { label: "left", props: {} },
            { label: "left hover", props: { forceHover: true } },
            { label: "left checked", props: { checked: true } },
            { label: "right", props: { direction: "right" } },
            { label: "right hover", props: { direction: "right", forceHover: true } },
            { label: "right checked", props: { direction: "right", checked: true } }
        ], live: { direction: "right" } },
        { name: "NsBrightnessSlider", states: [
            { label: "1 (o'chiq)", props: { value: 1 } },
            { label: "3", props: { value: 3 } },
            { label: "5", props: { value: 5 } },
            { label: "3 disabled", props: { value: 3, enabled: false } }
        ], live: { value: 2 } },
        { name: "NsTitleButton", states: [
            { label: "planet9", props: { icon: "planet9" } },
            { label: "planet9 pressed", props: { icon: "planet9", forcePressed: true } },
            { label: "lighting", props: { icon: "lighting" } },
            { label: "sound hover", props: { icon: "sound", forceHover: true } },
            { label: "settings pressed", props: { icon: "settings", forcePressed: true } },
            { label: "minimize", props: { icon: "minimize" } },
            { label: "close hover", props: { icon: "close", forceHover: true } }
        ], live: { icon: "settings" } },
        { name: "NsFanModeButton", states: [
            { label: "auto checked", props: { mode: "auto", checked: true } },
            { label: "max hover", props: { mode: "max", forceHover: true } },
            { label: "custom", props: { mode: "custom" } }
        ], live: { mode: "max" } },
        { name: "NsSpeedSlider", states: [
            { label: "0", props: { value: 0 } },
            { label: "7", props: { value: 7 } },
            { label: "4 disabled", props: { value: 4, enabled: false } }
        ], live: { value: 5 } },
        { name: "NsAutoButton", states: [
            { label: "normal", props: {} },
            { label: "checked", props: { checked: true } },
            { label: "hover", props: { forceHover: true } },
            { label: "checked hover", props: { checked: true, forceHover: true } }
        ], live: {} },
        { name: "NsInfoButton", states: [
            { label: "normal", props: {} },
            { label: "hover", props: { forceHover: true } }
        ], live: {} },
        { name: "NsTab", states: [
            { label: "AC checked", props: { text: "AC", checked: true } },
            { label: "Battery", props: { text: "Battery" } },
            { label: "Battery hover", props: { text: "Battery", forceHover: true } }
        ], live: { text: "Battery" } },
        { name: "NsPowerModeButton", states: [
            { label: "saver", props: { mode: "saver" } },
            { label: "balance checked", props: { mode: "balance", checked: true } },
            { label: "performance hover", props: { mode: "performance", forceHover: true } }
        ], live: { mode: "saver" } },
        { name: "NsChartTooltip", states: [
            { label: "CPU", props: { time: "08:47:08", temperature: "60°", load: "14%" } },
            { label: "GPU idle", props: { idle: true, time: "08:47:08", message: "Discrete GPU is idle." } }
        ], live: { time: "12:00:00", temperature: "54°", load: "16%" } },
        { name: "NsOutlineButton", states: [
            { label: "normal", props: {} },
            { label: "hover", props: { forceHover: true } },
            { label: "pressed", props: { forcePressed: true } },
            { label: "disabled", props: { enabled: false } }
        ], live: {} },
        { name: "NsTrueHarmonyLogo", states: [
            { label: "logo", props: {} }
        ] },
        { name: "NsZoneColorButton", states: [
            { label: "normal", props: {} },
            { label: "hover", props: { forceHover: true } },
            { label: "pressed", props: { forcePressed: true } },
            { label: "disabled", props: { enabled: false } }
        ], live: { zoneColor: Theme.blue } },
        { name: "NsMoreColorButton", states: [
            { label: "normal", props: {} },
            { label: "hover", props: { forceHover: true } },
            { label: "pressed", props: { forcePressed: true } }
        ] },
        { name: "NsEyeIcon", states: [
            { label: "past", props: { bright: false } },
            { label: "yuqori", props: { bright: true } }
        ] },
        { name: "NsKeyboard", states: [
            { label: "4 zona qizil", props: {} },
            { label: "yorqinlik 1", props: { brightness: 1 } }
        ] },
        { name: "NsColorPicker", states: [
            { label: "#FF0000", props: {} }
        ], live: { color: Theme.blue } },
        { name: "NsReminderCheckBox", states: [
            { label: "normal", props: {} },
            { label: "hover", props: { forceHover: true } },
            { label: "checked", props: { checked: true } },
            { label: "checked hover", props: { checked: true, forceHover: true } }
        ], live: {} },
        { name: "NsMiniButton", states: [
            { label: "close", props: { icon: "close" } },
            { label: "close hover", props: { icon: "close", forceHover: true } },
            { label: "minimize pressed", props: { icon: "minimize", forcePressed: true } }
        ] },
        { name: "NsPopup", states: [
            { label: "ochiq (CoolBoost info o'lchami, dum x=38)", props: { opened: true } },
            { label: "dum chapda (rang popup'i)", props: { opened: true, tailSide: "left", tailY: 70, tailWidth: 12, tailHeight: 12, width: 280, height: 140 } }
        ], live: { opened: true } }
    ]

    Rectangle {
        anchors.fill: parent
        color: Theme.modalBg
    }

    Flickable {
        anchors.fill: parent
        contentWidth: width
        contentHeight: column.height + 48
        clip: true

        Column {
            id: column
            x: 24
            y: 24
            spacing: 28

            Text {
                text: "Gallery — " + root.entries.length + " qator"
                color: Theme.textWhite
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontLabel
            }

            Repeater {
                model: root.entries

                Row {
                    id: entryRow
                    required property var modelData
                    spacing: 24

                    Text {
                        width: 170
                        text: entryRow.modelData.name
                        color: Theme.textMid
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontBody
                    }

                    Repeater {
                        model: entryRow.modelData.states.concat([{ label: "jonli", props: entryRow.modelData.live || {} }])

                        Column {
                            id: cell
                            required property var modelData
                            spacing: 6

                            Loader {
                                Component.onCompleted: setSource(Qt.resolvedUrl("../components/" + entryRow.modelData.name + ".qml"),
                                                                 cell.modelData.props)
                            }
                            Text {
                                text: cell.modelData.label
                                color: cell.modelData.label === "jonli" ? Theme.accent : Theme.textDark
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSmall
                            }
                        }
                    }
                }
            }
        }
    }
}
