import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets

StyledMouseArea {
    id: root

    property string icon
    property string label
    property string status

    implicitHeight: 56
    radius: ShellSettings.tokens.radiusSurface
    color: "transparent"
    hoverColor: "transparent"

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.checked ? ShellSettings.colors.active.accent : ShellSettings.colors.active.base

        border {
            width: 1
            color: root.checked ? ShellSettings.colors.active.accent : ShellSettings.colors.active.light
        }

        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }

        Behavior on border.color {
            ColorAnimation {
                duration: 150
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: ShellSettings.tokens.hover
        visible: root.containsMouse
    }

    RowLayout {
        spacing: 8

        anchors {
            fill: parent
            margins: 10
        }

        StyledIcon {
            icon: root.icon
            color: root.checked ? ShellSettings.colors.active.highlightedText : ShellSettings.tokens.textSecondary
            implicitSize: ShellSettings.tokens.iconRow

            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            spacing: 0

            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter

            StyledText {
                text: root.label
                color: root.checked ? ShellSettings.colors.active.highlightedText : ShellSettings.colors.active.windowText
                font.weight: Font.Medium
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignRight

                Layout.fillWidth: true
            }

            StyledText {
                text: root.status
                color: root.checked ? Qt.alpha(ShellSettings.colors.active.highlightedText, 0.8) : ShellSettings.tokens.textSecondary
                font.pixelSize: ShellSettings.tokens.fontLabel
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignRight

                Layout.fillWidth: true
            }
        }
    }
}
