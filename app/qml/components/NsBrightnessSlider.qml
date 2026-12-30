// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import ".."

// Yorqinlik slayderi — INTERFEYS §9.7 (BrightSliderStyle).
// Trek 115x8 (y=8), tugmacha 26x16 (y=4). Thumb boshqaruvi 16 px keng (olchamlar/08_rang_popup.json),
// shakl uning markaziga qo'yilgan (Canvas.Left=-5) => harakat oralig'i 121-16=105 px.
// Hover/pressed/focus vizuali yo'q; animatsiya yo'q.
Item {
    id: root

    property int from: 1
    property int to: 5
    property int value: 3
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed
    // Sudralayotgandagi ko'rinadigan qiymat (qo'yib yuborilguncha value o'zgarmaydi)
    readonly property int visualValue: mouse.drag ? mouse.dragValue : value

    signal moved(int value)

    implicitWidth: 121
    implicitHeight: 28
    activeFocusOnTab: true

    readonly property real thumbBox: 16
    readonly property real travel: width - thumbBox
    readonly property real span: Math.max(1, to - from)

    function clampv(v) { return Math.max(from, Math.min(to, v)) }
    function commit(v) {
        v = clampv(v)
        if (v !== value) {
            value = v
            moved(v)
        }
    }
    function valueAt(mx) {
        return clampv(from + Math.round((mx - thumbBox / 2) / travel * span))
    }

    // Trek (fon)
    Shape {
        x: Theme.snap(0); y: Theme.snap(8)
        width: 115; height: 8
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"; strokeWidth: 0
            fillColor: root.enabled ? Theme.sliderTrack : Theme.sliderTrackDisabled
            PathSvg { path: "M2.875,0 L112.125,0 115,4 112.125,8 2.875,8 0,4 Z" }
        }
    }

    // To'ldirilgan qism (from -> tugmacha)
    Item {
        x: Theme.snap(0); y: Theme.snap(8)
        width: Math.max(0, Math.min(115, thumb.x + 13)); height: 8   // tugmacha markazigacha
        clip: true
        Shape {
            width: 115; height: 8
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "transparent"; strokeWidth: 0
                fillColor: root.enabled ? Theme.sliderFill : Theme.sliderTrackDisabled
                PathSvg { path: "M2.875,0 L112.125,0 115,4 112.125,8 2.875,8 0,4 Z" }
            }
        }
    }

    // Tugmacha 26x16 (x = boshqaruv x - 5)
    Item {
        id: thumb
        x: Theme.snap((root.visualValue - root.from) / root.span * root.travel - 5)
        y: Theme.snap(3.2)
        width: 26; height: 16

        Shape {
            id: knob
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "transparent"; strokeWidth: 0
                fillColor: root.enabled ? Theme.sliderKnob : Theme.sliderKnobDisabled
                PathSvg { path: "M8,0 L18,0 26,8 18,16 8,16 0,8 Z" }
            }
        }
        // Soya (xamlda: DropShadowEffect Opacity 0.6, qora; blur/offset ko'rsatilmagan)
        MultiEffect {
            id: shadow
            anchors.fill: parent
            source: knob
            visible: root.enabled
            shadowEnabled: true
            shadowColor: Theme.sliderKnobShadow
            shadowOpacity: 0.6
            shadowBlur: 6 / 16
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 0
            autoPaddingEnabled: true
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        property bool drag: false
        property int dragValue: root.value

        onPressed: (e) => {
            const v = root.valueAt(e.x)
            const th = thumb.x + 5   // boshqaruv chap chegarasi
            if (e.x >= th && e.x <= th + root.thumbBox) {
                drag = true
                dragValue = root.value
            } else {
                root.commit(v)      // trekka bosish: darhol
            }
        }
        onPositionChanged: (e) => { if (drag) dragValue = root.valueAt(e.x) }
        onReleased: {
            if (drag) {
                drag = false
                root.commit(dragValue)
            }
        }
        onCanceled: drag = false
    }

    Keys.onLeftPressed: if (enabled) commit(value - 1)
    Keys.onDownPressed: if (enabled) commit(value - 1)
    Keys.onRightPressed: if (enabled) commit(value + 1)
    Keys.onUpPressed: if (enabled) commit(value + 1)
}
