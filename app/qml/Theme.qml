// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
pragma Singleton
import QtQuick

// Ranglar — INTERFEYS.md §1.2, shrift — §1.3, o'zaro ta'sir — §1.4.
// Barcha o'lchamlar dizayn birligida (§1.1, 1320×760).
QtObject {
    id: theme

    // --- §1.1 Oyna ---------------------------------------------------------
    readonly property int windowWidth: 1320
    readonly property int windowHeight: 760

    // WPF UseLayoutRounding: koordinata qurilma pikseliga yaxlitlanadi (.NET Math.Round —
    // yarimda juftga). 125% da 2 → 2.5 px bo'ladi, original uni 2 ga tushiradi.
    // tools/grab.py masshtabni --dpr=<k> argumenti bilan beradi (kontent o'ramda kattalashtiriladi)
    readonly property real dpr: {
        for (const arg of Qt.application.arguments)
            if (arg.startsWith("--dpr="))
                return parseFloat(arg.substring(6))
        return Qt.application.screens.length > 0 ? Qt.application.screens[0].devicePixelRatio : 1
    }
    // 125% uchun qurilma pikselida qayta chizilgan fon (tools/make_hidpi_bg.py, NOANIQLIK #11)
    function hidpiAsset(name) {
        return Math.abs(dpr - 1.25) < 0.01 ? name.replace(".png", "@1.25x.png") : name
    }
    function snap(v) {
        const d = v * dpr
        const f = Math.floor(d)
        const r = d - f
        const n = r > 0.5 + 1e-6 ? f + 1 : r < 0.5 - 1e-6 ? f : (f % 2 === 0 ? f : f + 1)
        return n / dpr
    }

    // --- §1.2 Asosiy ranglar ----------------------------------------------
    readonly property color accent: "#E60000"        // tanlangan rejim, tumbler/slayder tugmachasi, harorat
    readonly property color accentDark: "#6E0000"    // yoqiq tumbler foni, slayder to'ldirilgan qismi
    readonly property color accentLight: "#FF0000"   // tanlangan rang katagi / yo'nalish strelkasi
    readonly property color load: "#FF7800"          // yuklanish grafigi va raqami
    readonly property color blue: "#00AEC7"          // DTS tanlangan matni, Planet9 bosilgan ikonkasi

    // Matn
    readonly property color textWhite: "#FFFFFF"     // panel sarlavhalari, RPM, CPU/GPU
    readonly property color textMid: "#808080"       // "Mode", Min/Max, zona nomlari, sarlavha ikonkalari
    readonly property color textDark: "#666666"      // "RPM", izohlar
    readonly property color textModeOff: "#4C4C4C"   // tanlanmagan fan/quvvat rejimi
    readonly property color textHover: "#B2B2B2"     // hover: rejimlar, strelka
    readonly property color iconHover: "#CCCCCC"     // hover: sarlavha ikonkalari, ✕
    readonly property color textTab: "#999999"       // tanlanmagan AC/Battery
    readonly property color textPopup: "#191919"      // CoolBoost info (02-skrinshot)
    readonly property color textPopupBlack: "#000000" // Sozlamalar, Ovoz popup'lari (11, 13-skrinshot)

    // Popup / modal
    readonly property color popupBg: "#DADADA"
    readonly property color popupDivider: "#999999"  // 1 px
    readonly property int popupDividerWidth: 1
    readonly property color panelDivider: "#333333"  // 2 px
    readonly property int panelDividerWidth: 2
    readonly property color modalBg: "#151515"
    readonly property color modalBorder: "#72706C"
    readonly property color modalContent: "#67000000" // ekranda #0D0D0D
    readonly property color modalMask: "#B3000000"    // 70% qora

    // Tumbler (§9.2)
    readonly property color toggleOnBg: accentDark
    readonly property color toggleOnKnob: accent
    readonly property color toggleOffBg: "#242424"
    readonly property color toggleOffKnob: "#4C4C4C"

    // Radio (§9.3)
    readonly property color radioOuter: "#4C4C4C"
    readonly property color radioInner: "#3E3E3E"

    // Tab
    readonly property color tabNormal: "#1E1E1E"
    readonly property color tabHover: "#282828"
    readonly property color tabSelected: "#333333"

    // Slayder
    readonly property color sliderTrack: "#333333"
    readonly property color sliderTrackDisabled: "#242424"
    readonly property color sliderKnobDisabled: "#333333"

    readonly property color sliderKnobShadow: "#000000"   // DropShadowEffect, opacity 0.6
    readonly property color sliderFill: accentDark
    readonly property color sliderKnob: accent

    // Tugmalar (§9.4) — basic va keyboard_more_color
    readonly property color buttonBg: "#0A0A0A"
    readonly property color buttonBorder: "#3C3C3C"
    readonly property color buttonHoverBg: "#191919"
    readonly property color buttonHoverBorder: "#4C4C4C"
    readonly property color buttonPressedBg: "#72706C"
    readonly property color buttonPressedBorder: "#9A9690"
    readonly property color kmcPressedBg: "#FF0000"
    readonly property color kmcPressedBorder: "#6E0000"
    readonly property color buttonText: "#FFFFFF"

    // Rang katagi (§9.5)
    readonly property color swatchBorder: "#808080"
    readonly property color swatchHover: "#A8A8A8"
    readonly property color swatchChecked: "#FF0000"
    readonly property color swatchCheckedInner: "#FFFFFF"

    // Yo'nalish tugmasi (§9.6)
    readonly property color dirBg: "#80000000"
    readonly property color dirBorder: "#FF000000"
    readonly property color dirArrow: "#5A5A5A"
    readonly property color dirHoverBg: "#67000000"
    readonly property color dirHoverBorder: "#CD4C4C4C"
    readonly property color dirHoverArrow: "#B2B2B2"
    readonly property color dirCheckedBg: "#1A000000"
    readonly property color dirCheckedBorder: "#67E60000"
    readonly property color dirCheckedArrow: "#FF0000"

    // Sarlavha tugmalari (§2.1)
    readonly property color titleIcon: textMid            // #808080
    readonly property color titleIconHover: iconHover     // #CCCCCC
    readonly property color titleIconPressed: accent      // Planet9 da Theme.blue
    readonly property color titleIconShadow: "#000000"    // blur 2, depth 0.756, 315°, opacity 0.6

    // Fan rejim tugmalari (§3.1)
    readonly property color fanModeNormal: textModeOff    // #4C4C4C
    readonly property color fanModeHover: textHover       // #B2B2B2
    readonly property color fanModeChecked: accent
    readonly property color fanModeSeparator: "#B3333333" // xaml; ustiga opacity 0.7 (NOANIQLIK #8)
    readonly property real fanModeSeparatorOpacity: 0.7

    // Custom "Auto" tugmasi (§3.3, AutoCheckBoxStyle)
    readonly property color autoStroke: "#333333"
    readonly property color autoCheckedStroke: accent
    readonly property color autoCheckedFill: "#1AE60000"
    readonly property color autoCheckedText: accent
    readonly property color autoHoverStroke: "#666666"
    readonly property color autoHoverFill: "#1A000000"
    readonly property color autoHoverText: "#666666"
    readonly property color autoText: "#333333"         // xaml AutoCheckBoxTextBlockStyle; 06-skrinshot

    // Speed slayder belgilari (−/+)
    readonly property color sliderSign: "#333333"

    // ⓘ tugmasi (§3.4)
    readonly property color infoCircle: "#FFFFFF"
    readonly property color infoCircleHover: accent
    readonly property color infoGlyph: "#000000"

    // LCD eslatma katakchasi (§10, ReminderCheckBoxStyle)
    readonly property color reminderBoxFill: "#E6E6E6"

    // Popup (§9.1)
    readonly property color popupShadow: "#000000"        // blur 6, opacity 0.6
    readonly property color popupHint: textMid            // #808080 — 10px izoh

    // Grafik tooltip'i — gradient
    readonly property color tooltipTop: "#333333"
    readonly property color tooltipBottom: "#1E1E1E"

    // Basic colors (yoritgich)
    readonly property var basicColors: ["#FF0000", "#FFA000", "#FFFF00", "#00FF00", "#00AEC7",
                                        "#001EFF", "#FF00FF", "#AA00FF", "#FFFFFF"]

    // --- §1.3 Shrift -------------------------------------------------------
    // Birinchi tanlov — app/assets/fonts dagi Selawik, keyin Segoe UI, keyin Noto Sans.
    readonly property FontLoader selawikRegular: FontLoader {
        source: Qt.resolvedUrl("../assets/fonts/selawk.ttf")
    }
    readonly property FontLoader selawikBold: FontLoader {
        source: Qt.resolvedUrl("../assets/fonts/selawkb.ttf")
    }
    readonly property string fontFamily: {
        if (selawikRegular.status === FontLoader.Ready)
            return selawikRegular.name
        const families = Qt.fontFamilies()
        if (families.indexOf("Segoe UI") >= 0)
            return "Segoe UI"
        return "Noto Sans"
    }

    // O'lchamlar px da (font.pixelSize)
    readonly property int fontRpm: 28         // Bold — RPM raqamlari
    readonly property int fontValue: 28       // harorat va yuklanish raqamlari
    readonly property int fontLabel: 18       // "CPU"/"GPU", "%", modal sarlavhalari
    readonly property int fontTitle: 16       // panel sarlavhalari, CoolBoost™, zonalar, °C/°F
    readonly property int fontMode: 15        // fan va quvvat rejimlari
    readonly property int fontBody: 14        // sozlamalar, "Mode", tablar, tooltip, tugmalar
    readonly property int fontSmall: 12       // "RPM", Min/Max, CoolBoost izohi, Planet9
    readonly property int fontAuto: 11        // Custom rejimdagi "Auto"
    readonly property int fontHint: 10        // CoolBoost izohining 2-qatori
    // Kasr o'lchamlar pixelSize da bo'lmaydi — font.pointSize (px × 0.75) bilan beriladi
    readonly property real fontGpuIdlePt: 12.5 * 0.75   // §4.2 "Discrete GPU is idle."
    readonly property real fontRgbPt: 13.33 * 0.75      // §7.6 R/G/B

    // --- §1.4 O'zaro ta'sir -----------------------------------------------
    // Hover/tanlash/popup animatsiyasiz — Behavior/Transition ishlatilmaydi.
    readonly property real disabledOpacity: 0.4
    readonly property real iconShadowOpacity: 0.6
}
