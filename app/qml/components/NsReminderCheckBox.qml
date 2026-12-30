// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// Eslatma katakchasi ("Don't remind me again") — INTERFEYS §10, xaml ReminderCheckBoxStyle.
// Holatlar (xaml trigger'lari):
//   normal         : kontur #808080, ✓ #DADADA
//   hover          : kontur #E60000, ✓ #DADADA
//   checked        : kontur #808080, ✓ #E60000
//   checked+hover  : kontur #E60000, ✓ #E60000
// Box foni doim #E6E6E6. Animatsiya yo'q.
Item {
    id: root

    implicitWidth: 32
    implicitHeight: 24

    property bool checked: false
    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed

    signal clicked()
    signal toggled(bool checked)

    activeFocusOnTab: true

    function activate() {
        const want = !root.checked
        root.clicked()
        root.toggled(want)
        if (root.checked !== want)     // backend bog'lanishini uzmaslik uchun
            root.checked = want
    }

    Keys.onSpacePressed: if (enabled) activate()
    Keys.onReturnPressed: if (enabled) activate()
    Keys.onEnterPressed: if (enabled) activate()

    Shape {
        width: 32
        height: 24
        preferredRendererType: Shape.CurveRenderer

        // Box: yo'l kontur o'qi (1.5..30.5), kontur shakldan ichkarida/tashqarida 0.5 dan
        ShapePath {
            fillColor: Theme.reminderBoxFill
            strokeColor: root.hovered ? Theme.accent : Theme.textMid
            strokeWidth: 1
            joinStyle: ShapePath.MiterJoin
            miterLimit: 3
            PathSvg { path: "M9.786,1.5 L22.214,1.5 L30.5,12 L22.214,22.5 L9.786,22.5 L1.5,12 Z" }
        }

        // ✓
        ShapePath {
            fillColor: root.checked ? Theme.accent : Theme.popupBg
            strokeColor: "transparent"
            strokeWidth: 0
            PathSvg { path: "M21.8788,6.6861 L24,8.8074 L15.9292,16.8785 L13.8079,18.9998 L11.6864,16.8785 L7.4439,12.636 L9.5649,10.5145 L13.8079,14.7571 Z" }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        onClicked: root.activate()
    }
}
