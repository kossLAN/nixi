pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.widgets
import qs.bar
import qs.notifications

StyledMouseArea {
    id: root
    radius: height / 2
    onClicked: Notifications.toggleCenter(screenName)

    required property var bar
    readonly property string screenName: root.bar.screen?.name ?? ""

    StyledIcon {
        source: Quickshell.iconPath(Notifications.hasHiddenNotifications ? "notification-active" : "notification-inactive")

        anchors {
            fill: parent
            margins: 1
        }
    }

    property PopupItem menu: PopupItem {
        id: menu

        owner: root
        popup: root.bar.popup
        show: Notifications.centerVisibleOn(root.screenName)
        onClosed: Notifications.closeCenterForScreen(root.screenName)
        implicitWidth: ShellSettings.tokens.popupWide
        fullHeight: true
        expand: Popup.ExpandRight

        NotificationsViewer {
            menu: menu
            anchors.fill: parent
        }
    }
}
