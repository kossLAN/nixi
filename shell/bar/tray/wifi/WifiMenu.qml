pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Networking
import qs.widgets
import qs.bar
import qs.bar.tray
import qs.services.network
import qs.services.popup as PopupService
import qs

TrayBacker {
    id: root

    trayId: "wifi"
    property WifiNetwork passwordPromptNetwork: null

    iconSource: `root:resources/icons/papirus/${getIcon()}.svg`

    function getIcon() {
        if (NetworkState.ethernetConnected) {
            return "network-wired";
        }

        if (!Networking.wifiEnabled) {
            return "network-wireless-offline";
        }

        if (NetworkState.connectedWifiNetwork) {
            const strength = NetworkState.connectedWifiNetwork.signalStrength;

            if (strength >= 0.75)
                return "network-wireless-signal-good";
            if (strength >= 0.5)
                return "network-wireless-signal-ok";
            if (strength >= 0.25)
                return "network-wireless-signal-low";

            return "network-wireless-signal-none";
        }

        return "network-wireless-signal-excellent";
    }

    button: StyledMouseArea {
        onClicked: root.clicked()

        StyledIcon {
            icon: root.getIcon()

            anchors {
                fill: parent
                margins: 4
            }
        }
    }

    PopupService.PopupBacker {
        id: passwordPopup

        popupKey: "wifi-password"
        title: "WiFi Password"
        show: root.passwordPromptNetwork !== null
        minimumWidth: 260
        maximumWidth: 300

        onClosed: root.passwordPromptNetwork = null

        StyledRectangle {
            id: passwordPrompt

            anchors.fill: parent

            readonly property WifiNetwork network: root.passwordPromptNetwork
            property string psk: ""
            readonly property string networkName: network && network.name ? network.name : "Unknown Network"

            implicitWidth: 280
            implicitHeight: passwordPromptContent.implicitHeight + (2 * ShellSettings.tokens.padPanel)

            Keys.onEscapePressed: {
                passwordPopup.close();
            }

            ColumnLayout {
                id: passwordPromptContent

                anchors {
                    fill: parent
                    margins: ShellSettings.tokens.padPanel
                }

                spacing: 8

                RowLayout {
                    spacing: 8
                    Layout.fillWidth: true

                    StyledIcon {
                        icon: "dialog-password"
                        implicitSize: ShellSettings.tokens.iconHeader
                    }

                    ColumnLayout {
                        spacing: 0
                        Layout.fillWidth: true

                        StyledText {
                            text: "WiFi Password"
                            color: ShellSettings.colors.active.windowText
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        StyledText {
                            text: passwordPrompt.networkName
                            color: ShellSettings.tokens.textSecondary
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                }

                StyledTextInput {
                    id: passwordInput
                    color: ShellSettings.colors.active.base

                    text: passwordPrompt.psk
                    placeholderText: "Password"
                    isSensitive: true
                    onTextChanged: passwordPrompt.psk = text
                    onAccepted: {
                        if (passwordPrompt.psk !== "") {
                            passwordPrompt.network.connectWithPsk(passwordPrompt.psk);
                            passwordPopup.close();
                        }
                    }

                    Layout.fillWidth: true
                    Layout.preferredHeight: 30

                    Component.onCompleted: forceActiveFocus()
                    onVisibleChanged: if (visible)
                        forceActiveFocus()
                }

                RowLayout {
                    spacing: 6
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28

                    StyledButton {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        onClicked: {
                            passwordPopup.close();
                        }

                        StyledText {
                            text: "Cancel"
                            anchors.centerIn: parent
                        }
                    }

                    StyledButton {
                        enabled: passwordPrompt.psk !== ""
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        onClicked: {
                            passwordPrompt.network.connectWithPsk(passwordPrompt.psk);
                            passwordPopup.close();
                        }

                        StyledText {
                            text: "Connect"
                            anchors.centerIn: parent
                        }
                    }
                }
            }
        }

        Connections {
            target: passwordPopup

            function onShowChanged() {
                if (passwordPopup.show)
                    passwordPrompt.psk = "";
            }
        }
    }

    menu: PopupContent {
        id: menu

        function openPasswordPrompt(network: WifiNetwork): void {
            if (!network)
                return;

            root.closeRequested();
            root.passwordPromptNetwork = network;
        }

        Component.onCompleted: NetworkState.requestScanner()
        Component.onDestruction: NetworkState.releaseScanner()

        PopupHeader {
            icon: {
                if (NetworkState.wiredDevice)
                    return "network-wired";

                return Networking.wifiEnabled ? "network-wireless-signal-excellent" : "network-wireless-offline";
            }
            title: NetworkState.wiredDevice ? "Ethernet" : "Wi-Fi"

            subtitle: {
                if (NetworkState.wiredDevice) {
                    const device = NetworkState.wiredDevice;
                    const detail = device.network?.name || (device.linkSpeed > 0 ? `${device.linkSpeed} Mbps` : "Connected");

                    return `${device.name} · ${detail}`;
                }

                if (!NetworkState.wifiDevice)
                    return "Not Available";

                let state = "Disconnected";

                if (!Networking.wifiEnabled)
                    state = "Disabled";
                else if (NetworkState.wifiDevice.connected)
                    state = "Connected";

                return `${NetworkState.wifiDevice.name} · ${state}`;
            }

            Layout.fillWidth: true

            ToggleSwitch {
                visible: !NetworkState.wiredDevice
                checked: Networking.wifiEnabled
                enabled: Networking.wifiHardwareEnabled

                onCheckedChanged: {
                    if (Networking.wifiEnabled !== checked) {
                        Networking.wifiEnabled = checked;

                        NetworkState.applyScannerState();
                    }
                }
            }
        }

        StyledListView {
            id: networkList
            spacing: ShellSettings.tokens.gapRow
            model: NetworkState.wifiDevice ? NetworkState.wifiDevice.networks : null
            clip: true

            Layout.fillWidth: true
            Layout.preferredHeight: {
                const networks = NetworkState.wifiDevice && NetworkState.wifiDevice.networks ? NetworkState.wifiDevice.networks.values : null;
                const entryCount = Math.min(8, networks ? networks.length : 0);

                return entryCount * ShellSettings.tokens.rowList + Math.max(0, entryCount - 1) * networkList.spacing;
            }

            delegate: WifiCard {
                network: modelData
                width: ListView.view.width
                height: ShellSettings.tokens.rowList

                required property WifiNetwork modelData

                onPasswordRequested: function (network) {
                    menu.openPasswordPrompt(network);
                }
            }
        }
    }
}
