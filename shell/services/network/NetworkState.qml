pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    property int scannerRequests: 0

    readonly property WifiDevice wifiDevice: {
        const devices = Networking.devices?.values;
        if (!devices)
            return null;

        for (let i = 0; i < devices.length; i++) {
            const dev = devices[i];
            if (dev.type === DeviceType.Wifi)
                return dev;
        }

        return null;
    }

    readonly property var wiredDevice: {
        const devices = Networking.devices?.values;
        if (!devices)
            return null;

        for (let i = 0; i < devices.length; i++) {
            const dev = devices[i];
            if (dev.type === DeviceType.Wired && dev.connected)
                return dev;
        }

        return null;
    }

    readonly property bool ethernetConnected: wiredDevice !== null
    readonly property WifiNetwork connectedWifiNetwork: {
        const networks = wifiDevice?.networks?.values;
        if (!networks)
            return null;

        for (let i = 0; i < networks.length; i++) {
            const net = networks[i];
            if (net.connected)
                return net;
        }

        return null;
    }

    readonly property int wifiNetworkCount: wifiDevice?.networks?.values?.length ?? 0

    function requestScanner(): void {
        scannerRequests += 1;
        applyScannerState();
    }

    function releaseScanner(): void {
        scannerRequests = Math.max(0, scannerRequests - 1);
        applyScannerState();
    }

    function applyScannerState(): void {
        if (!wifiDevice)
            return;

        wifiDevice.scannerEnabled = scannerRequests > 0 && Networking.wifiEnabled;
    }

    onWifiDeviceChanged: applyScannerState()

    Connections {
        target: Networking

        function onWifiEnabledChanged(): void {
            root.applyScannerState();
        }
    }
}
