pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.UPower
import Quickshell.Bluetooth

import qs.widgets
import qs.bar.tray
import qs

TrayBacker {
    id: root

    trayId: "power"
    iconSource: Quickshell.iconPath(UPower.displayDevice.isLaptopBattery ? getIcon(UPower.displayDevice) : "gpm-battery-100")

    function getIcon(device) {
        if (!device || !device.ready)
            return "gpm-battery-missing";

        const percentage = device.percentage;
        let level = "000";

        if (percentage >= 0.95)
            level = "100";
        else if (percentage >= 0.75)
            level = "080";
        else if (percentage >= 0.55)
            level = "060";
        else if (percentage >= 0.35)
            level = "040";
        else if (percentage >= 0.15)
            level = "020";

        return device.state === 1 ? `gpm-battery-${level}-charging` : `gpm-battery-${level}`;
    }

    function formatTime(seconds) {
        if (seconds <= 0 || !isFinite(seconds))
            return "";

        const hours = Math.floor(seconds / 3600);
        const minutes = Math.floor((seconds % 3600) / 60);

        if (hours > 0) {
            return hours + "h " + minutes + "m";
        } else {
            return minutes + "m";
        }
    }

    // Filter devices that have batteries (percentage > 0), excluding laptop battery
    property var batteryDevices: {
        let devices = [];

        if (UPower.devices && UPower.devices.values) {
            for (let i = 0; i < UPower.devices.values.length; i++) {
                const dev = UPower.devices.values[i];

                if (dev.percentage > 0 && dev.ready && !dev.isLaptopBattery) {
                    devices.push(dev);
                }
            }
        }

        return devices;
    }

    button: StyledMouseArea {
        onClicked: root.clicked()

        StyledIcon {
            source: root.iconSource

            anchors {
                fill: parent
                margins: 1
            }
        }
    }

    menu: PopupContent {
        PopupHeader {
            visible: UPower.displayDevice.isLaptopBattery
            icon: root.getIcon(UPower.displayDevice)
            title: "Battery"

            subtitle: {
                const device = UPower.displayDevice;

                if (device.state === 4)
                    return "Fully charged";
                if (device.state === 1)
                    return device.timeToFull > 0 ? `${root.formatTime(device.timeToFull)} until full` : "Charging";
                if (device.state === 2 && device.timeToEmpty > 0)
                    return `${root.formatTime(device.timeToEmpty)} remaining`;

                return "";
            }

            Layout.fillWidth: true

            StyledText {
                text: `${Math.round(UPower.displayDevice.percentage * 100)}%`
                font.pixelSize: ShellSettings.tokens.fontTitle
                font.weight: Font.Medium
            }
        }

        StyledListView {
            id: deviceList
            spacing: ShellSettings.tokens.gapRow
            model: root.batteryDevices
            clip: true
            visible: root.batteryDevices.length > 0

            Layout.fillWidth: true
            Layout.preferredHeight: {
                const entryCount = Math.min(6, root.batteryDevices.length);

                return entryCount * ShellSettings.tokens.rowList + Math.max(0, entryCount - 1) * deviceList.spacing;
            }

            delegate: BatteryCard {
                device: modelData
                fallbackIcon: root.getIcon(modelData)
                width: ListView.view.width
                height: ShellSettings.tokens.rowList

                required property UPowerDevice modelData
            }
        }

        StyledText {
            text: "No battery devices found"
            color: ShellSettings.tokens.textSecondary
            horizontalAlignment: Text.AlignHCenter
            visible: !UPower.displayDevice.isLaptopBattery && root.batteryDevices.length === 0
            Layout.fillWidth: true
            Layout.topMargin: 8
            Layout.bottomMargin: 8
        }
    }
}
