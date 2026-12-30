// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick

// Soxta backend. UI ma'lumotni faqat `backend` kontekst obyektidan oladi;
// keyin drayverga ulanganda shu xususiyat/metod nomlari saqlanadi.
// frozen: true — taymerlar to'xtaydi, qiymatlar o'zgarmaydi (tools/grab.py uchun).
QtObject {
    id: backend

    property bool frozen: false

    // --- Fanlar (§3) --------------------------------------------------------
    property string fanMode: "auto"          // "auto" | "max" | "custom"
    property bool coolBoost: false
    property int cpuFanRpm: 1554
    property int gpuFanRpm: 1851
    // Custom rejim: har fan uchun Auto tumbleri va 0–10 (×10%) slayder
    property bool cpuFanAuto: true
    property bool gpuFanAuto: true
    property int cpuFanLevel: 4
    property int gpuFanLevel: 4

    // Max rejimdagi RPM — skrinshotlar/04_fan_max.png (NOANIQLIKLAR.md #2)
    readonly property int cpuFanMaxRpm: 4918
    readonly property int gpuFanMaxRpm: 5769
    readonly property int cpuFanIdleRpm: 1554
    readonly property int gpuFanIdleRpm: 1851

    // --- Tizim -----------------------------------------------------------------
    property bool gfeInstalled: false        // GeForce Experience o'rnatilgan bo'lsa GFE tugmasi ko'rinadi (§2)

    // --- Sozlamalar (§5) — boshlang'ich holat 11-skrinshotdagidek ----------------
    property bool stickyKeys: false
    property bool winMenuKey: true
    property bool lcdOverdriveSupported: true   // false bo'lsa qator yashirinadi
    property bool lcdOverdrive: false
    property bool lcdReminderDismissed: false   // "Don't remind me again" (§10)
    property bool backlightTimeout: true        // "Backlight off after 30 seconds"

    // --- Klaviatura yoritgichi (§7) — boshlang'ich holat 14/17/19-skrinshotlardagidek ---
    property string lightingMode: "static"      // "static" | "dynamic"
    property int keyboardBrightness: 5          // 1 (o'chiq) – 5
    property var zoneColors: ["#ff0000", "#ff0000", "#ff0000", "#ff0000"]
    property var zoneEnabled: [true, true, true, true]
    property string lightEffect: "wave"         // "breathing" | "wave" | "zoom" | "shifting" | "neon"
    property int lightSpeed: 5                  // 1–9
    property string lightDirection: "left"      // "left" | "right"
    property color dynamicColor: "#ff0000"
    property var recentColors: []               // eng ko'pi 9 ta, yangisi boshida

    function setLightingMode(mode) { lightingMode = mode }
    function setKeyboardBrightness(v) { keyboardBrightness = Math.max(1, Math.min(5, v)) }
    function setZoneColor(i, c) { const a = zoneColors.slice(); a[i] = c.toString(); zoneColors = a }
    function setZoneEnabled(i, on) { const a = zoneEnabled.slice(); a[i] = on; zoneEnabled = a }
    function setLightEffect(e) { lightEffect = e }
    function setLightSpeed(v) { lightSpeed = Math.max(1, Math.min(9, v)) }
    function setLightDirection(d) { lightDirection = d }
    function setDynamicColor(c) { dynamicColor = c }
    function addRecentColor(c) {
        const s = c.toString()
        const a = recentColors.filter(x => x !== s)
        a.unshift(s)
        recentColors = a.slice(0, 9)
    }

    // --- Ovoz rejimi (§6, DTS) ------------------------------------------------
    // "shooter" | "rpg" | "strategy" | "movies" | "music" | "voice" | "automatic" | "custom"
    property string soundMode: "shooter"

    // --- Monitoring (§4.2) -----------------------------------------------------
    property string temperatureUnit: "C"     // "C" | "F" (sozlamalar, §5)
    property int cpuTemp: 54
    property int cpuTempMin: 41
    property int cpuTempMax: 57
    property int cpuLoad: 16
    property bool gpuIdle: true              // true bo'lsa UI "--" va "Discrete GPU is idle."
    property var gpuTemp: null               // gpuIdle da null
    property var gpuTempMin: null
    property var gpuTempMax: null
    property var gpuLoad: null              // gpuIdle da null
    readonly property int historyLength: 720 // 720 nuqta × 4 s
    property var cpuTempHistory: []
    property var cpuLoadHistory: []
    property var gpuTempHistory: []
    property var gpuLoadHistory: []
    property int initialSamples: 30          // ilova endigina ochilgandagi tarix (01-skrinshot: 30 nuqta = 38 px)
    property double lastSampleTime: 0        // oxirgi nuqta vaqti (ms) — tooltip vaqti shundan hisoblanadi

    // --- Power Plan (§4.1) ---------------------------------------------------
    property string powerSource: "ac"        // "ac" | "battery"
    property string powerPlanAc: "balance"   // "saver" | "balance" | "performance"
    property string powerPlanBattery: "balance"
    readonly property string powerPlan: powerSource === "ac" ? powerPlanAc : powerPlanBattery

    // --- Metodlar ------------------------------------------------------------
    function setFanMode(mode) {
        fanMode = mode
        if (mode === "auto")
            coolBoost = true
        else if (mode === "max")
            coolBoost = false
        _updateFans()
    }
    function setCoolBoost(on) { coolBoost = on; _updateFans() }
    function setCpuFanAuto(on) { cpuFanAuto = on; _updateFans() }
    function setGpuFanAuto(on) { gpuFanAuto = on; _updateFans() }
    function setCpuFanLevel(level) { cpuFanLevel = Math.max(0, Math.min(10, level)); _updateFans() }
    function setGpuFanLevel(level) { gpuFanLevel = Math.max(0, Math.min(10, level)); _updateFans() }
    function setPowerSource(source) { powerSource = source }
    function setPowerPlan(source, plan) {
        if (source === "battery")
            powerPlanBattery = plan
        else
            powerPlanAc = plan
    }
    function setTemperatureUnit(unit) { temperatureUnit = unit }
    function setStickyKeys(on) { stickyKeys = on }
    function setWinMenuKey(on) { winMenuKey = on }
    function setLcdOverdrive(on) { lcdOverdrive = on }
    function setLcdReminderDismissed(on) { lcdReminderDismissed = on }
    function setBacklightTimeout(on) { backlightTimeout = on }
    function setSoundMode(mode) { soundMode = mode }

    // --- Ichki simulyatsiya ----------------------------------------------------
    function _jitter(value, amount) {
        return value + Math.round((Math.random() * 2 - 1) * amount)
    }
    function _fanRpm(auto, level, idleRpm, maxRpm) {
        if (fanMode === "max")
            return maxRpm
        if (fanMode === "custom" && !auto)
            return Math.round(maxRpm * level / 10)
        return (coolBoost ? idleRpm + 800 : idleRpm)
    }
    function _updateFans() {
        const cpu = _fanRpm(cpuFanAuto, cpuFanLevel, cpuFanIdleRpm, cpuFanMaxRpm)
        const gpu = _fanRpm(gpuFanAuto, gpuFanLevel, gpuFanIdleRpm, gpuFanMaxRpm)
        cpuFanRpm = frozen || cpu === 0 ? cpu : _jitter(cpu, 30)
        gpuFanRpm = frozen || gpu === 0 ? gpu : _jitter(gpu, 30)
    }
    function _pushHistory(list, value) {
        const next = list.slice(list.length >= historyLength ? 1 : 0)
        next.push(value)
        return next
    }
    function _sample() {
        cpuTemp = Math.max(30, Math.min(95, _jitter(cpuTemp, 2)))
        cpuTempMin = Math.min(cpuTempMin, cpuTemp)
        cpuTempMax = Math.max(cpuTempMax, cpuTemp)
        cpuLoad = Math.max(0, Math.min(100, _jitter(cpuLoad, 5)))
        gpuTemp = gpuIdle ? null : Math.max(30, Math.min(95, _jitter(gpuTemp || 45, 2)))
        gpuLoad = gpuIdle ? null : Math.max(0, Math.min(100, _jitter(gpuLoad || 0, 5)))
        cpuTempHistory = _pushHistory(cpuTempHistory, cpuTemp)
        cpuLoadHistory = _pushHistory(cpuLoadHistory, cpuLoad)
        gpuTempHistory = _pushHistory(gpuTempHistory, gpuTemp)
        gpuLoadHistory = _pushHistory(gpuLoadHistory, gpuLoad)
        lastSampleTime = Date.now()
    }

    // RPM — har 5 s (§3.2)
    property Timer _fanTimer: Timer {
        interval: 5000
        repeat: true
        running: !backend.frozen
        onTriggered: backend._updateFans()
    }
    // Grafik — har 4 s (§4.2)
    property Timer _sampleTimer: Timer {
        interval: 4000
        repeat: true
        running: !backend.frozen
        onTriggered: backend._sample()
    }

    Component.onCompleted: {
        // Barqaror boshlang'ich tarix (frozen da ham bir xil): oxirgi nuqta joriy qiymatlarga teng
        const cpuT = [], cpuL = [], gpuT = [], gpuL = []
        for (let i = 0; i < initialSamples; ++i) {
            const k = initialSamples - 1 - i
            cpuT.push(i === initialSamples - 1 ? cpuTemp : 54 + Math.round(3 * Math.sin(k * 1.7)))
            cpuL.push(i === initialSamples - 1 ? cpuLoad : 16 + Math.round(4 * Math.sin(k * 2.3)))
            gpuT.push(null)
            gpuL.push(null)
        }
        cpuTempHistory = cpuT
        cpuLoadHistory = cpuL
        gpuTempHistory = gpuT
        gpuLoadHistory = gpuL
        // frozen: takrorlanuvchan vaqt (24-skrinshotdagi kabi 08:47:08)
        lastSampleTime = frozen ? new Date(2024, 0, 1, 8, 47, 8).getTime() : Date.now()
    }
}
