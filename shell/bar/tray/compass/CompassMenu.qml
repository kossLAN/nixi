pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

import qs
import qs.widgets
import qs.bar.tray
import qs.services.compass

TrayBacker {
    id: root

    trayId: "compass"
    enabled: Compass.supported && ShellSettings.settings.compassEnabled

    iconSource: "root:resources/icons/papirus/compass.svg"

    readonly property color iconColor: {
        switch (Compass.health) {
        case "error":
            return ShellSettings.colors.extra.close;
        case "running":
            return Compass.exitNode?.active ? ShellSettings.colors.active.highlight : ShellSettings.colors.active.windowText;
        }

        return ShellSettings.tokens.textSecondary;
    }

    button: StyledMouseArea {
        onClicked: root.clicked()

        StyledIcon {
            icon: "compass"
            color: root.iconColor

            anchors {
                fill: parent
                margins: 4
            }
        }
    }

    menu: PopupContent {
        Component.onCompleted: Compass.requestWatch()
        Component.onDestruction: Compass.releaseWatch()

        PopupHeader {
            icon: "compass"
            iconColor: root.iconColor
            title: "Compass"

            subtitle: {
                if (Compass.changing)
                    return Compass.pendingRunning ? "Starting" : "Stopping";

                if (!Compass.reachable)
                    return "Not running";

                switch (Compass.phase) {
                case "running":
                    return Compass.meshes.length > 0 ? Compass.meshes.join("  ") : "Connected";
                case "connecting":
                    return "Connecting";
                case "degraded":
                    return `Degraded: ${Compass.phaseDetail}`;
                case "failed":
                    return `Failed: ${Compass.phaseDetail}`;
                }

                return "";
            }

            Layout.fillWidth: true

            ToggleSwitch {
                checked: Compass.running
                enabled: !Compass.changing

                onCheckedChanged: {
                    if (checked !== Compass.running)
                        Compass.setRunning(checked);

                    checked = Qt.binding(() => Compass.running);
                }
            }
        }

        ListRow {
            visible: Compass.lastError !== ""
            icon: "network-error"
            iconColor: ShellSettings.colors.extra.close
            title: "Request failed"
            subtitle: Compass.lastError

            Layout.fillWidth: true
        }

        ListRow {
            readonly property bool exitActive: Compass.exitNode?.active ?? false

            visible: Compass.exitNode !== null
            icon: "globe"
            iconColor: exitActive ? ShellSettings.colors.active.highlight : ShellSettings.colors.extra.close
            title: `Exit node ${Compass.exitNode?.peer ?? ""}`
            subtitle: exitActive ? "Routing internet traffic" : "Unavailable, internet traffic is blocked"

            Layout.fillWidth: true

            IconButton {
                icon: "remove-link"
                implicitSize: ShellSettings.tokens.iconSlot
                iconSize: 16

                onClicked: Compass.setExitNode("")
            }
        }

        Repeater {
            model: ScriptModel {
                values: Compass.nodeNames
            }

            delegate: CompassNodeCard {
                required property string modelData

                node: Compass.nodesByName[modelData] ?? null
                local: true

                Layout.fillWidth: true
            }
        }

        StyledListView {
            id: peerList
            spacing: ShellSettings.tokens.gapRow
            clip: true
            visible: count > 0

            model: ScriptModel {
                values: Compass.peerNames
            }

            Layout.fillWidth: true
            Layout.preferredHeight: {
                const entryCount = Math.min(8, Compass.peerNames.length);

                return entryCount * ShellSettings.tokens.rowList + Math.max(0, entryCount - 1) * peerList.spacing;
            }

            delegate: CompassNodeCard {
                required property string modelData

                node: Compass.peersByName[modelData] ?? null
                width: ListView.view.width
                height: ShellSettings.tokens.rowList
            }
        }
    }
}
