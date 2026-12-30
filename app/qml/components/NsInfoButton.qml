// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 sardor-io
import QtQuick
import QtQuick.Shapes
import ".."

// ⓘ ma'lumot tugmasi (CoolBoost yonida) — INTERFEYS §3.4, xaml ShowCoolBoosterInformationiconStyle.
// Holatlar: normal, hover (doira qizil). Pressed/disabled xaml da yo'q — o'zgarmaydi.
// Toggle mantiqi tashqarida; komponent faqat clicked() beradi. Animatsiya yo'q.
Item {
    id: root

    implicitWidth: 16
    implicitHeight: 16

    property bool forceHover: false
    property bool forcePressed: false
    readonly property bool hovered: mouse.containsMouse || forceHover
    readonly property bool pressed: mouse.pressed || forcePressed

    signal clicked()

    activeFocusOnTab: true
    Keys.onSpacePressed: if (enabled) root.clicked()
    Keys.onReturnPressed: if (enabled) root.clicked()
    Keys.onEnterPressed: if (enabled) root.clicked()

    // Berilgan qirralar snap qilinadi; nuqta pastki va tana yuqori cheti originalda snapsiz (qisman qoplangan qator)
    function rectPath(x0, y0, x1, y1, rawY0, rawY1) {
        const a = Theme.snap(x0), c = Theme.snap(x1)
        const b = rawY0 ? y0 : Theme.snap(y0), d = rawY1 ? y1 : Theme.snap(y1)
        return "M" + a + "," + b + " L" + c + "," + b + " L" + c + "," + d + " L" + a + "," + d + " Z "
    }

    Shape {
        width: 16
        height: 16
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.hovered ? Theme.infoCircleHover : Theme.infoCircle
            strokeColor: "transparent"
            strokeWidth: 0
            PathSvg { path: "M8,0C9.10452461242676,0 10.1567878723145,0.223862007260323 11.1138858795166,0.628689765930176 12.0709848403931,1.03351724147797 12.932918548584,1.6193106174469 13.6567878723145,2.34317302703857 14.3806562423706,3.06703567504883 14.966459274292,3.92896747589111 15.3712959289551,4.88607215881348 15.7761316299438,5.84317684173584 16,6.89545440673828 16,8.00000858306885 16,9.10457992553711 15.7761316299438,10.1568651199341 15.3712959289551,11.1139717102051 14.966459274292,12.0710783004761 14.3806562423706,12.9330053329468 13.6567878723145,13.6568622589111 12.932918548584,14.3807172775269 12.0709848403931,14.9665021896362 11.1138858795166,15.3713226318359 10.1567878723145,15.7761430740356 9.10452461242676,16 8,16 6.89538478851318,16 5.84307765960693,15.7761430740356 4.88596248626709,15.3713226318359 3.92884683609009,14.9665021896362 3.06692385673523,14.3807172775269 2.34307765960693,13.6568622589111 1.61923122406006,12.9330053329468 1.03346192836761,12.0710783004761 0.628654003143311,11.1139717102051 0.223846256732941,10.1568651199341 0,9.10457992553711 0,8.00000858306885 0,6.89545440673828 0.223846256732941,5.84317684173584 0.628654003143311,4.88607215881348 1.03346192836761,3.92896747589111 1.61923122406006,3.06703567504883 2.34307765960693,2.34317302703857 3.06692385673523,1.6193106174469 3.92884683609009,1.03351724147797 4.88596248626709,0.628689765930176 5.84307765960693,0.223862007260323 6.89538478851318,0 8,0z" }
        }

        ShapePath {
            fillColor: Theme.infoGlyph
            strokeColor: "transparent"
            strokeWidth: 0
            // "i": xaml dagi ikki to'rtburchak (x 7..9, y 3..5 va 7..13); WPF layout rounding kabi qirralari snap
            PathSvg { path: root.rectPath(7, 3, 9, 5.1, false, true) + root.rectPath(7, 7.1, 9, 13, true, false) }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        onClicked: root.clicked()
    }
}
