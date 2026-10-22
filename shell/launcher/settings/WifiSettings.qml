pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import qs
import qs.services.network
import qs.widgets

SettingsBacker {
    icon: "network-wireless-signal-excellent"

    summary: "Wi-Fi and wired connections"
    label: "Network"

    content: Item {
        id: container

        function isSecured(network: WifiNetwork): bool {
            if (!network)
                return false;

            return network.security !== WifiSecurityType.Open && network.security !== WifiSecurityType.Owe;
        }

        Component.onCompleted: NetworkState.requestScanner()
        Component.onDestruction: NetworkState.releaseScanner()

        ColumnLayout {
            id: root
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
                        icon: {
                            if (NetworkState.wiredDevice) {
                                return "network-wired";
                            }

                            if (Networking.wifiEnabled && NetworkState.wifiDevice) {
                                return "network-wireless-signal-excellent";
                            } else {
                                return "network-wireless-offline";
                            }
                        }
                    }

                    ColumnLayout {
                        spacing: 1
                        Layout.fillWidth: true

                        StyledText {
                            text: {
                                if (NetworkState.wiredDevice)
                                    return `Ethernet (${NetworkState.wiredDevice.name})`;
                                return NetworkState.wifiDevice ? `WiFi (${NetworkState.wifiDevice.name})` : "No WiFi Device";
                            }
                            font.pixelSize: ShellSettings.tokens.fontTitle
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        StyledText {
                            text: {
                                if (NetworkState.wiredDevice)
                                    return NetworkState.wiredDevice.network?.name || (NetworkState.wiredDevice.linkSpeed > 0 ? `${NetworkState.wiredDevice.linkSpeed} Mbps` : "Connected");
                                if (!NetworkState.wifiDevice)
                                    return "Not Available";
                                if (!Networking.wifiEnabled)
                                    return "Disabled";
                                if (NetworkState.wifiDevice.connected)
                                    return "Connected";
                                return "Disconnected";
                            }
                            color: ShellSettings.tokens.textSecondary
                            font.pixelSize: ShellSettings.tokens.fontBody
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    ToggleSwitch {
                        visible: !NetworkState.wiredDevice
                        checked: Networking.wifiEnabled
                        enabled: Networking.wifiHardwareEnabled

                        Layout.alignment: Qt.AlignVCenter

                        onCheckedChanged: {
                            if (Networking.wifiEnabled !== checked) {
                                Networking.wifiEnabled = checked;

                                NetworkState.applyScannerState();
                            }
                        }
                    }
                }
            }

            SectionLabel {
                title: "Networks"
                detail: `${NetworkState.wifiNetworkCount} found`
                Layout.topMargin: 16
            }

            StyledRectangle {
                color: ShellSettings.colors.active.base
                radius: ShellSettings.tokens.radiusControl

                Layout.fillWidth: true
                Layout.fillHeight: true

                StyledListView {
                    id: networkList
                    model: NetworkState.wifiDevice ? NetworkState.wifiDevice.networks : null
                    spacing: ShellSettings.tokens.gapRow
                    clip: true
                    visible: networkList.count > 0

                    anchors {
                        fill: parent
                        margins: 4
                    }

                    delegate: Rectangle {
                        id: networkCard
                        radius: ShellSettings.tokens.radiusControl
                        color: networkCard.expanded || networkHover.hovered ? ShellSettings.colors.active.light : "transparent"
                        clip: true

                        HoverHandler {
                            id: networkHover
                        }

                        required property WifiNetwork modelData
                        property bool expanded: false
                        property bool forcePsk: false
                        property string psk: ""
                        property int collapsedHeight: 42
                        property bool needsPsk: container.isSecured(modelData) && (!modelData.known || forcePsk)
                        property int expandedHeight: 46 + dropdownContent.implicitHeight

                        implicitWidth: ListView.view.width
                        implicitHeight: expanded ? expandedHeight : collapsedHeight

                        function submitPsk(): void {
                            if (!modelData || psk === "")
                                return;

                            modelData.connectWithPsk(psk);
                            forcePsk = false;
                            psk = "";
                            expanded = false;
                        }

                        Connections {
                            target: networkCard.modelData

                            function onConnectionFailed(reason) {
                                if (reason === ConnectionFailReason.NoSecrets && container.isSecured(networkCard.modelData)) {
                                    networkCard.forcePsk = true;
                                    networkCard.expanded = true;
                                    passwordInput.forceActiveFocus();
                                }
                            }
                        }

                        Behavior on implicitHeight {
                            SmoothedAnimation {
                                duration: 200
                            }
                        }

                        RowLayout {
                            id: mainRow
                            spacing: 8
                            height: 30

                            anchors {
                                top: parent.top
                                left: parent.left
                                right: parent.right
                                margins: 6
                            }

                            StyledIcon {
                                implicitSize: 16
                                icon: {
                                    if (!networkCard.modelData)
                                        return "network-wireless-signal-excellent";

                                    const strength = networkCard.modelData.signalStrength;

                                    if (strength >= 0.66)
                                        return "network-wireless-signal-excellent";
                                    if (strength >= 0.33)
                                        return "network-wireless-signal-ok";

                                    return "network-wireless-signal-low";
                                }
                            }

                            ColumnLayout {
                                spacing: 0
                                Layout.fillWidth: true

                                StyledText {
                                    text: networkCard.modelData && networkCard.modelData.name ? networkCard.modelData.name : "Unknown Network"
                                    font.pixelSize: ShellSettings.tokens.fontBody
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            // Connect/Disconnect Button
                            StyledMouseArea {
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24

                                onClicked: {
                                    if (networkCard.modelData) {
                                        if (networkCard.modelData.connected) {
                                            networkCard.modelData.disconnect();
                                        } else if (networkCard.needsPsk) {
                                            networkCard.expanded = true;
                                            passwordInput.forceActiveFocus();
                                        } else {
                                            networkCard.modelData.connect();
                                        }
                                    }
                                }

                                StyledIcon {
                                    icon: networkCard.modelData && networkCard.modelData.connected ? "remove-link" : "link"
                                    implicitSize: 16
                                    anchors.centerIn: parent
                                }
                            }

                            ExpandArrow {
                                expanded: networkCard.expanded
                                visible: networkCard.modelData && networkCard.modelData.known

                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: networkCard.expanded = !networkCard.expanded
                                }
                            }
                        }

                        ColumnLayout {
                            id: dropdownContent
                            spacing: 6
                            opacity: networkCard.expanded ? 1 : 0
                            visible: opacity > 0 && networkCard.modelData && (networkCard.modelData.known || networkCard.needsPsk)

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

                            RowLayout {
                                visible: networkCard.needsPsk
                                spacing: 6
                                Layout.fillWidth: true

                                StyledTextInput {
                                    id: passwordInput
                                    text: networkCard.psk
                                    placeholderText: "Password"
                                    echoMode: TextInput.Password
                                    onTextChanged: networkCard.psk = text
                                    onAccepted: networkCard.submitPsk()

                                    Layout.fillWidth: true
                                }

                                StyledButton {
                                    enabled: networkCard.psk !== ""
                                    Layout.preferredWidth: 72
                                    Layout.preferredHeight: 28

                                    onClicked: networkCard.submitPsk()

                                    StyledText {
                                        text: "Connect"
                                        anchors.centerIn: parent
                                    }
                                }
                            }

                            StyledButton {
                                enabled: networkCard.modelData !== null && networkCard.modelData.known
                                visible: networkCard.modelData !== null && networkCard.modelData.known

                                Layout.fillWidth: true
                                Layout.preferredHeight: 24

                                onClicked: {
                                    if (networkCard.modelData) {
                                        networkCard.modelData.forget();
                                        networkCard.expanded = false;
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
                                        text: "Forget Network"
                                        font.pixelSize: ShellSettings.tokens.fontBody
                                    }
                                }
                            }
                        }
                    }
                }

                Item {
                    visible: networkList.count === 0
                    anchors.fill: parent

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 12

                        StyledIcon {
                            icon: "network-wireless-signal-excellent"
                            color: ShellSettings.tokens.textSecondary
                            implicitSize: 36
                            Layout.alignment: Qt.AlignHCenter
                        }

                        StyledText {
                            horizontalAlignment: Text.AlignHCenter
                            color: ShellSettings.tokens.textSecondary
                            font.pixelSize: ShellSettings.tokens.fontBody

                            text: {
                                if (!NetworkState.wifiDevice)
                                    return "No WiFi device found";
                                if (!Networking.wifiEnabled)
                                    return "WiFi is disabled\nEnable it to see networks";
                                return "No networks found\nEnable scanning to discover networks";
                            }

                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }
            }
        }
    }
}
