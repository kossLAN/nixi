pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Io

import qs
import qs.widgets

Item {
    id: root

    required property list<SettingsBacker> model

    property list<SettingsBacker> enabledModel: model.filter(x => x.enabled)
    property int currentIndex: 0
    property real headerRightInset: 0
    property string hostname: ""

    readonly property SettingsBacker currentItem: enabledModel[currentIndex] ?? null

    Process {
        command: ["hostname"]
        running: true
        stdout: SplitParser {
            onRead: data => root.hostname = data.trim()
        }
    }

    RowLayout {
        spacing: 0
        anchors.fill: parent

        Rectangle {
            color: ShellSettings.colors.active.base
            topLeftRadius: ShellSettings.tokens.radiusSurface - 1
            bottomLeftRadius: ShellSettings.tokens.radiusSurface - 1

            Layout.preferredWidth: 180
            Layout.fillHeight: true
            Layout.topMargin: 1
            Layout.bottomMargin: 1
            Layout.leftMargin: 1

            ColumnLayout {
                spacing: 2

                anchors {
                    fill: parent
                    margins: 8
                }

                RowLayout {
                    spacing: 10

                    Layout.fillWidth: true
                    Layout.preferredHeight: 52
                    Layout.leftMargin: 4
                    Layout.rightMargin: 4
                    Layout.bottomMargin: 6

                    Item {
                        id: profileImage

                        layer.enabled: true
                        layer.effect: OpacityMask {
                            maskSource: Rectangle {
                                width: profileImage.width
                                height: profileImage.height
                                radius: width / 2
                                color: "black"
                            }
                        }

                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40

                        Image {
                            source: "root:resources/general/pfp.jpg"
                            anchors.fill: parent
                        }
                    }

                    ColumnLayout {
                        spacing: 0
                        Layout.fillWidth: true

                        StyledText {
                            text: Quickshell.env("USER") || "User"
                            font.pixelSize: ShellSettings.tokens.fontTitle
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        StyledText {
                            text: root.hostname
                            color: ShellSettings.tokens.textSecondary
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                }

                Repeater {
                    model: root.enabledModel.filter(x => !x.pinnedBottom)
                    delegate: navButton
                }

                Item {
                    Layout.fillHeight: true
                }

                Repeater {
                    model: root.enabledModel.filter(x => x.pinnedBottom)
                    delegate: navButton
                }
            }
        }

        ColumnLayout {
            spacing: 0
            Layout.fillWidth: true
            Layout.fillHeight: true

            PopupHeader {
                icon: root.currentItem?.icon ?? ""
                title: root.currentItem?.label ?? ""
                subtitle: root.currentItem?.summary ?? ""
                horizontalPadding: 0
                iconSlot: ShellSettings.tokens.iconHeader
                implicitHeight: ShellSettings.tokens.rowHeader

                Layout.fillWidth: true
                Layout.topMargin: ShellSettings.tokens.padPanel
                Layout.bottomMargin: 8
                Layout.leftMargin: ShellSettings.tokens.padPanel
                Layout.rightMargin: ShellSettings.tokens.padPanel + root.headerRightInset
            }

            Loader {
                id: wrapper
                active: root.currentItem?.content ?? false
                sourceComponent: root.currentItem?.content ?? null

                Layout.fillWidth: true
                Layout.fillHeight: true

                onSourceComponentChanged: opacityAnim.restart()

                NumberAnimation {
                    id: opacityAnim
                    target: wrapper
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: 400
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    Component {
        id: navButton

        StyledMouseArea {
            id: navDelegate

            required property SettingsBacker modelData

            readonly property int modelIndex: root.enabledModel.indexOf(modelData)
            readonly property bool selected: modelIndex === root.currentIndex
            readonly property color contentColor: modelData.pinnedBottom && !selected ? ShellSettings.tokens.textSecondary : ShellSettings.colors.active.windowText

            color: selected ? ShellSettings.tokens.selected : "transparent"

            Layout.fillWidth: true
            Layout.preferredHeight: ShellSettings.tokens.rowNav

            onClicked: root.currentIndex = modelIndex

            RowLayout {
                spacing: 10

                anchors {
                    fill: parent
                    leftMargin: 8
                    rightMargin: 8
                }

                StyledIcon {
                    icon: navDelegate.modelData.icon
                    color: navDelegate.contentColor
                }

                StyledText {
                    text: navDelegate.modelData.label
                    color: navDelegate.contentColor
                    elide: Text.ElideRight

                    Layout.fillWidth: true
                }
            }
        }
    }
}
