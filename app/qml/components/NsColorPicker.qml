// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// §7.6 "More color" ichki rang tanlagichi: spektr + yorqinlik ustuni + namuna + R/G/B.
// Koordinatalar komponentning chap-yuqorisiga (= spektr chap-yuqorisi, dizayn 464.8;259.2) nisbatan.
// Model (16-skrinshotdan o'lchangan):
//   spektr(x,y)  = lerp(hue(x/240*360), #808080, y/220)      — chapda ham, o'ngda ham qizil
//   ustun(t)     = t<0.5 ? lerp(oq, spektr, 2t) : lerp(spektr, qora, 2t-1),  t = y/220
Item {
    id: root

    // Tashqaridan beriladi; foydalanuvchi o'zgartirgan rang `current` da, colorEdited bilan chiqadi.
    // (`color` ga ichkaridan yozilmaydi — tashqi binding buzilmasin.)
    property color color: Theme.accentLight
    readonly property color current: composeColor(hx, fy, tv)
    signal colorEdited(color c)

    implicitWidth: Theme.snap(395.2)
    implicitHeight: Theme.snap(220)

    // Ichki holat: hx, fy, tv — 0..1
    property real hx: 0
    property real fy: 0
    property real tv: 0.5

    readonly property real specW: 240
    readonly property real specH: 220

    function lerp(a, b, k) { return a + (b - a) * k }
    function baseColor(h, f) {
        const p = Qt.hsva(Math.min(h, 0.99999), 1, 1, 1)
        const g = 128 / 255
        return Qt.rgba(lerp(p.r, g, f), lerp(p.g, g, f), lerp(p.b, g, f), 1)
    }
    function composeColor(h, f, t) {
        const b = baseColor(h, f)
        if (t < 0.5) {
            const k = t * 2
            return Qt.rgba(lerp(1, b.r, k), lerp(1, b.g, k), lerp(1, b.b, k), 1)
        }
        const k = 2 - t * 2
        return Qt.rgba(b.r * k, b.g * k, b.b * k, 1)
    }
    // Teskari masala: rangga eng yaqin (hx, fy, tv) ni topadi
    function solve(c) {
        let h = c.hsvHue
        if (h < 0 || (Math.max(c.r, c.g, c.b) - Math.min(c.r, c.g, c.b)) < 1 / 255) h = root.hx
        let best = 1e9, bf = 0, bt = 0.5
        const N = 220
        for (let i = 0; i <= N; i++) {
            const f = i / N
            const b = baseColor(h, f)
            // qorayish tarmog'i: c = k*b
            let bb = b.r * b.r + b.g * b.g + b.b * b.b
            let k = bb > 0 ? Math.max(0, Math.min(1, (c.r * b.r + c.g * b.g + c.b * b.b) / bb)) : 0
            let e = Math.pow(c.r - k * b.r, 2) + Math.pow(c.g - k * b.g, 2) + Math.pow(c.b - k * b.b, 2)
            if (e < best - 1e-9) { best = e; bf = f; bt = 1 - k / 2 }
            // oqartirish tarmog'i: c = w + u*(b-w)
            const dr = b.r - 1, dg = b.g - 1, db = b.b - 1
            const dd = dr * dr + dg * dg + db * db
            const u = dd > 0 ? Math.max(0, Math.min(1, ((c.r - 1) * dr + (c.g - 1) * dg + (c.b - 1) * db) / dd)) : 0
            e = Math.pow(c.r - (1 + u * dr), 2) + Math.pow(c.g - (1 + u * dg), 2) + Math.pow(c.b - (1 + u * db), 2)
            if (e < best - 1e-9) { best = e; bf = f; bt = u / 2 }
        }
        root.hx = Math.min(h, 0.99999)
        root.fy = bf
        root.tv = bt
    }
    function sameRgb(a, b) {
        return Math.round(a.r * 255) === Math.round(b.r * 255)
            && Math.round(a.g * 255) === Math.round(b.g * 255)
            && Math.round(a.b * 255) === Math.round(b.b * 255)
    }
    function applyExternal(c) {
        if (!sameRgb(c, root.current)) solve(c)
    }
    function userSetRgb(r, g, b) {
        solve(Qt.rgba(r / 255, g / 255, b / 255, 1))
        root.colorEdited(root.current)
    }
    function pickSpectrum(x, y) {
        root.hx = Math.max(0, Math.min(x / specW, 0.99999))
        root.fy = Math.max(0, Math.min(y / specH, 1))
        root.colorEdited(root.current)
    }
    function pickBar(y) {
        root.tv = Math.max(0, Math.min(y / specH, 1))
        root.colorEdited(root.current)
    }

    onColorChanged: applyExternal(color)
    Component.onCompleted: applyExternal(color)

    // --- Spektr 240x220 ---
    Item {
        id: spectrum
        width: root.specW
        height: root.specH
        clip: true

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0 / 6; color: Qt.hsva(0 / 6, 1, 1, 1) }
                GradientStop { position: 1 / 6; color: Qt.hsva(1 / 6, 1, 1, 1) }
                GradientStop { position: 2 / 6; color: Qt.hsva(2 / 6, 1, 1, 1) }
                GradientStop { position: 3 / 6; color: Qt.hsva(3 / 6, 1, 1, 1) }
                GradientStop { position: 4 / 6; color: Qt.hsva(4 / 6, 1, 1, 1) }
                GradientStop { position: 5 / 6; color: Qt.hsva(5 / 6, 1, 1, 1) }
                GradientStop { position: 6 / 6; color: Qt.hsva(0, 1, 1, 1) }
            }
        }
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.rgba(128 / 255, 128 / 255, 128 / 255, 0) }
                GradientStop { position: 1; color: Qt.rgba(128 / 255, 128 / 255, 128 / 255, 1) }
            }
        }

        // Nishon 19x19: to'rtta qora to'rtburchak (3 px qalinlik, 5 px uzunlik), markazi — tanlangan nuqta
        Item {
            id: marker
            width: 19; height: 19
            x: root.hx * root.specW - 9.5
            y: root.fy * root.specH - 9.5
            Rectangle { x: 8; y: 0;  width: 3; height: 5; color: Theme.textPopupBlack }
            Rectangle { x: 8; y: 14; width: 3; height: 5; color: Theme.textPopupBlack }
            Rectangle { x: 0; y: 8;  width: 5; height: 3; color: Theme.textPopupBlack }
            Rectangle { x: 14; y: 8; width: 5; height: 3; color: Theme.textPopupBlack }
        }

        MouseArea {
            anchors.fill: parent
            onPressed: (m) => root.pickSpectrum(m.x, m.y)
            onPositionChanged: (m) => { if (pressed) root.pickSpectrum(m.x, m.y) }
        }
    }

    // --- Yorqinlik ustuni 12x220 @ x=258.4 ---
    Rectangle {
        id: bar
        x: Theme.snap(258.4)
        width: 12
        height: root.specH
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.textWhite }
            GradientStop { position: 0.5; color: root.baseColor(root.hx, root.fy) }
            GradientStop { position: 1; color: Theme.textPopupBlack }
        }
        MouseArea {
            x: -4; width: parent.width + 16; height: parent.height
            onPressed: (m) => root.pickBar(m.y)
            onPositionChanged: (m) => { if (pressed) root.pickBar(m.y) }
        }
    }
    // Ko'rsatkich: 7.2x12 oq uchburchak (chapga qaragan), x=269.6 (dizayn 734.4)
    Shape {
        x: Theme.snap(269.6)
        y: root.tv * root.specH - 6
        width: 7.2; height: 12
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: Theme.textWhite
            strokeColor: "transparent"
            startX: 0; startY: 6
            PathLine { x: 7.2; y: 0 }
            PathLine { x: 7.2; y: 12 }
            PathLine { x: 0; y: 6 }
        }
    }

    // --- Namuna 77.6x50.4 @ x=317.6 ---
    Rectangle {
        x: Theme.snap(317.6)
        width: 77.6; height: 50.4
        color: root.current
    }

    // --- R/G/B ---
    Repeater {
        model: [
            { label: "Red : ",   y: 139.2, ch: 0 },
            { label: "Green : ", y: 166.4, ch: 1 },
            { label: "Blue : ",  y: 194.4, ch: 2 }
        ]
        delegate: Item {
            id: row
            required property var modelData
            readonly property int ch: modelData.ch
            function value() {
                const c = root.current
                return Math.round((ch === 0 ? c.r : ch === 1 ? c.g : c.b) * 255)
            }
            function sync() { input.text = String(value()) }
            function commit() {
                const v = input.text === "" ? 0 : Math.min(255, parseInt(input.text))
                const c = root.current
                const r = [Math.round(c.r * 255), Math.round(c.g * 255), Math.round(c.b * 255)]
                if (r[ch] !== v) {
                    r[ch] = v
                    root.userSetRgb(r[0], r[1], r[2])
                }
                sync()
            }
            Connections { target: root; function onCurrentChanged() { if (!input.activeFocus) row.sync() } }
            Component.onCompleted: sync()

            Text {
                x: Theme.snap(355.2) - 4.8 - width
                y: Theme.snap(row.modelData.y) + 12 - height / 2
                text: row.modelData.label
                color: Theme.textWhite
                font.family: Theme.fontFamily
                font.pointSize: Theme.fontRgbPt
            }
            Rectangle {
                x: Theme.snap(355.2)
                y: Theme.snap(row.modelData.y)
                width: 40; height: 24
                color: Theme.sliderTrackDisabled
                border.width: 1
                border.color: Theme.textModeOff
                TextInput {
                    id: input
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 3
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.textWhite
                    selectionColor: Theme.textMid
                    font.family: Theme.fontFamily
                    font.pointSize: Theme.fontRgbPt
                    maximumLength: 3
                    clip: true
                    selectByMouse: true
                    inputMethodHints: Qt.ImhDigitsOnly
                    validator: IntValidator { bottom: 0; top: 255 }
                    onEditingFinished: row.commit()
                }
            }
        }
    }
}
