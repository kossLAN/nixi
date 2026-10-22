import QtQuick
import Quickshell.Bluetooth

import qs.widgets
import qs

import "BluetoothIcons.js" as BluetoothIcons

ListRow {
    id: root

    required property BluetoothDevice device

    icon: BluetoothIcons.deviceIcon(root.device?.icon ?? "")
    title: root.device?.name || "Unknown Device"

    subtitle: {
        if (!root.device)
            return "Unknown";
        if (root.device.connected)
            return root.device.batteryAvailable ? `Connected · ${Math.round(root.device.battery * 100)}%` : "Connected";

        return root.device.paired ? "Paired" : "Available";
    }

    active: root.device?.connected ?? false
    hoverable: true

    IconButton {
        icon: root.device?.connected ? "remove-link" : "link"
        implicitSize: ShellSettings.tokens.iconSlot
        iconSize: 16
        enabled: root.device !== null

        onClicked: {
            if (root.device) {
                if (root.device.connected) {
                    root.device.disconnect();
                } else {
                    root.device.connect();
                }
            }
        }
    }
}
