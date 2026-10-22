pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Bluetooth

import qs.widgets
import qs.bar.tray
import qs

TrayBacker {
    id: root

    trayId: "bluetooth"
    enabled: ShellSettings.settings.bluetoothEnabled

    property BluetoothAdapter adapter: Bluetooth.defaultAdapter

    iconSource: `root:resources/icons/papirus/${root.adapter?.enabled ? "bluetooth-active" : "bluetooth-disabled"}.svg`

    button: StyledMouseArea {
        onClicked: root.clicked()

        StyledIcon {
            icon: root.adapter?.enabled ? "bluetooth-active" : "bluetooth-disabled"

            anchors {
                fill: parent
                margins: 4
            }
        }
    }

    menu: PopupContent {
        PopupHeader {
            icon: root.adapter?.enabled ? "bluetooth-active" : "bluetooth-disabled"
            title: "Bluetooth"

            subtitle: {
                if (!root.adapter)
                    return "No Adapter";

                return `${root.adapter.adapterId} · ${root.adapter.enabled ? "Powered on" : "Powered off"}`;
            }

            Layout.fillWidth: true

            IconButton {
                id: discoverButton
                icon: root.adapter?.discovering ? "view-refresh" : "edit-find"
                implicitSize: ShellSettings.tokens.iconSlot
                iconSize: 16
                enabled: root.adapter !== null

                onClicked: {
                    if (root.adapter) {
                        root.adapter.discovering = !root.adapter.discovering;
                    }
                }

                Timer {
                    interval: 15000
                    running: root.adapter?.discovering ?? false

                    onTriggered: {
                        if (root.adapter) {
                            root.adapter.discovering = false;
                        }
                    }
                }

                NumberAnimation on rotation {
                    from: 0
                    to: 360
                    duration: 900
                    loops: Animation.Infinite
                    running: root.adapter?.discovering ?? false
                    onRunningChanged: {
                        if (!running)
                            discoverButton.rotation = 0;
                    }
                }
            }

            ToggleSwitch {
                enabled: root.adapter !== null
                checked: root.adapter?.enabled ?? false

                onCheckedChanged: {
                    if (root.adapter && root.adapter.enabled !== checked) {
                        root.adapter.enabled = checked;
                    }
                }
            }
        }

        StyledListView {
            id: deviceList
            spacing: ShellSettings.tokens.gapRow
            model: Bluetooth.devices
            clip: true
            visible: deviceList.count > 0

            Layout.fillWidth: true
            Layout.preferredHeight: {
                const entryCount = Math.min(8, Bluetooth.devices && Bluetooth.devices.values ? Bluetooth.devices.values.length : 0);

                return entryCount * ShellSettings.tokens.rowList + Math.max(0, entryCount - 1) * deviceList.spacing;
            }

            delegate: BluetoothCard {
                device: modelData
                width: ListView.view.width
                height: ShellSettings.tokens.rowList

                required property BluetoothDevice modelData
            }
        }
    }
}
