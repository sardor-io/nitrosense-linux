// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import ".."

// Yorug' popup ramkasi — INTERFEYS §9.1. Tepada dum, pastida gövda (radius 0), bitta path.
// Animatsiya yo'q (§1.4): birdan ochiladi/yopiladi.
//
// Tashqariga bosish (WPF StaysOpen=False): ochiq bo'lganda butun oynani qoplovchi ko'rinmas
// MouseArea (popup ostida z -1, geometriyasi Window.window.contentItem ga moslanadi) bosishni yutadi va faqat close() qiladi.
// Opener tugmasi ham overlay ostida qoladi: ochiq holatda unga bosish ham faqat yopadi,
// opener.toggle ikkinchi marta chaqirilmaydi. (`opener` xossasi shuning uchun kerak emas.)
// root.z = 9999: popup o'z aka-ukalari (opener, boshqa kontrollar) ustida turadi, overlay ham shu
// stacking kontekstda. Popup'ni ajdodlari orasida yuqori z li qatlam ichiga qo'yish tavsiya etiladi.
Item {
    id: root

    implicitWidth: 276
    implicitHeight: 100

    property real tailX: 38          // dum uchining x (gövda chap chetidan)
    property real tailWidth: 12
    property real tailHeight: 14
    property real tailY: 70          // faqat "left": dum uchining y (xaml: bbox ofsetlari hisobga olingan, 70)
    property string tailSide: "top"  // "top" yoki "left"
    property bool opened: false

    default property alias content: body.data
    readonly property alias body: body

    signal closed()

    visible: opened
    z: 9999
    focus: opened

    function open() { opened = true }
    function close() { opened = false }
    function toggle() { opened = !opened }

    onOpenedChanged: {
        if (opened)
            forceActiveFocus()
        else
            closed()
    }

    Keys.onEscapePressed: root.close()

    // Tashqariga bosish qatlami: popup ostida (z -1), geometriyasi butun oynani qoplaydi
    Item {
        id: overlay
        z: -1
        visible: root.opened
        readonly property Item win: root.Window.window ? root.Window.window.contentItem : null
        function fit() {
            if (!win) return
            var p = root.mapFromItem(win, 0, 0)
            x = p.x; y = p.y; width = win.width; height = win.height
        }
        onWinChanged: fit()
        Connections { target: overlay.win; function onWidthChanged() { overlay.fit() } function onHeightChanged() { overlay.fit() } }
        Connections { target: root; function onOpenedChanged() { if (root.opened) overlay.fit() } }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: (mouse) => { mouse.accepted = true; root.close() }
            onWheel: (wheel) => { wheel.accepted = true }
        }
    }

    // Popup ichidagi bo'sh joyga bosish yopmasin (bosishni yutadi)
    MouseArea { anchors.fill: parent; z: -0.5; acceptedButtons: Qt.AllButtons }

    // Ramka (dum + gövda — bitta path)
    Shape {
        id: frame
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        visible: false
        layer.enabled: true

        ShapePath {
            fillColor: Theme.popupBg
            strokeColor: "transparent"
            strokeWidth: 0
            PathSvg {
                path: {
                    var w = root.width, h = root.height, th = root.tailHeight
                    if (root.tailSide === "left") {
                        var ty = root.tailY, hh = root.tailWidth / 2
                        return "M" + th + ",0 L" + w + ",0 L" + w + "," + h + " L" + th + "," + h
                            + " L" + th + "," + (ty + hh) + " L0," + ty + " L" + th + "," + (ty - hh) + " Z"
                    }
                    var x = root.tailX, hw = root.tailWidth / 2
                    return "M0," + th + " L" + (x - hw) + "," + th + " L" + x + ",0 L" + (x + hw) + "," + th
                        + " L" + w + "," + th + " L" + w + "," + h + " L0," + h + " Z"
                }
            }
        }
    }

    // Soya: xaml BlurRadius 6, ShadowDepth 0, Opacity 0.6 → shadowBlur 6/32 (blurMax 32)
    MultiEffect {
        anchors.fill: frame
        source: frame
        autoPaddingEnabled: true
        shadowEnabled: true
        shadowColor: Theme.popupShadow
        shadowOpacity: 0.6
        shadowBlur: 6 / 32
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 0
    }

    // Gövda maydoni (padding yo'q)
    Item {
        id: body
        readonly property bool onLeft: root.tailSide === "left"
        x: onLeft ? root.tailHeight : 0
        y: onLeft ? 0 : root.tailHeight
        width: onLeft ? root.width - root.tailHeight : root.width
        height: onLeft ? root.height : root.height - root.tailHeight
    }
}
