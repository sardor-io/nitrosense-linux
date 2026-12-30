// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import ".."
import "../components"

// Fan Control paneli — INTERFEYS §3. Koordinatalar mutlaq (§1.1, 1320×760 oyna tizimi),
// shuning uchun panel Main ichida 0,0 dan butun oyna bo'ylab joylanadi. Ma'lumot faqat backend dan.
Item {
    id: root

    implicitWidth: Theme.windowWidth
    implicitHeight: Theme.windowHeight

    readonly property bool customMode: backend.fanMode === "custom"
    property alias coolBoostInfoOpen: coolBoostInfo.opened   // grab.py / test uchun

    // Matn: WPF TextBlock (x,y) — chiziq qutisining yuqori chap burchagi
    component Label: Text {
        color: Theme.textWhite
        font.family: Theme.fontFamily
    }

    Label {
        x: 122; y: 120
        text: qsTr("Fan Control")
        font.pixelSize: Theme.fontTitle
    }

    // --- §3.1 Rejim tugmalari ---------------------------------------------
    Repeater {
        model: ["auto", "max", "custom"]
        NsFanModeButton {
            required property string modelData
            required property int index
            x: 120
            y: Theme.snap(157.6 + 68 * index)
            mode: modelData
            checked: backend.fanMode === modelData
            onClicked: backend.setFanMode(modelData)
        }
    }
    Repeater {
        model: [218.6, 286.6]
        Rectangle {
            required property real modelData
            x: 120
            y: Theme.snap(modelData)
            width: 220
            height: 2
            color: Theme.fanModeSeparator
            opacity: Theme.fanModeSeparatorOpacity
        }
    }

    // --- §3.2 Ventilyatorlar ------------------------------------------------
    component Fan: Item {
        id: fan
        property int rpm: 0
        property string label: ""
        property bool labelOnLeft: true
        width: 200
        height: 200

        // Aylanish davri: RPM=0 da to'xtaydi, aks holda max(2, 11 − RPM/450) s (NOANIQLIK #1 qarori)
        readonly property real period: Math.max(2, 11 - rpm / 450)

        Image {
            id: blades
            anchors.fill: parent
            source: "../../assets/img_fan.png"
            smooth: true
            transformOrigin: Item.Center
        }
        // Har kadrda emas, 30 fps da: 144 Hz ekranda FrameAnimation butun oynani sekundiga 144 marta
        // qayta chizib, CPU ni ~30% yuklardi. Oyna yig'ilganda aylanish to'xtaydi.
        Timer {
            id: spin
            interval: 33
            repeat: true
            running: fan.rpm > 0 && !backend.frozen && fan.visible
                     && fan.Window.window !== null && fan.Window.window.visibility !== Window.Minimized
                     && fan.Window.window.visibility !== Window.Hidden
            property real last: 0
            onRunningChanged: last = Date.now()
            onTriggered: {
                const now = Date.now()
                blades.rotation = (blades.rotation + 360 * (now - last) / 1000 / fan.period) % 360
                last = now
            }
        }

        // RPM raqami (28 Bold) va "RPM" (12px) — fan markazi bo'ylab markazlangan
        Label {
            x: Theme.snap(67.2); y: Theme.snap(76.8)
            width: 64.8; height: 37.6
            horizontalAlignment: Text.AlignHCenter
            text: fan.rpm
            font.pixelSize: Theme.fontRpm
            font.bold: true
        }
        Label {
            x: Theme.snap(88); y: Theme.snap(120.8)
            width: 24.8; height: 16
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("RPM")
            color: Theme.textDark
            font.pixelSize: Theme.fontSmall
        }
    }

    Fan {
        x: 540; y: 140
        rpm: backend.cpuFanRpm
    }
    Fan {
        x: 756; y: 140
        rpm: backend.gpuFanRpm
    }
    Label {
        x: Theme.snap(498.4); y: Theme.snap(231.2)
        width: 33.6
        horizontalAlignment: Text.AlignRight
        text: qsTr("CPU")
        font.pixelSize: Theme.fontLabel
    }
    Label {
        x: 964; y: Theme.snap(231.2)
        text: qsTr("GPU")
        font.pixelSize: Theme.fontLabel
    }

    // --- §3.3 Custom: slayderlar va Auto tugmalari ---------------------------
    NsSpeedSlider {
        x: 372; y: Theme.snap(264.8)
        visible: root.customMode
        enabled: !backend.cpuFanAuto
        value: backend.cpuFanLevel
        onMoved: v => backend.setCpuFanLevel(v)
    }
    NsSpeedSlider {
        x: 964; y: Theme.snap(264.8)
        visible: root.customMode
        enabled: !backend.gpuFanAuto
        value: backend.gpuFanLevel
        onMoved: v => backend.setGpuFanLevel(v)
    }
    NsAutoButton {
        x: 452; y: Theme.snap(303.2)
        visible: root.customMode
        checked: backend.cpuFanAuto
        onToggled: on => backend.setCpuFanAuto(on)
    }
    NsAutoButton {
        x: 964; y: Theme.snap(303.2)
        visible: root.customMode
        checked: backend.gpuFanAuto
        onToggled: on => backend.setGpuFanAuto(on)
    }

    // --- §3.4 CoolBoost -------------------------------------------------------
    NsInfoButton {
        id: infoButton
        x: 1036; y: Theme.snap(127.2)
        onClicked: coolBoostInfo.toggle()
    }
    Label {
        x: Theme.snap(1056.8); y: 124
        text: qsTr("CoolBoost™")
        font.pixelSize: Theme.fontTitle
    }
    NsToggle {
        x: 1152; y: Theme.snap(124.8)
        enabled: backend.fanMode === "auto"     // "*This feature only supports Auto mode."
        checked: backend.coolBoost
        onToggled: on => backend.setCoolBoost(on)
    }

    NsPopup {
        id: coolBoostInfo
        x: Theme.snap(1006.4); y: 148
        width: 276; height: 100
        tailX: 38

        Text {
            x: Theme.snap(9.6); y: Theme.snap(7.2)
            width: 256
            wrapMode: Text.WordWrap
            text: qsTr("If CoolBoost™ is ON, it increases the maximum fan speed, enabling faster fan speeds during heavy use.")
            color: Theme.textPopup
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSmall
        }
        Text {
            x: Theme.snap(9.6); y: Theme.snap(64.8)
            width: 256
            text: qsTr("*This feature only supports Auto mode.")
            color: Theme.popupHint
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontHint
        }
    }
}
