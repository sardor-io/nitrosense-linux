// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import "components"
import "pages"

// Asosiy oyna — §1.1, §2. Ramkasiz, o'lchami o'zgarmaydi, bo'sh joydan sudraladi.
Window {
    id: root

    width: Theme.windowWidth
    height: Theme.windowHeight
    minimumWidth: width
    maximumWidth: width
    minimumHeight: height
    maximumHeight: height
    flags: Qt.Window | Qt.FramelessWindowHint
    color: "transparent"
    title: "NitroSense"
    visible: true

    Image {
        width: Theme.windowWidth; height: Theme.windowHeight   // aniq o'lcham: 125% da 1:1 qurilma pikseli
        source: "../assets/" + Theme.hidpiAsset("img_bg_nitro.png")
        smooth: false

        // Bo'sh joydan sudrab ko'chirish
        MouseArea {
            anchors.fill: parent
            onPressed: root.startSystemMove()
        }
    }

    // Panellar foni — §2: 1152×624 @ (84,92)
    Image {
        x: 84
        y: 92
        source: "../assets/" + Theme.hidpiAsset("img_bg_newboard_nitro.png")
        width: 1152; height: 624
        smooth: false
    }

    // --- §2.1 Sarlavha tugmalari (chapdan o'ngga; tab tartibi Planet9 → Lighting → Sound → Settings)
    // +0.8 tuzatishlar 01-skrinshotdan o'lchangan (125% da 1 px): WPF Viewbox ichidagi joylashuv yaxlitlanishi.
    // Popup/modal'lar keyingi bosqichlarda — hozircha signal beriladi.
    signal planet9Requested()
    signal lightingRequested()
    signal soundRequested()
    signal settingsRequested()

    // GFE — faqat GeForce Experience o'rnatilgan bo'lsa (§2); opacity 0.6 / hover 0.9 / bosilgan 1.0
    Image {
        x: 872; y: 53
        width: 104; height: 28
        visible: backend.gfeInstalled
        source: "../assets/btn_gfe.png"
        opacity: gfeMouse.pressed ? 1.0 : gfeMouse.containsMouse ? 0.9 : 0.6
        MouseArea {
            id: gfeMouse
            anchors.fill: parent
            hoverEnabled: true
        }
    }

    // Popup ochuvchi tugmalar — toggle (§1.4); bir vaqtda bitta popup
    property string openPopup: ""        // "" | "settings" | "sound" | "planet9"
    function togglePopup(name) { openPopup = openPopup === name ? "" : name }

    NsTitleButton {
        id: planet9Button
        x: 987; y: Theme.snap(55); width: 18; height: 27
        icon: "planet9"
        onClicked: { root.planet9Requested(); root.togglePopup("planet9") }
    }
    NsTitleButton {
        id: lightingButton
        x: 1025; y: Theme.snap(54.8); width: 35; height: 26
        icon: "lighting"
        onClicked: { root.lightingRequested(); root.openPopup = ""; lightingModal.open() }
    }
    NsTitleButton {
        id: soundButton
        x: 1075; y: Theme.snap(54.8); width: 35; height: 26
        icon: "sound"
        onClicked: { root.soundRequested(); root.togglePopup("sound") }
    }
    NsTitleButton {
        id: settingsButton
        x: Theme.snap(1125.8); y: 54; width: 26; height: 26
        icon: "settings"
        onClicked: { root.settingsRequested(); root.togglePopup("settings") }
    }
    NsTitleButton {
        x: Theme.snap(1166.8); y: 57; width: 28; height: 20
        icon: "minimize"
        onClicked: root.showMinimized()
    }
    NsTitleButton {
        x: Theme.snap(1209.8); y: 57; width: 26; height: 20
        icon: "close"
        onClicked: Qt.quit()
    }

    // --- Panellar
    PowerPlanPanel {
        anchors.fill: parent
    }
    MonitoringPanel {
        anchors.fill: parent
    }
    FanControlPanel {             // oxirida: CoolBoost popup boshqa panellar ustida bo'lsin
        anchors.fill: parent
    }

    // --- Popup'lar (§5, §6, §8): ochiq holat openPopup dan; yopilganda fokus ochgan tugmaga qaytadi (§1.4)
    component PopupHost: Connections {
        required property Item popup
        required property string name
        required property Item opener
        target: root
        function onOpenPopupChanged() {
            if (root.openPopup === name) popup.open()
            else if (popup.opened) popup.close()
        }
        property Connections back: Connections {
            target: popup
            function onClosed() {
                if (root.openPopup === name) root.openPopup = ""
                opener.forceActiveFocus()
            }
        }
    }
    LightingModal {
        id: lightingModal
        anchors.fill: parent
        z: 100
        onClosed: lightingButton.forceActiveFocus()
    }
    property alias lightingOpen: lightingModal.opened      // grab.py / test uchun
    property alias lightingZonePopup: lightingModal.debugZonePopup
    property alias lightingMoreColor: lightingModal.debugMoreColor
    // LCD Overdrive eslatmasi (§10): tumbler o'zgarganda, "Don't remind" belgilanmagan bo'lsa
    LcdReminder {
        id: lcdReminder
        anchors.fill: parent
        z: 10000                     // popup'lar (z 9999) ustida — alohida modal oyna kabi
        // WPF da eslatma alohida oyna: fokus o'tganda StaysOpen=False popup yopiladi
        onOpenedChanged: if (opened) root.openPopup = ""
    }
    property alias reminderOpen: lcdReminder.opened        // grab.py / test uchun
    Connections {
        target: backend
        function onLcdOverdriveChanged() { if (!backend.lcdReminderDismissed) lcdReminder.open() }
    }
    SettingsPopup { id: settingsPopup }
    SoundModePopup { id: soundPopup }
    Planet9Popup { id: planet9Popup }
    PopupHost { popup: settingsPopup; name: "settings"; opener: settingsButton }
    PopupHost { popup: soundPopup; name: "sound"; opener: soundButton }
    PopupHost { popup: planet9Popup; name: "planet9"; opener: planet9Button }
}
