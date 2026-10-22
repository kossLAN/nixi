import QtQuick

import qs
import qs.widgets

StyledMouseArea {
    id: root

    property string icon
    property bool danger: false

    implicitWidth: 28
    implicitHeight: 28

    StyledIcon {
        icon: root.icon
        color: root.danger ? ShellSettings.colors.extra.close : ShellSettings.colors.active.windowText
        implicitSize: 18
        anchors.centerIn: parent
    }
}
