pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

import qs
import qs.widgets

import "../../bar/tray/bluetooth/BluetoothIcons.js" as BluetoothIcons

SettingsBacker {
    icon: "bluetooth-active"

    enabled: ShellSettings.settings.bluetoothEnabled

    summary: "Adapter and paired devices"
    label: "Bluetooth"

    content: Item {
        ColumnLayout {
            spacing: 6

            anchors {
                fill: parent
                margins: ShellSettings.tokens.padPanel
            }

            FloatingCard {
                Layout.fillWidth: true
                Layout.topMargin: 4

                RowLayout {
                    spacing: 10
                    Layout.fillWidth: true

                    StyledIcon {
                        implicitSize: 22
                        icon: Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled ? "bluetooth-active" : "bluetooth-disabled"
                    }

                    ColumnLayout {
                        spacing: 1
                        Layout.fillWidth: true

                        StyledText {
                            text: Bluetooth.defaultAdapter ? Bluetooth.defaultAdapter.name : "No Adapter"
                            font.pixelSize: ShellSettings.tokens.fontTitle
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        StyledText {
                            text: Bluetooth.defaultAdapter ? Bluetooth.defaultAdapter.adapterId : "N/A"
                            color: ShellSettings.tokens.textSecondary
                            font.pixelSize: ShellSettings.tokens.fontBody
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    // Scan Button (like bar widget)
                    StyledMouseArea {
                        enabled: Bluetooth.defaultAdapter !== null && Bluetooth.defaultAdapter.enabled

                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 24

                        onClicked: {
                            if (Bluetooth.defaultAdapter) {
                                Bluetooth.defaultAdapter.discovering = !Bluetooth.defaultAdapter.discovering;
                            }
                        }

                        Timer {
                            id: discoveryTimer
                            interval: 15000
                            running: Bluetooth.defaultAdapter?.discovering ?? false

                            onTriggered: {
                                if (Bluetooth.defaultAdapter) {
                                    Bluetooth.defaultAdapter.discovering = false;
                                }
                            }
                        }

                        StyledIcon {
                            id: searchIcon
                            transformOrigin: Item.Center
                            icon: Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.discovering ? "view-refresh" : "edit-find"
                            implicitSize: 16
                            anchors.centerIn: parent

                            NumberAnimation on rotation {
                                from: 0
                                to: 360
                                duration: 900
                                loops: Animation.Infinite
                                running: Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.discovering
                                onRunningChanged: {
                                    if (!running)
                                        searchIcon.rotation = 0;
                                }
                            }
                        }
                    }

                    ToggleSwitch {
                        checked: Bluetooth.defaultAdapter?.enabled ?? false
                        enabled: Bluetooth.defaultAdapter !== null

                        Layout.alignment: Qt.AlignVCenter

                        onCheckedChanged: {
                            if (Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled !== checked) {
                                Bluetooth.defaultAdapter.enabled = checked;
                            }
                        }
                    }
                }
            }

            SectionLabel {
                title: "Devices"
                detail: Bluetooth.devices && Bluetooth.devices.values ? `${Bluetooth.devices.values.length} found` : "0 found"
                Layout.topMargin: 16
            }

            StyledRectangle {
                color: ShellSettings.colors.active.base
                radius: ShellSettings.tokens.radiusControl

                Layout.fillWidth: true
                Layout.fillHeight: true

                StyledListView {
                    id: deviceList
                    model: Bluetooth.devices
                    spacing: ShellSettings.tokens.gapRow
                    clip: true
                    visible: Bluetooth.devices && Bluetooth.devices.values && Bluetooth.devices.values.length > 0

                    anchors {
                        fill: parent
                        margins: 4
                    }

                    delegate: Rectangle {
                        id: deviceCard
                        radius: ShellSettings.tokens.radiusControl
                        color: deviceCard.expanded || deviceHover.hovered ? ShellSettings.colors.active.light : "transparent"
                        clip: true

                        required property BluetoothDevice modelData
                        property bool expanded: false
                        property int collapsedHeight: 52
                        property int expandedHeight: 56 + dropdownContent.implicitHeight

                        implicitWidth: ListView.view.width
                        implicitHeight: expanded ? expandedHeight : collapsedHeight

                        HoverHandler {
                            id: deviceHover
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: deviceCard.expanded = !deviceCard.expanded
                        }

                        Behavior on implicitHeight {
                            SmoothedAnimation {
                                duration: 200
                            }
                        }

                        RowLayout {
                            id: mainRow
                            spacing: 8
                            height: 36

                            anchors {
                                top: parent.top
                                left: parent.left
                                right: parent.right
                                margins: 8
                            }

                            StyledIcon {
                                icon: BluetoothIcons.deviceIcon(deviceCard.modelData?.icon ?? "")
                            }

                            ColumnLayout {
                                spacing: 1

                                Layout.fillWidth: true

                                StyledText {
                                    text: deviceCard.modelData && deviceCard.modelData.name ? deviceCard.modelData.name : "Unknown Device"
                                    font.pixelSize: ShellSettings.tokens.fontBody
                                    elide: Text.ElideRight

                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    spacing: 4
                                    Layout.fillWidth: true

                                    StyledText {
                                        text: deviceCard.modelData ? deviceCard.modelData.address : ""
                                        color: ShellSettings.tokens.textSecondary
                                        font.pixelSize: ShellSettings.tokens.fontBody
                                        elide: Text.ElideRight
                                    }

                                    StyledRectangle {
                                        visible: deviceCard.modelData && deviceCard.modelData.batteryAvailable
                                        radius: height / 2
                                        Layout.preferredWidth: batteryText.implicitWidth + 6
                                        Layout.preferredHeight: batteryText.implicitHeight + 2

                                        StyledText {
                                            id: batteryText
                                            text: deviceCard.modelData && deviceCard.modelData.batteryAvailable ? `${Math.round(deviceCard.modelData.battery * 100)}%` : ""
                                            font.pixelSize: ShellSettings.tokens.fontBody
                                            anchors.centerIn: parent
                                        }
                                    }
                                }
                            }

                            StyledMouseArea {
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24

                                onClicked: {
                                    if (deviceCard.modelData) {
                                        if (deviceCard.modelData.connected) {
                                            deviceCard.modelData.disconnect();
                                        } else {
                                            deviceCard.modelData.connect();
                                        }
                                    }
                                }

                                StyledIcon {
                                    icon: deviceCard.modelData && deviceCard.modelData.connected ? "remove-link" : "link"
                                    implicitSize: 16
                                    anchors.centerIn: parent
                                }
                            }

                            // Expand Arrow
                            ExpandArrow {
                                expanded: deviceCard.expanded

                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                            }
                        }

                        // Dropdown Content - below main row with fade
                        ColumnLayout {
                            id: dropdownContent
                            spacing: 6
                            opacity: deviceCard.expanded ? 1 : 0
                            visible: opacity > 0

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 150
                                }
                            }

                            anchors {
                                top: mainRow.bottom
                                left: parent.left
                                right: parent.right
                                margins: 8
                                topMargin: 4
                            }

                            // Paired Toggle
                            RowLayout {
                                spacing: 8
                                Layout.fillWidth: true

                                StyledText {
                                    text: "Paired"
                                    font.pixelSize: ShellSettings.tokens.fontBody
                                    Layout.fillWidth: true
                                }

                                ToggleSwitch {
                                    checked: deviceCard.modelData?.paired ?? false
                                    enabled: deviceCard.modelData !== null && !deviceCard.modelData.paired

                                    onCheckedChanged: {
                                        if (deviceCard.modelData && checked && !deviceCard.modelData.paired) {
                                            deviceCard.modelData.pair();
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                spacing: 8
                                Layout.fillWidth: true

                                StyledText {
                                    text: "Trusted"
                                    font.pixelSize: ShellSettings.tokens.fontBody
                                    Layout.fillWidth: true
                                }

                                ToggleSwitch {
                                    checked: deviceCard.modelData?.trusted ?? false
                                    enabled: deviceCard.modelData !== null && deviceCard.modelData.paired

                                    onCheckedChanged: {
                                        if (deviceCard.modelData && deviceCard.modelData.trusted !== checked) {
                                            deviceCard.modelData.trusted = checked;
                                        }
                                    }
                                }
                            }

                            StyledButton {
                                enabled: deviceCard.modelData !== null && deviceCard.modelData.paired

                                Layout.fillWidth: true
                                Layout.preferredHeight: 24

                                onClicked: {
                                    if (deviceCard.modelData) {
                                        deviceCard.modelData.forget();
                                        deviceCard.expanded = false;
                                    }
                                }

                                RowLayout {
                                    spacing: 4
                                    anchors.centerIn: parent

                                    StyledIcon {
                                        icon: "edit-delete"
                                        implicitSize: 16
                                    }

                                    StyledText {
                                        text: "Forget Device"
                                        font.pixelSize: ShellSettings.tokens.fontBody
                                    }
                                }
                            }
                        }
                    }
                }

                Item {
                    visible: !Bluetooth.devices || !Bluetooth.devices.values || Bluetooth.devices.values.length === 0
                    anchors.fill: parent

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 12

                        StyledIcon {
                            icon: "bluetooth-active"
                            color: ShellSettings.tokens.textSecondary
                            implicitSize: 36
                            Layout.alignment: Qt.AlignHCenter
                        }

                        StyledText {
                            text: Bluetooth.defaultAdapter?.enabled ? "No devices found\nEnable scanning to discover devices" : "Bluetooth is disabled\nEnable it to see devices"
                            horizontalAlignment: Text.AlignHCenter
                            color: ShellSettings.tokens.textSecondary
                            font.pixelSize: ShellSettings.tokens.fontBody
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }
            }
        }
    }
}
