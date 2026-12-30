// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import ".."

// Fan tezlik slayderi — INTERFEYS §3.3 (SpeedSliderStyle).
// Trek 160x8 (y=8), tugmacha 26x16. Thumb boshqaruvi 16 px => harakat oralig'i 160-16=144 (14.4 px/qadam).
// Tugmacha chap x = 14.4*v (olchamlar/06_fan_custom.json bilan o'lchangan).
// Hover/pressed/focus vizuali yo'q; animatsiya yo'q.
Item {
    id: root

    property int from: 0
    property int to: 10
    property int value: 5
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed
    // Sudralayotgandagi ko'rinadigan qiymat (qo'yib yuborilguncha value o'zgarmaydi)
    readonly property int visualValue: mouse.drag ? mouse.dragValue : value

    signal moved(int value)

    implicitWidth: 160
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
        width: 160; height: 8
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"; strokeWidth: 0
            fillColor: root.enabled ? Theme.sliderTrack : Theme.sliderTrackDisabled
            PathSvg { path: "M4,0 L156,0 160,4 156,8 4,8 0,4 Z" }
        }
    }

    // To'ldirilgan qism (from -> tugmacha)
    Item {
        x: Theme.snap(0); y: Theme.snap(8)
        width: Math.max(0, Math.min(160, thumb.x + 13)); height: 8   // tugmacha markazigacha
        clip: true
        Shape {
            width: 160; height: 8
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "transparent"; strokeWidth: 0
                fillColor: root.enabled ? Theme.sliderFill : Theme.sliderTrackDisabled
                PathSvg { path: "M4,0 L156,0 160,4 156,8 4,8 0,4 Z" }
            }
        }
    }

    // Tugmacha 26x16 (shakl x = 14.4*v - 5)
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
        // Soya: DropShadowEffect BlurRadius 8, Opacity 0.6, depth 0
        MultiEffect {
            id: shadow
            anchors.fill: parent
            source: knob
            visible: root.enabled
            shadowEnabled: true
            shadowColor: Theme.sliderKnobShadow
            shadowOpacity: 0.6
            shadowBlur: 0.5
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 0
            autoPaddingEnabled: true
        }
    }

    // "-" belgisi (matn 20px, box (-2.4,16) 8x26.4)
    Text {
        x: -2.4; y: Theme.snap(13.6); width: 8; height: 26.4
        text: "-"   // ASCII defis — originaldagi qisqa chiziq (Unicode minus 2× uzun chiqadi)
        color: Theme.sliderSign
        font.family: Theme.fontFamily
        font.pixelSize: 20
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // "+" belgisi 8x8 path, (152,24)
    Shape {
        x: 152; y: Theme.snap(22.4); width: 8; height: 8
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"; strokeWidth: 0
            fillColor: Theme.sliderSign
            PathSvg { path: "M0,3 L3,3 3,0 5,0 5,3 8,3 8,5 5,5 5,8 3,8 3,5 0,5 Z" }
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
