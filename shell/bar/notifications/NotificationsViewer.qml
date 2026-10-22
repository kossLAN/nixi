pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Bluetooth
import Quickshell.Networking

import qs
import qs.bar
import qs.widgets
import qs.notifications
import qs.bar.notifications.calendar
import qs.services.brightness
import qs.services.gsr
import qs.services.idlehandler
import qs.services.network
import qs.services.power
import qs.services.screenshot

Item {
    id: root

    required property PopupItem menu

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Timer {
        id: screenshotTimer
        interval: 250
        onTriggered: Screenshot.selectRegionAndCapture()
    }

    ColumnLayout {
        spacing: 0
        anchors.fill: parent

        RowLayout {
            spacing: 8

            Layout.fillWidth: true
            Layout.margins: ShellSettings.tokens.padPanel

            ColumnLayout {
                spacing: 0

                Layout.fillWidth: true

                StyledText {
                    text: Qt.formatDate(clock.date, "dddd, d MMMM")
                    font.pixelSize: ShellSettings.tokens.fontTitle
                    font.weight: Font.Medium
                    elide: Text.ElideRight

                    Layout.fillWidth: true
                }

                StyledText {
                    text: {
                        const count = Notifications.hiddenNotifications.length;
                        return count === 1 ? "1 notification" : `${count} notifications`;
                    }
                    color: ShellSettings.tokens.textSecondary
                    elide: Text.ElideRight

                    Layout.fillWidth: true
                }
            }

            PowerButton {
                icon: "system-lock-screen"
                visible: ShellSettings.settings.controlCenterEnabled

                onClicked: {
                    Notifications.closeCenter();
                    PowerActions.lock();
                }
            }

            PowerButton {
                icon: "system-suspend"
                visible: ShellSettings.settings.controlCenterEnabled

                onClicked: {
                    Notifications.closeCenter();
                    PowerActions.suspend();
                }
            }

            PowerButton {
                icon: "system-log-out"
                visible: ShellSettings.settings.controlCenterEnabled && PowerActions.canLogout

                onClicked: {
                    Notifications.closeCenter();
                    PowerActions.request("logout");
                }
            }

            PowerButton {
                icon: "system-reboot"
                visible: ShellSettings.settings.controlCenterEnabled

                onClicked: {
                    Notifications.closeCenter();
                    PowerActions.request("reboot");
                }
            }

            PowerButton {
                icon: "system-shutdown"
                danger: true
                visible: ShellSettings.settings.controlCenterEnabled

                onClicked: {
                    Notifications.closeCenter();
                    PowerActions.request("poweroff");
                }
            }
        }

        GridLayout {
            visible: ShellSettings.settings.controlCenterEnabled
            columns: 3
            rowSpacing: 8
            columnSpacing: 8

            Layout.fillWidth: true
            Layout.leftMargin: ShellSettings.tokens.padPanel
            Layout.rightMargin: ShellSettings.tokens.padPanel
            Layout.bottomMargin: ShellSettings.tokens.padPanel

            QuickToggle {
                icon: "network-wireless-signal-excellent"
                label: "Wi-Fi"
                enabled: Networking.wifiHardwareEnabled
                checked: Networking.wifiEnabled
                status: {
                    if (NetworkState.ethernetConnected)
                        return "Ethernet";
                    if (!Networking.wifiEnabled)
                        return "Off";

                    return NetworkState.connectedWifiNetwork?.name ?? "On";
                }

                onClicked: {
                    Networking.wifiEnabled = !Networking.wifiEnabled;
                    NetworkState.applyScannerState();
                }

                Layout.fillWidth: true
                Layout.preferredWidth: 1
            }

            QuickToggle {
                icon: "bluetooth-active"
                label: "Bluetooth"
                visible: ShellSettings.settings.bluetoothEnabled && !!Bluetooth.defaultAdapter
                checked: Bluetooth.defaultAdapter?.enabled ?? false
                status: {
                    if (!checked)
                        return "Off";

                    const connected = (Bluetooth.devices?.values ?? []).filter(device => device.connected).length;
                    return connected > 0 ? `${connected} connected` : "On";
                }

                onClicked: {
                    if (Bluetooth.defaultAdapter)
                        Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled;
                }

                Layout.fillWidth: true
                Layout.preferredWidth: 1
            }

            QuickToggle {
                icon: "notification-disabled"
                label: "Do not disturb"
                checked: Notifications.doNotDisturb
                status: checked ? "On" : "Off"

                onClicked: Notifications.doNotDisturb = !Notifications.doNotDisturb

                Layout.fillWidth: true
                Layout.preferredWidth: 1
            }

            QuickToggle {
                icon: "simplescreenrecorder-panel"
                label: "Record"
                visible: ShellSettings.settings.gsrEnabled
                checked: GpuScreenRecord.isRunning
                status: checked ? (GpuScreenRecord.isReplayMode ? "Replay" : "Recording") : "Idle"

                onClicked: GpuScreenRecord.toggle()

                Layout.fillWidth: true
                Layout.preferredWidth: 1
            }

            QuickToggle {
                icon: "caffeine-cup-full"
                label: "Keep awake"
                checked: IdleHandler.keepAwake
                status: checked ? "On" : "Off"

                onClicked: IdleHandler.keepAwake = !IdleHandler.keepAwake

                Layout.fillWidth: true
                Layout.preferredWidth: 1
            }

            QuickToggle {
                icon: "screenshooter-symbolic"
                label: "Screenshot"
                status: "Region"

                onClicked: {
                    Notifications.closeCenter();
                    screenshotTimer.restart();
                }

                Layout.fillWidth: true
                Layout.preferredWidth: 1
            }
        }

        RowLayout {
            visible: ShellSettings.settings.controlCenterEnabled && Brightness.available
            spacing: 10

            Layout.fillWidth: true
            Layout.leftMargin: ShellSettings.tokens.padPanel
            Layout.rightMargin: ShellSettings.tokens.padPanel
            Layout.bottomMargin: ShellSettings.tokens.padPanel

            StyledIcon {
                icon: "weather-clear"
            }

            StyledSlider {
                implicitHeight: 8
                handleHeight: 12
                railColor: ShellSettings.colors.active.base
                value: Brightness.value

                onMoved: Brightness.set(value)

                Layout.fillWidth: true
            }

            StyledText {
                text: `${Math.round(Brightness.value * 100)}%`
                color: ShellSettings.tokens.textSecondary
                horizontalAlignment: Text.AlignRight

                Layout.preferredWidth: 32
            }
        }

        RowLayout {
            spacing: 8

            Layout.fillWidth: true
            Layout.preferredHeight: 32
            Layout.leftMargin: ShellSettings.tokens.padPanel
            Layout.rightMargin: ShellSettings.tokens.padPanel

            StyledText {
                text: "Notifications"
                color: ShellSettings.tokens.textSecondary
                font.pixelSize: ShellSettings.tokens.fontLabel
                font.weight: Font.Medium
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 0.44

                Layout.fillWidth: true
            }

            StyledMouseArea {
                visible: Notifications.hasHiddenNotifications
                color: ShellSettings.tokens.hover
                hoverColor: ShellSettings.colors.active.light

                onClicked: notificationsList.clearNotifications()

                Layout.preferredWidth: clearRow.implicitWidth + 16
                Layout.preferredHeight: 24

                RowLayout {
                    id: clearRow
                    spacing: 6
                    anchors.centerIn: parent

                    StyledIcon {
                        icon: "edit-delete"
                        color: ShellSettings.tokens.textSecondary
                        implicitSize: ShellSettings.tokens.iconSmall
                    }

                    StyledText {
                        text: "Clear all"
                        color: ShellSettings.tokens.textSecondary
                    }
                }
            }
        }

        Item {
            clip: true

            Layout.fillWidth: true
            Layout.fillHeight: true

            NotificationsList {
                id: notificationsList
                menu: root.menu
                spacing: 8
                visible: Notifications.hasHiddenNotifications

                anchors {
                    fill: parent
                    topMargin: 8
                    leftMargin: ShellSettings.tokens.padPanel
                    rightMargin: ShellSettings.tokens.padPanel
                }
            }

            ColumnLayout {
                id: notificationsInfo
                anchors.centerIn: parent
                spacing: 12
                visible: !Notifications.hasHiddenNotifications

                onVisibleChanged: showAnim.restart()

                StyledIcon {
                    source: Quickshell.iconPath("notification-inactive")
                    implicitSize: 36

                    Layout.alignment: Qt.AlignHCenter
                }

                StyledText {
                    text: "No notifications"
                    color: ShellSettings.tokens.textSecondary
                    font.pixelSize: ShellSettings.tokens.fontTitle

                    Layout.alignment: Qt.AlignHCenter
                }

                NumberAnimation {
                    id: showAnim
                    target: notificationsInfo
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: 1000
                    easing.type: Easing.OutCubic
                }
            }
        }

        CalendarWidget {
            visible: ShellSettings.settings.calendarEnabled

            Layout.fillWidth: true
            Layout.preferredHeight: 250
            Layout.margins: ShellSettings.tokens.padPanel
        }
    }
}
