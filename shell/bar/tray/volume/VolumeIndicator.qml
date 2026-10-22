pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import qs.widgets
import qs.bar.tray
import qs

TrayBacker {
    id: root

    trayId: "volume"

    property PwNode sink: Pipewire.defaultAudioSink

    readonly property string volumeLevel: {
        if (root.sink?.audio?.muted)
            return "muted";
        if ((root.sink?.audio?.volume ?? 0) > 0.66)
            return "high";
        if ((root.sink?.audio?.volume ?? 0) > 0.33)
            return "medium";

        return "low";
    }

    iconSource: `root:resources/icons/papirus/audio-volume-${volumeLevel}.svg`

    button: StyledMouseArea {
        onClicked: root.clicked()

        StyledIcon {
            icon: `audio-volume-${root.volumeLevel}`

            anchors {
                fill: parent
                margins: 4
            }
        }
    }

    menu: PopupContent {
        id: menu

        property real entryHeight: ShellSettings.tokens.rowList

        // Default Audio
        VolumeCard {
            id: defaultCard
            node: root.sink
            Layout.fillWidth: true
            Layout.preferredHeight: menu.entryHeight

            leftWidget: StyledMouseArea {
                enabled: defaultCard.node?.audio !== null && defaultCard.node?.audio !== undefined
                onClicked: {
                    if (defaultCard.node?.audio) {
                        defaultCard.node.audio.muted = !defaultCard.node.audio.muted;
                    }
                }

                StyledIcon {
                    icon: `audio-volume-${root.volumeLevel}`

                    anchors {
                        fill: parent
                        margins: 5
                    }
                }
            }
        }

        // Application Mixer
        PwNodeLinkTracker {
            id: linkTracker
            node: root.sink
        }

        StyledListView {
            id: appList
            visible: linkTracker.linkGroups.length !== 0
            spacing: ShellSettings.tokens.gapRow
            model: linkTracker.linkGroups
            clip: true

            Layout.fillWidth: true
            Layout.preferredHeight: {
                const entryCount = Math.min(6, linkTracker.linkGroups.length);

                return entryCount * menu.entryHeight + Math.max(0, entryCount - 1) * appList.spacing;
            }

            delegate: VolumeCard {
                id: appCard
                node: modelData?.source ?? null
                label: appCard.node?.properties["media.name"] ?? ""
                width: ListView.view.width
                height: menu.entryHeight

                required property PwLinkGroup modelData

                leftWidget: StyledMouseArea {
                    enabled: appCard.node?.audio !== null && appCard.node?.audio !== undefined
                    onClicked: {
                        if (appCard.node?.audio) {
                            appCard.node.audio.muted = !appCard.node.audio.muted;
                        }
                    }

                    IconImage {
                        id: appIcon
                        visible: false

                        source: {
                            const props = appCard.node?.properties;
                            const fallbackIcon = "application-x-executable";

                            if (!props)
                                return Quickshell.iconPath("application-x-executable");

                            if (props["application.icon-name"] !== undefined) {
                                const iconName = props["application.icon-name"];
                                const appEntryIcon = DesktopEntries.heuristicLookup(iconName)?.icon ?? "";

                                return Quickshell.iconPath(appEntryIcon, iconName);
                            }

                            if (props["application.name"] !== undefined) {
                                const applicationName = props["application.name"];
                                const appEntryIcon = DesktopEntries.heuristicLookup(applicationName)?.icon ?? "";

                                return Quickshell.iconPath(appEntryIcon, fallbackIcon);
                            }

                            return Quickshell.iconPath(fallbackIcon);
                        }

                        anchors {
                            fill: parent
                            margins: 1
                        }
                    }

                    MultiEffect {
                        source: appIcon
                        anchors.fill: appIcon
                        saturation: appCard.node?.audio?.muted ? -1.0 : 0.0
                    }
                }
            }
        }
    }
}
