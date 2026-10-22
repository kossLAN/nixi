pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets

ColumnLayout {
    id: root

    required property var picker

    property var shortcuts: [
        {
            name: "Home",
            icon: "user-home-symbolic",
            path: `file://${root.picker.homePath}`
        },
        {
            name: "Documents",
            icon: "folder-documents-symbolic",
            path: `file://${root.picker.homePath}/Documents`
        },
        {
            name: "Downloads",
            icon: "folder-download-symbolic",
            path: `file://${root.picker.homePath}/Downloads`
        },
        {
            name: "Pictures",
            icon: "folder-pictures-symbolic",
            path: `file://${root.picker.homePath}/Pictures`
        },
        {
            name: "Videos",
            icon: "folder-videos-symbolic",
            path: `file://${root.picker.homePath}/Videos`
        },
        {
            name: "Desktop",
            icon: "user-desktop-symbolic",
            path: `file://${root.picker.homePath}/Desktop`
        },
    ]

    spacing: 1

    Repeater {
        model: root.shortcuts

        Rectangle {
            id: shortcutItem

            required property var modelData
            required property int index

            Layout.fillWidth: true
            Layout.preferredHeight: 28
            radius: 6

            readonly property bool current: root.picker.currentFolder.toString() === shortcutItem.modelData.path

            color: {
                if (shortcutItem.current)
                    return ShellSettings.colors.inactive.highlight;

                if (shortcutMouse.containsMouse)
                    return ShellSettings.colors.active.highlight;

                return "transparent";
            }

            readonly property color contentColor: {
                if (shortcutItem.current)
                    return ShellSettings.colors.inactive.highlightedText;

                if (shortcutMouse.containsMouse)
                    return ShellSettings.colors.active.highlightedText;

                return ShellSettings.colors.active.windowText;
            }

            MouseArea {
                id: shortcutMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picker._navigateTo(shortcutItem.modelData.path)
            }

            RowLayout {
                spacing: 4

                anchors {
                    fill: parent
                    leftMargin: 6
                    rightMargin: 4
                }

                StyledIcon {
                    icon: shortcutItem.modelData.icon
                    color: shortcutItem.contentColor
                    implicitSize: 20
                }

                StyledText {
                    text: shortcutItem.modelData.name
                    textColor: shortcutItem.contentColor
                    font.pixelSize: 13
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
        }
    }

    Item {
        Layout.fillHeight: true
    }
}
