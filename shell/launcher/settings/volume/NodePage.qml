pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs
import qs.widgets
import qs.launcher.settings

Item {
    id: root

    required property var nodes
    required property PwNode defaultNode

    required property string title
    required property string icon
    required property string mutedIcon
    required property string emptyText

    signal setDefault(node: PwNode)

    PwObjectTracker {
        objects: [root.defaultNode]
    }

    PwObjectTracker {
        objects: root.nodes
    }

    ColumnLayout {
        spacing: 6
        anchors.fill: parent

        DefaultDeviceCard {
            title: root.title
            icon: root.icon
            mutedIcon: root.mutedIcon
            node: root.defaultNode

            Layout.topMargin: 4
        }

        SectionLabel {
            title: root.title.replace("Default ", "") + "s"
            detail: `${root.nodes.length} available`
            Layout.topMargin: 16
        }

        StyledRectangle {
            color: ShellSettings.colors.active.base
            radius: ShellSettings.tokens.radiusControl

            Layout.fillWidth: true
            Layout.fillHeight: true

            StyledListView {
                id: nodeList
                model: root.nodes
                spacing: ShellSettings.tokens.gapRow
                clip: true
                visible: root.nodes.length > 0

                anchors {
                    fill: parent
                    margins: 4
                }

                delegate: Rectangle {
                    id: nodeCard
                    radius: ShellSettings.tokens.radiusControl
                    color: nodeHover.hovered ? ShellSettings.colors.active.light : "transparent"
                    clip: true

                    required property PwNode modelData
                    required property int index

                    property bool isDefault: modelData === root.defaultNode

                    implicitWidth: ListView.view.width
                    implicitHeight: 48

                    HoverHandler {
                        id: nodeHover
                    }

                    RowLayout {
                        spacing: 8
                        anchors {
                            fill: parent
                            margins: 8
                        }

                        StyledIcon {
                            icon: root.icon
                        }

                        ColumnLayout {
                            spacing: 2
                            Layout.fillWidth: true

                            StyledText {
                                text: nodeCard.modelData ? (nodeCard.modelData.nickname || nodeCard.modelData.description) : "Unknown"
                                font.pixelSize: ShellSettings.tokens.fontBody
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            StyledText {
                                text: nodeCard.modelData?.name ?? ""
                                color: ShellSettings.tokens.textSecondary
                                font.pixelSize: ShellSettings.tokens.fontBody
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        StyledMouseArea {
                            enabled: nodeCard.modelData?.audio !== null

                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24

                            onClicked: {
                                if (nodeCard.modelData?.audio) {
                                    nodeCard.modelData.audio.muted = !nodeCard.modelData.audio.muted;
                                }
                            }

                            StyledIcon {
                                icon: nodeCard.modelData?.audio?.muted ? root.mutedIcon : root.icon
                                anchors.centerIn: parent
                            }
                        }

                        StyledMouseArea {
                            Layout.preferredWidth: 16
                            Layout.preferredHeight: 16

                            onClicked: {
                                if (nodeCard.modelData) {
                                    root.setDefault(nodeCard.modelData);
                                }
                            }

                            RadioButton {
                                anchors.fill: parent
                                checked: nodeCard.isDefault
                            }
                        }
                    }
                }
            }

            Item {
                visible: root.nodes.length === 0
                anchors.fill: parent

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 12

                    StyledIcon {
                        icon: root.icon
                        color: ShellSettings.tokens.textSecondary
                        implicitSize: 36
                        Layout.alignment: Qt.AlignHCenter
                    }

                    StyledText {
                        text: root.emptyText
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
