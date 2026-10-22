import QtQuick
import Quickshell

import qs.widgets

Item {
    property bool expanded: false

    readonly property bool open: progress != 0
    readonly property bool animating: internalProgress != (expanded ? 101 : -1)

    implicitHeight: 24
    implicitWidth: 24
    property var xStart: Math.round(width * 0.3)
    property var yStart: Math.round(height * 0.1)
    property var xEnd: Math.round(width * 0.7)
    property var yEnd: Math.round(height * 0.9)

    property real internalProgress: expanded ? 101 : -1

    Behavior on internalProgress {
        // Duration-based so the submenu expansion matches the shell-wide 200ms
        // timing; the easing shape comes from the EasingCurve mapping below.
        NumberAnimation {
            duration: 200
        }
    }

    EasingCurve {
        id: curve
        curve.type: Easing.OutCubic
    }

    readonly property real progress: curve.valueAt(Math.min(100, Math.max(internalProgress, 0)) * 0.01)

    rotation: progress * 90

    StyledIcon {
        icon: "pan-end"
        implicitSize: Math.round(Math.min(parent.width, parent.height) * 0.7)
        anchors.centerIn: parent
    }
}
