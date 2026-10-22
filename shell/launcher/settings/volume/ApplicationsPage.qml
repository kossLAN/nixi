pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import qs
import qs.widgets
import qs.launcher.settings

Item {
    id: root

    required property var audioSinks
    required property PwNodeLinkTracker linkTracker

    ColumnLayout {
        spacing: 6
        anchors.fill: parent

        SectionLabel {
            title: "Applications"
            detail: `${root.linkTracker.linkGroups.length} playing`
            Layout.topMargin: 4
        }

        StyledRectangle {
            color: ShellSettings.colors.active.base
            radius: ShellSettings.tokens.radiusControl

            Layout.fillWidth: true
            Layout.fillHeight: true

            StyledListView {
                id: appList
                model: root.linkTracker.linkGroups
                spacing: ShellSettings.tokens.gapRow
                clip: true
                visible: root.linkTracker.linkGroups.length > 0

                anchors {
                    fill: parent
                    margins: 4
                }

                delegate: Rectangle {
                    id: appCard
                    radius: ShellSettings.tokens.radiusControl
                    color: appCard.expanded || appHover.hovered ? ShellSettings.colors.active.light : "transparent"
                    clip: true

                    HoverHandler {
                        id: appHover
                    }

                    required property PwLinkGroup modelData
                    required property int index

                    property PwNode appNode: modelData?.source ?? null
                    property bool expanded: false
                    property int collapsedHeight: Math.ceil(appContent.implicitHeight + 16)
                    property int expandedHeight: 8 + collapsedHeight + dropdownContent.implicitHeight

                    implicitWidth: ListView.view.width
                    implicitHeight: expanded ? expandedHeight : collapsedHeight

                    PwObjectTracker {
                        objects: [appCard.appNode]
                    }

                    PwNodePeakMonitor {
                        id: peakMonitor
                        node: appCard.appNode
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: appCard.expanded = !appCard.expanded
                    }

                    Behavior on implicitHeight {
                        SmoothedAnimation {
                            duration: 200
                        }
                    }

                    ColumnLayout {
                        id: appContent

                        spacing: 4

                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            margins: 8
                        }

                        RowLayout {
                            id: appMainRow
                            spacing: 8
                            Layout.fillWidth: true

                            StyledMouseArea {
                                enabled: appCard.appNode?.audio !== null
                                Layout.preferredWidth: 28
                                Layout.preferredHeight: 28

                                onClicked: {
                                    if (appCard.appNode?.audio) {
                                        appCard.appNode.audio.muted = !appCard.appNode.audio.muted;
                                    }
                                }

                                IconImage {
                                    id: appIcon
                                    visible: false
                                    anchors.fill: parent
                                    anchors.margins: 2

                                    source: {
                                        const props = appCard.appNode?.properties;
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
                                }

                                MultiEffect {
                                    source: appIcon
                                    anchors.fill: appIcon
                                    saturation: appCard.appNode?.audio?.muted ? -1.0 : 0.0
                                }
                            }

                            ColumnLayout {
                                spacing: 2
                                Layout.fillWidth: true

                                StyledText {
                                    text: appCard.appNode?.properties["media.name"] ?? appCard.appNode?.properties["application.name"] ?? "Unknown"
                                    font.pixelSize: ShellSettings.tokens.fontBody
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    spacing: 4
                                    Layout.fillWidth: true

                                    StyledText {
                                        text: appCard.appNode?.properties["application.name"] ?? ""
                                        color: ShellSettings.tokens.textSecondary
                                        font.pixelSize: ShellSettings.tokens.fontBody
                                        elide: Text.ElideRight
                                    }

                                    Rectangle {
                                        visible: appCard.appNode?.audio?.muted ?? false
                                        radius: height / 2
                                        color: ShellSettings.colors.active.dark
                                        Layout.preferredWidth: mutedText.implicitWidth + 6
                                        Layout.preferredHeight: mutedText.implicitHeight + 2

                                        StyledText {
                                            id: mutedText
                                            text: "Muted"
                                            font.pixelSize: ShellSettings.tokens.fontBody
                                            color: ShellSettings.colors.active.windowText
                                            anchors.centerIn: parent
                                        }
                                    }
                                }
                            }

                            ExpandArrow {
                                expanded: appCard.expanded
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                            }
                        }

                        // Full width volume slider
                        VolumeSlider {
                            implicitHeight: 6
                            handleHeight: 12
                            peak: peakMonitor.peak
                            value: appCard.appNode?.audio?.volume ?? 0

                            Layout.fillWidth: true
                            Layout.leftMargin: 6
                            Layout.rightMargin: 6
                            Layout.bottomMargin: 4

                            onValueChanged: {
                                if (!appCard.appNode || !appCard.appNode.audio || !appCard.appNode.ready)
                                    return;

                                appCard.appNode.audio.volume = value;
                            }
                        }
                    }

                    // Dropdown content for output routing
                    ColumnLayout {
                        id: dropdownContent
                        spacing: 6
                        opacity: appCard.expanded ? 1 : 0
                        visible: opacity > 0

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 150
                            }
                        }

                        anchors {
                            top: parent.top
                            topMargin: appCard.collapsedHeight
                            left: parent.left
                            right: parent.right
                            margins: 8
                        }

                        StyledText {
                            text: "Route to:"
                            font.pixelSize: ShellSettings.tokens.fontBody
                            color: ShellSettings.tokens.textSecondary
                        }

                        Repeater {
                            model: root.audioSinks

                            delegate: StyledMouseArea {
                                id: routeOption

                                required property PwNode modelData
                                required property int index

                                property bool isCurrentTarget: appCard.modelData?.target === modelData

                                Layout.fillWidth: true
                                Layout.preferredHeight: 28

                                onClicked: {
                                    if (appCard.appNode && modelData) {
                                        // NOTE: not possible as of now, but in the future should be
                                    }
                                }

                                RowLayout {
                                    spacing: 6
                                    anchors {
                                        fill: parent
                                        leftMargin: 8
                                        rightMargin: 8
                                    }

                                    StyledIcon {
                                        icon: "audio-speakers"
                                        implicitSize: 18
                                    }

                                    StyledText {
                                        text: routeOption.modelData ? (routeOption.modelData.nickname || routeOption.modelData.description) : "Unknown"
                                        font.pixelSize: ShellSettings.tokens.fontBody
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    RadioButton {
                                        checked: routeOption.isCurrentTarget
                                        Layout.preferredWidth: 16
                                        Layout.preferredHeight: 16
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Item {
                visible: root.linkTracker.linkGroups.length === 0
                anchors.fill: parent

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 12

                    StyledIcon {
                        icon: "audio-volume-high"
                        color: ShellSettings.tokens.textSecondary
                        implicitSize: 36
                        Layout.alignment: Qt.AlignHCenter
                    }

                    StyledText {
                        text: "No applications playing audio"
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
