// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."
import "../components"

// Monitoring paneli — INTERFEYS §4.2. Koordinatalar mutlaq (§1.1). Ma'lumot faqat backend dan.
Item {
    id: root

    implicitWidth: Theme.windowWidth
    implicitHeight: Theme.windowHeight

    // grab.py / test uchun majburiy hover nuqtasi (grafik ichidagi koordinata; x<0 — yo'q)
    property real cpuHoverX: -1
    property real cpuHoverY: 0
    property real gpuHoverX: -1
    property real gpuHoverY: 0

    readonly property bool fahrenheit: backend.temperatureUnit === "F"
    function temp(c) {
        if (c === null || c === undefined)
            return "--"
        // 12-skrinshot: °F kasr qismi tashlanadi (41°C → 105°F, 57°C → 134°F)
        return fahrenheit ? Math.floor(c * 9 / 5 + 32) : Math.round(c)
    }

    component Label: Text {
        color: Theme.textWhite
        font.family: Theme.fontFamily
    }

    Label {
        x: Theme.snap(393.6); y: 388
        text: qsTr("Monitoring")
        font.pixelSize: Theme.fontTitle
    }
    Label {
        x: 396; y: Theme.snap(420.8)
        text: qsTr("Temperature (˚%1) / Loading (%)").arg(root.fahrenheit ? "F" : "C")
        color: Theme.textMid
        font.pixelSize: Theme.fontBody
    }

    // --- Grafik: 720×100, 1 nuqta = 1 px, yangisi o'ng chetda; Y = 101 − qiymat (01-skrinshotda tasdiqlangan)
    component Chart: Item {
        id: chart
        property var temps: []
        property var loads: []
        property bool idle: false
        property point forceHover: Qt.point(-1, -1)
        width: 720
        height: 100
        clip: true

        readonly property int count: temps.length
        readonly property int firstX: width - count

        function points(values) {
            const pts = []
            for (let i = 0; i < values.length; ++i)
                if (values[i] !== null && values[i] !== undefined)
                    pts.push(Qt.point(firstX + i, 101 - values[i]))
            return pts
        }
        function area(pts) {
            if (pts.length === 0)
                return []
            return pts.concat([Qt.point(pts[pts.length - 1].x, height + 1), Qt.point(pts[0].x, height + 1)])
        }
        readonly property var tempPts: points(temps)
        readonly property var loadPts: points(loads)

        Image { anchors.fill: parent; source: "../../assets/img_monitor_chartshadow.png"; smooth: false }
        Image { anchors.fill: parent; source: "../../assets/img_monitor_chart.png"; smooth: false }

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            // Maydon to'ldirish — chiziq rangida, 15% (§4.2)
            ShapePath {
                strokeWidth: -1
                fillColor: Qt.alpha(Theme.accent, 0.15)
                PathPolyline { path: chart.area(chart.tempPts) }
            }
            ShapePath {
                strokeWidth: -1
                fillColor: Qt.alpha(Theme.load, 0.15)
                PathPolyline { path: chart.area(chart.loadPts) }
            }
            ShapePath {
                strokeWidth: 1
                strokeColor: Theme.accent
                fillColor: "transparent"
                PathPolyline { path: chart.tempPts }
            }
            ShapePath {
                strokeWidth: 1
                strokeColor: Theme.load
                fillColor: "transparent"
                PathPolyline { path: chart.loadPts }
            }
        }

        // Hover: vertikal chiziq + tooltip (faqat ma'lumot bor nuqtada)
        MouseArea {
            id: hoverArea
            anchors.fill: parent
            hoverEnabled: true
        }
        readonly property point hoverPos: hoverArea.containsMouse ? Qt.point(hoverArea.mouseX, hoverArea.mouseY) : forceHover
        readonly property int hoverIndex: {
            const i = Math.floor(hoverPos.x) - firstX
            return hoverPos.x >= 0 && i >= 0 && i < count ? i : -1
        }
        Rectangle {
            visible: chart.hoverIndex >= 0
            x: Math.floor(chart.hoverPos.x)
            width: 1
            height: chart.height
            color: Theme.textTab
        }
    }

    // Tooltip grafik ichida kesilmasligi uchun panel darajasida
    component HoverTip: NsChartTooltip {
        property Item chart
        readonly property int index: chart.hoverIndex
        visible: index >= 0
        x: chart.x + chart.hoverPos.x + 10
        y: chart.y + chart.hoverPos.y + 15
        z: 10
        idle: chart.idle
        time: index < 0 ? "" : Qt.formatTime(new Date(backend.lastSampleTime - (chart.count - 1 - index) * 4000), "hh:mm:ss")
        temperature: index < 0 || chart.idle ? "" : root.temp(chart.temps[index]) + "°"
        load: index < 0 || chart.idle ? "" : chart.loads[index] + "%"
    }

    // --- Blok: yorliq, Min/Max, grafik, joriy qiymatlar
    component Block: Item {
        id: block
        property string label
        property real chartTop       // grafik y (444 / 576)
        property real minMaxY        // 423.2 / 555.2
        property real labelY         // 453.6 / 586.4 (json)
        property var current: null
        property var load: null
        property var minValue: null
        property var maxValue: null
        property var temps: []
        property var loads: []
        property bool idle: false
        property point forceHover: Qt.point(-1, -1)
        readonly property Item chart: chart
        anchors.fill: parent

        Label {
            x: Theme.snap(973.6); y: Theme.snap(block.minMaxY)
            text: qsTr("Min") + " :"
            color: Theme.textMid
            font.pixelSize: Theme.fontSmall
        }
        Label {
            x: Theme.snap(1008.8); y: Theme.snap(block.minMaxY)
            text: root.temp(block.minValue) + "°"
            color: Theme.textMid
            font.pixelSize: Theme.fontSmall
        }
        Label {
            x: Theme.snap(1044.8); y: Theme.snap(block.minMaxY)
            text: qsTr("Max") + " :"
            color: Theme.textMid
            font.pixelSize: Theme.fontSmall
        }
        Label {
            x: 1080; y: Theme.snap(block.minMaxY)
            text: root.temp(block.maxValue) + "°"
            color: Theme.textMid
            font.pixelSize: Theme.fontSmall
        }

        Chart {
            id: chart
            x: 396; y: block.chartTop
            temps: block.temps
            loads: block.loads
            idle: block.idle
            forceHover: block.forceHover
        }
        Label {
            x: Theme.snap(405.6); y: Theme.snap(block.labelY)
            text: block.label
            font.pixelSize: Theme.fontTitle
        }

        // Joriy qiymatlar: harorat 28px qizil, yuklanish 28px to'q sariq + "%" 18px (pastki chiziq bo'yicha)
        Label {
            x: Theme.snap(1131.2); y: Theme.snap(block.chartTop + 23.2)
            text: root.temp(block.current) + "°"
            color: Theme.accent
            font.pixelSize: Theme.fontValue
        }
        Label {
            id: loadText
            x: Theme.snap(1131.2); y: Theme.snap(block.chartTop + 62.4)
            text: (block.load === null || block.load === undefined ? "--" : block.load) + " "   // WPF: raqamdan keyin probel
            color: Theme.load
            font.pixelSize: Theme.fontValue
        }
        Label {
            x: loadText.x + loadText.implicitWidth
            y: Theme.snap(block.chartTop + 76)
            text: "%"
            color: Theme.load
            font.pixelSize: Theme.fontLabel
        }
    }

    Block {
        id: cpu
        label: qsTr("CPU")
        chartTop: 444
        minMaxY: 423.2
        labelY: 453.6
        current: backend.cpuTemp
        load: backend.cpuLoad
        minValue: backend.cpuTempMin
        maxValue: backend.cpuTempMax
        temps: backend.cpuTempHistory
        loads: backend.cpuLoadHistory
        forceHover: Qt.point(root.cpuHoverX, root.cpuHoverY)
    }
    Block {
        id: gpu
        label: qsTr("GPU")
        chartTop: 576
        minMaxY: 555.2
        labelY: 586.4
        current: backend.gpuIdle ? null : backend.gpuTemp
        load: backend.gpuIdle ? null : backend.gpuLoad
        minValue: backend.gpuTempMin
        maxValue: backend.gpuTempMax
        temps: backend.gpuTempHistory
        loads: backend.gpuLoadHistory
        idle: backend.gpuIdle
        forceHover: Qt.point(root.gpuHoverX, root.gpuHoverY)
    }

    HoverTip { chart: cpu.chart }
    HoverTip { chart: gpu.chart; message: qsTr("Discrete GPU is idle.") }
}
