// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// Monitoring grafigi tooltip'i — INTERFEYS §4.2, xaml CPU_dataPopup / GPU_DiscretedataPopup.
// Faqat ko'rinish: joylashuv, vertikal chiziq va ko'rinish sahifada. Interaktiv emas, animatsiya yo'q.
// Shakl xaml Path'idan: yuqori-chapda 12px tirqish uchi (0,0), pastki-o'ngda 12px qiyshiq burchak.
// Idle variantdagi DropShadowEffect (blur 8, depth 0.38) bajarilmagan — spetsifikatsiya "soya yo'q".
Item {
    id: root

    property bool idle: false
    property string time: ""
    property string temperature: ""
    property string load: ""
    property string message: "Discrete GPU is idle."

    implicitWidth: idle ? 168 : 84
    implicitHeight: 64

    readonly property real marginL: 10.05
    readonly property real marginR: 5.93
    readonly property real marginT: idle ? 8 : 11.07
    readonly property real marginB: 6.87

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x1: 0; y1: -0.0173 * root.height
                x2: 0; y2: 1.00221 * root.height
                GradientStop { position: 0; color: Theme.tooltipTop }
                GradientStop { position: 1; color: Theme.tooltipBottom }
            }
            // xaml Data (4,4 ofsetli) -> lokal koordinata
            startX: 12; startY: 4
            PathLine { x: root.width; y: 4 }
            PathLine { x: root.width; y: root.height - 12 }
            PathLine { x: root.width - 12; y: root.height }
            PathLine { x: 4; y: root.height }
            PathLine { x: 4; y: 12 }
            PathLine { x: 0; y: 0 }
            PathLine { x: 12; y: 4 }
        }
    }

    // Oddiy: 3 qator, markazda
    Column {
        visible: !root.idle
        x: Theme.snap(root.marginL)
        y: root.marginT + 0.4
        width: root.width - root.marginL - root.marginR
        spacing: 0.4

        Text {
            width: parent.width
            height: 15.33
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: root.time
            color: Theme.textTab
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
        }
        Text {
            width: parent.width
            height: 15.33
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: root.temperature
            color: Theme.accent
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
        }
        Text {
            width: parent.width
            height: 15.33
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: root.load
            color: Theme.load
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
        }
    }

    // Idle: vaqt + xabar
    Column {
        visible: root.idle
        x: Theme.snap(root.marginL)
        y: root.marginT
        width: root.width - root.marginL - root.marginR
        spacing: 0

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: root.time
            color: Theme.textTab
            font.family: Theme.fontFamily
            font.pointSize: Theme.fontGpuIdlePt
        }
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: root.message
            color: Theme.textWhite
            font.family: Theme.fontFamily
            font.pointSize: Theme.fontGpuIdlePt
        }
    }
}
