import QtQuick
import Quickshell.Networking
import qs.widgets
import qs

ListRow {
    id: root

    required property WifiNetwork network
    property bool forcePsk: false
    readonly property bool secured: network !== null && network.security !== WifiSecurityType.Open && network.security !== WifiSecurityType.Owe
    readonly property bool needsPsk: secured && (!network.connected || forcePsk)

    signal passwordRequested(WifiNetwork network)

    icon: {
        const strength = root.network?.signalStrength ?? 1;

        if (strength >= 0.75)
            return "network-wireless-signal-good";
        if (strength >= 0.5)
            return "network-wireless-signal-ok";
        if (strength >= 0.25)
            return "network-wireless-signal-low";

        return "network-wireless-signal-none";
    }

    title: root.network && root.network.name ? root.network.name : "Unknown Network"

    subtitle: {
        if (!root.network)
            return "Unknown";
        if (root.network.stateChanging)
            return "Connecting...";
        if (root.network.connected)
            return "Connected";
        if (root.needsPsk)
            return "Password required";
        if (root.network.known)
            return "Saved";

        return "Available";
    }

    active: root.network?.connected ?? false
    hoverable: true

    function requestPassword(): void {
        if (!root.network)
            return;

        root.forcePsk = true;
        root.passwordRequested(root.network);
    }

    Connections {
        target: root.network

        function onConnectionFailed(reason) {
            if (reason === ConnectionFailReason.NoSecrets && root.secured) {
                root.requestPassword();
            }
        }

        function onConnectedChanged() {
            if (root.network.connected) {
                root.forcePsk = false;
            }
        }

        function onKnownChanged() {
            if (root.network.known) {
                root.forcePsk = false;
            }
        }
    }

    IconButton {
        icon: root.network?.connected ? "remove-link" : "link"
        implicitSize: ShellSettings.tokens.iconSlot
        iconSize: 16
        enabled: root.network !== null

        onClicked: {
            if (root.network) {
                if (root.network.connected) {
                    root.network.disconnect();
                } else if (root.secured) {
                    root.requestPassword();
                } else {
                    root.network.connect();
                }
            }
        }
    }
}
