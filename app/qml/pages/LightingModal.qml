// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import ".."
import "../components"

// Klaviatura yoritgichi modal oynasi — INTERFEYS §7, popup_lighting.xaml, olchamlar/07, 10.
// Koordinatalar mutlaq (§1.1). Niqob butun oyna ustida; Esc va ✕ yopadi.
Item {
    id: root

    implicitWidth: Theme.windowWidth
    implicitHeight: Theme.windowHeight
    visible: opened

    property bool opened: false
    signal closed()
    function open() { opened = true }
    function close() { if (opened) { opened = false; closed() } }

    readonly property bool dynamicMode: backend.lightingMode === "dynamic"

    // grab.py / test uchun: zona rang popup'ini (0–3) yoki More color oynasini ("zone0".."zone3", "dynamic") ochish
    property int debugZonePopup: -1
    property string debugMoreColor: ""
    onDebugZonePopupChanged: if (debugZonePopup >= 0) Qt.callLater(() => toggleZonePopup(debugZonePopup, zoneButtons.itemAt(debugZonePopup).button))
    onDebugMoreColorChanged: if (debugMoreColor !== "") Qt.callLater(() => openMoreColor(debugMoreColor === "dynamic" ? "dynamic" : "zone", debugMoreColor === "dynamic" ? -1 : Number(debugMoreColor.slice(4))))

    onOpenedChanged: if (opened) forceActiveFocus()
    Keys.onEscapePressed: close()

    // Niqob — §1.2 #B3000000; ostidagi oynaga bosish o'tmaydi
    Rectangle {
        anchors.fill: parent
        color: Theme.modalMask
        MouseArea { anchors.fill: parent }
    }

    // --- Oyna: fon #151515 (soya bilan) va ramka #72706C, 20 px qiya burchaklar (xaml "gray"/"frame")
    Item {
        id: frame
        x: Theme.snap(225.3); y: Theme.snap(135.9)   // 14-skrinshot: xaml 226.1 dan 1 px chapda
        width: 867.84; height: 488.16

        Shape {
            id: gray
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            layer.enabled: true
            visible: false
            ShapePath {
                strokeWidth: -1
                fillColor: Theme.modalBg
                PathSvg { path: "M843.92,4.07983L23.9201,4.07977 3.92017,24.08 3.92004,464.08 23.92,484.08 843.92,484.08 863.92,464.08 863.92,24.0798 843.92,4.07983z" }
            }
        }
        MultiEffect {
            anchors.fill: gray
            source: gray
            autoPaddingEnabled: true
            shadowEnabled: true
            shadowColor: Theme.popupShadow
            shadowOpacity: 0.6
            shadowBlur: 0.25            // BlurRadius 8
        }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                fillColor: Theme.modalBorder
                fillRule: ShapePath.OddEvenFill
                PathSvg { path: "M843.92,4.07996L863.92,24.08 863.92,464.08 843.92,484.08 23.92,484.08 3.91998,464.08 3.92004,24.08 23.92,4.07996 313.92,4.08002 553.001,4.07996 843.92,4.07996z M862.933,463.673L862.933,24.4941 843.506,5.08002 552.42,5.08002 547.92,8.08002 319.92,8.08002 315.42,5.08002 24.3342,5.07996 4.90662,24.4941 4.90665,463.673 24.3342,483.08 843.506,483.08 862.933,463.673z M3.91998,468.08L19.92,484.08 11.92,484.08 3.91998,476.08 3.91998,468.08z M847.92,484.08L863.92,468.08 863.92,476.08 855.92,484.08 847.92,484.08z" }
            }
        }
        // Oyna ichiga bosish niqobga o'tmasin
        MouseArea { anchors.fill: parent; z: -1 }
    }

    component Label: Text {
        color: Theme.textWhite
        font.family: Theme.fontFamily
    }

    // Sarlavha "Keyboard Lighting" — 18px, ikki TextBlock
    Label { x: Theme.snap(269.6); y: 168; text: qsTr("Keyboard"); font.pixelSize: Theme.fontLabel }
    Label { x: Theme.snap(354.4); y: 168; text: qsTr("Lighting"); font.pixelSize: Theme.fontLabel }

    // ✕ — content_close 20×16: #808080 / hover #CCCCCC / bosilgan #E60000
    Item {
        id: closeButton
        x: 1048; y: 156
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

    // Static / Dynamic — NsRadio + 16px #808080 yorliq
    Repeater {
        model: [{ mode: "static", x: 269.6, text: qsTr("Static"), tx: 302.4 },
                { mode: "dynamic", x: 370.4, text: qsTr("Dynamic"), tx: 403.2 }]
        Item {
            required property var modelData
            NsRadio {
                x: Theme.snap(modelData.x); y: Theme.snap(207.2)
                checked: backend.lightingMode === modelData.mode
                onClicked: backend.setLightingMode(modelData.mode)
            }
            Text {
                x: Theme.snap(modelData.tx); y: Theme.snap(205.6)
                text: modelData.text
                color: Theme.textMid
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontTitle
                MouseArea { anchors.fill: parent; onClicked: backend.setLightingMode(modelData.mode) }
            }
        }
    }

    // Yorqinlik: ko'z ikonkalari + slayder (1–5, qo'yib yuborilganda qo'llanadi)
    NsEyeIcon { x: Theme.snap(879.2); y: Theme.snap(205.6); bright: false }   // 14-skrinshot
    NsBrightnessSlider {
        x: Theme.snap(914.4); y: Theme.snap(199.2)
        value: backend.keyboardBrightness
        onMoved: v => backend.setKeyboardBrightness(v)
    }
    NsEyeIcon { x: Theme.snap(1051.2); y: Theme.snap(205.6); bright: true }

    // Kontent maydoni 816×364, radius 4, #67000000 — ikkala rejimda bir xil (14/17-skrinshot; NOANIQLIK #4)
    Rectangle {
        x: 252; y: Theme.snap(234.4)
        width: 816; height: 364
        radius: 4
        color: Theme.modalContent
    }

    // --- Static: klaviatura va 4 zona ustuni
    Item {
        anchors.fill: parent
        visible: !root.dynamicMode

        NsKeyboard {
            id: keyboard
            x: 292; y: Theme.snap(263.2)      // 14-skrinshot (tashqi kontur)
            zoneColors: backend.zoneColors
            zoneEnabled: backend.zoneEnabled
            brightness: backend.keyboardBrightness
        }

        Repeater {
            id: zoneButtons
            model: 4
            Item {
                required property int index
                readonly property Item button: zoneButton
                readonly property real colX: 286.4 + 195.2 * index
                Text {
                    x: Theme.snap(colX); y: 516
                    width: 160
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("Zone %1").arg(index + 1)
                    color: Theme.textMid
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTitle
                }
                NsToggle {
                    x: Theme.snap(322.4 + 195.2 * index); y: Theme.snap(553.6)
                    checked: backend.zoneEnabled[index]
                    onToggled: on => backend.setZoneEnabled(index, on)
                }
                NsZoneColorButton {
                    id: zoneButton
                    x: Theme.snap(390.4 + 195.2 * index); y: Theme.snap(553.6)
                    enabled: backend.zoneEnabled[index]
                    zoneColor: backend.zoneColors[index]
                    onClicked: root.toggleZonePopup(index, zoneButton)
                }
                // Ustunlar orasidagi ajratgich 2×80 #333333
                Rectangle {
                    visible: index > 0
                    x: Theme.snap(colX - 18.4); y: 508   // 14-skrinshot: chiziq 635..734 px
                    width: 2; height: 80
                    color: Theme.panelDivider
                }
            }
        }
    }

    // --- Dynamic (§7.4): effektlar, tezlik, yo'nalish, ranglar
    component DynLabel: Text {
        color: Theme.textMid
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontTitle     // xaml Label FontSize 16 (19-skrinshotda matn eni tasdiqlaydi)
    }
    // Effektga qarab: rang bloki va yo'nalish faolmi (INTERFEYS:402–408)
    readonly property bool colorsActive: ["breathing", "zoom", "shifting"].indexOf(backend.lightEffect) >= 0
    readonly property bool directionActive: ["wave", "shifting"].indexOf(backend.lightEffect) >= 0

    Item {
        anchors.fill: parent
        visible: root.dynamicMode

        DynLabel { x: 264; y: Theme.snap(239.2); text: qsTr("Light Effects") }
        Repeater {
            model: [{ key: "breathing", text: qsTr("Breathing"), x: 268.8, y: 276.8 },
                    { key: "wave", text: qsTr("Wave"), x: 268.8, y: 312.8 },
                    { key: "zoom", text: qsTr("Zoom"), x: 268.8, y: 348.8 },
                    { key: "shifting", text: qsTr("Shifting"), x: 529.6, y: 276.8 },
                    { key: "neon", text: qsTr("Neon"), x: 529.6, y: 312.8 }]
            Item {
                required property var modelData
                NsRadio {
                    x: Theme.snap(modelData.x); y: Theme.snap(modelData.y)
                    checked: backend.lightEffect === modelData.key
                    onClicked: backend.setLightEffect(modelData.key)
                }
                DynLabel {
                    x: Theme.snap(modelData.x + 32.8); y: Theme.snap(modelData.y - 3.2)
                    text: modelData.text
                    MouseArea { anchors.fill: parent; onClicked: backend.setLightEffect(modelData.key) }
                }
            }
        }

        DynLabel { x: 264; y: Theme.snap(405.6); text: qsTr("Speed") }
        NsSpeedSlider {
            x: 272; y: Theme.snap(442.4)
            from: 1; to: 9
            value: backend.lightSpeed
            onMoved: v => backend.setLightSpeed(v)
        }

        DynLabel { x: 504; y: Theme.snap(405.6); text: qsTr("Direction"); visible: root.directionActive }   // faqat Wave/Shifting (17–22)
        NsDirectionButton {
            x: 504; y: Theme.snap(444.8)
            direction: "left"
            visible: root.directionActive
            checked: backend.lightDirection === "left"
            onClicked: backend.setLightDirection("left")
        }
        NsDirectionButton {
            x: Theme.snap(569.6); y: Theme.snap(444.8)
            direction: "right"
            visible: root.directionActive
            checked: backend.lightDirection === "right"
            onClicked: backend.setLightDirection("right")
        }

        // Rang kataklari va "More color..." — effekt rangni qo'llamasa xira (opacity 0.4); kataklar rangini saqlaydi
        Item {
            anchors.fill: parent

            Item {
                anchors.fill: parent
                opacity: root.colorsActive ? 1 : Theme.disabledOpacity
                layer.enabled: !root.colorsActive
            DynLabel { x: Theme.snap(268.8); y: Theme.snap(514.4); text: qsTr("Basic colors"); font.pixelSize: Theme.fontLabel }
            Repeater {
                model: Theme.basicColors
                NsColorSwatch {
                    required property string modelData
                    required property int index
                    x: 268 + 24 * index; y: Theme.snap(545.6)
                    swatchColor: modelData
                    checked: Qt.colorEqual(backend.dynamicColor, modelData)
                    onClicked: backend.setDynamicColor(modelData)
                }
            }
            DynLabel { x: Theme.snap(548.8); y: Theme.snap(514.4); text: qsTr("Recent colors"); font.pixelSize: Theme.fontLabel }
            Repeater {
                model: 9
                NsColorSwatch {
                    required property int index
                    readonly property var c: backend.recentColors[index]
                    x: 548 + 24 * index; y: Theme.snap(545.6)
                    enabled: c !== undefined
                    swatchColor: c !== undefined ? c : Theme.textHover
                    checked: c !== undefined && Qt.colorEqual(backend.dynamicColor, c)
                    onClicked: backend.setDynamicColor(c)
                }
            }
            }
            NsButton {
                x: Theme.snap(834.4); y: Theme.snap(533.6)
                enabled: root.colorsActive          // Wave/Neon da kataklar bilan birga xira (19, 22)
                variant: "keyboardMoreColor"
                text: qsTr("More color...")
                onClicked: root.openMoreColor("dynamic", -1)
            }
        }
    }

    // More color oynasi: maqsad — "dynamic" yoki zona indeksi
    property string moreColorTarget: ""
    property int moreColorZone: -1
    function openMoreColor(target, zone) { moreColorTarget = target; moreColorZone = zone; zonePopupIndex = -1 }

    // Zona rang popup'i — tugmaning o'ng tomonida (+25, −60); toggle (§1.4)
    property int zonePopupIndex: -1
    function toggleZonePopup(i, button) {
        if (zonePopup.opened && zonePopup.zone === i) { zonePopup.close(); return }
        zonePopup.zone = i
        zonePopup.x = button.x + 25
        zonePopup.y = button.y - 60
        zonePopup.open()
    }
    ZoneColorPopup {
        id: zonePopup
        onMoreColorRequested: z => { close(); root.openMoreColor("zone", z) }
    }

    MoreColorDialog {
        id: moreColor
        onAccepted: c => {
            backend.addRecentColor(c)
            if (root.moreColorTarget === "dynamic") backend.setDynamicColor(c)
            else if (root.moreColorZone >= 0) backend.setZoneColor(root.moreColorZone, c)
        }
        onClosed: root.forceActiveFocus()
    }
    function openMoreColorDialog() {
        moreColor.open(moreColorTarget === "dynamic" ? backend.dynamicColor
                       : moreColorZone >= 0 ? backend.zoneColors[moreColorZone] : Theme.accentLight)
    }
    onMoreColorTargetChanged: if (moreColorTarget !== "") openMoreColorDialog()
    Connections {
        target: moreColor
        function onClosed() { root.moreColorTarget = "" }
    }
}
