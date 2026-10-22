import QtQuick
import Quickshell.Widgets
import qs

StyledMouseArea {
    id: root

    property string icon
    property string iconSource
    property real implicitSize: 24
    property real iconSize: ShellSettings.tokens.iconSmall
    property color iconColor: ShellSettings.colors.active.windowText

    radius: height / 2
    implicitWidth: implicitSize
    implicitHeight: implicitSize

    StyledIcon {
        icon: root.icon
        color: root.iconColor
        implicitSize: root.iconSize
        visible: root.iconSource === ""
        anchors.centerIn: parent
    }

    IconImage {
        source: root.iconSource
        implicitSize: root.iconSize
        visible: root.iconSource !== ""
        anchors.centerIn: parent
    }
}
