import QtQuick
import qs

MouseArea {
    id: root
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    property real radius: ShellSettings.tokens.radiusControl
    property bool checked: false
    property var hoverColor: ShellSettings.tokens.hover
    property var color: "transparent"

    Rectangle {
        color: root.containsMouse || root.checked ? root.hoverColor : root.color
        radius: root.radius
        anchors.fill: parent
    }
}
