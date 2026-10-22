import QtQuick
import Quickshell
import NixiUtils
import qs

SchemeIcon {
    id: root

    property string icon
    property real implicitSize: ShellSettings.tokens.iconRow

    implicitWidth: root.implicitSize
    implicitHeight: root.implicitSize

    source: root.icon !== "" ? Quickshell.shellPath(`resources/icons/papirus/${root.icon}.svg`) : ""
    color: ShellSettings.colors.active.windowText
    highlightColor: ShellSettings.colors.active.highlight
}
