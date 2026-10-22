pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

import qs
import qs.bar
import qs.widgets
import qs.notifications

StyledRectangle {
    id: root
    color: ShellSettings.colors.active.base

    required property NotificationBacker backer
    required property PopupItem menu

    property alias contentOpacity: wrapper.opacity

    signal closeRequested

    implicitHeight: Math.max(50, wrapper.implicitHeight)

    WrapperItem {
        id: wrapper
        margin: 8

        implicitWidth: parent.width

        RowLayout {
            spacing: 8

            Loader {
                active: root.backer?.icon ?? false
                sourceComponent: root.backer?.icon ?? null
                visible: active

                Layout.alignment: Qt.AlignTop
            }

            ColumnLayout {
                spacing: 2

                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop

                RowLayout {
                    spacing: 8

                    Layout.fillWidth: true

                    // Summary (title) text
                    Text {
                        id: summaryText
                        text: root.backer?.summary ?? ""
                        color: ShellSettings.colors.active.text
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                        maximumLineCount: 1

                        Layout.fillWidth: true
                        Layout.preferredHeight: summaryText.contentHeight
                    }

                    Text {
                        id: timeText
                        text: getTimeAgoText()
                        color: ShellSettings.tokens.textSecondary
                        elide: Text.ElideRight
                        maximumLineCount: 1

                        font {
                            pixelSize: ShellSettings.tokens.fontBody
                            weight: Font.Medium
                        }

                        Timer {
                            running: root.menu.show
                            triggeredOnStart: true
                            interval: 60000
                            repeat: true
                            onTriggered: timeText.text = timeText.getTimeAgoText()
                        }

                        function getTimeAgoText() {
                            const timeTracked = root.backer?.timeTracked;

                            if (timeTracked == undefined)
                                return "";

                            const currentTime = new Date();
                            const diffMs = currentTime - timeTracked;

                            const diffSeconds = Math.floor(diffMs / 1000);
                            const diffMinutes = Math.floor(diffSeconds / 60);
                            const diffHours = Math.floor(diffMinutes / 60);
                            const diffDays = Math.floor(diffHours / 24);

                            if (diffDays > 0)
                                return `${diffDays}d ago`;
                            if (diffHours > 0)
                                return `${diffHours}h ago`;
                            if (diffMinutes > 0)
                                return `${diffMinutes}m ago`;

                            return "now";
                        }

                        Layout.preferredWidth: timeText.contentWidth
                        Layout.preferredHeight: timeText.contentHeight
                    }

                    IconButton {
                        icon: "window-close"
                        implicitSize: 16
                        iconSize: 12
                        color: ShellSettings.colors.active.light
                        hoverColor: ShellSettings.colors.extra.close
                        onClicked: root.closeRequested()
                    }
                }

                Loader {
                    active: root.backer?.body ?? false
                    sourceComponent: root.backer?.body ?? null

                    Layout.fillWidth: true
                }

                // Inline reply (chat notifications)
                Loader {
                    active: root.backer?.inlineReply ?? false
                    sourceComponent: root.backer?.inlineReply ?? null

                    Layout.fillWidth: true
                }
            }
        }
    }
}
