pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets

StyledRectangle {
    id: root

    property string title: ""
    property string text: ""
    property string confirmLabel: "Confirm"
    property bool destructive: false

    signal accepted
    signal rejected

    implicitWidth: 300
    implicitHeight: content.implicitHeight + (2 * ShellSettings.tokens.padPanel)

    ColumnLayout {
        id: content
        spacing: 8

        anchors {
            fill: parent
            margins: ShellSettings.tokens.padPanel
        }

        StyledText {
            text: root.title
            font.pixelSize: ShellSettings.tokens.fontTitle
            font.weight: Font.Medium
            elide: Text.ElideRight

            Layout.fillWidth: true
        }

        StyledText {
            text: root.text
            color: ShellSettings.tokens.textSecondary
            wrapMode: Text.Wrap
            visible: root.text !== ""

            Layout.fillWidth: true
        }

        RowLayout {
            spacing: 6

            Layout.fillWidth: true
            Layout.topMargin: 4
            Layout.preferredHeight: 28

            StyledButton {
                onClicked: root.rejected()

                Layout.fillWidth: true
                Layout.fillHeight: true

                StyledText {
                    text: "Cancel"
                    anchors.centerIn: parent
                }
            }

            StyledButton {
                color: root.destructive ? ShellSettings.tokens.dangerTint : ShellSettings.colors.active.button
                onClicked: root.accepted()

                Layout.fillWidth: true
                Layout.fillHeight: true

                StyledText {
                    text: root.confirmLabel
                    color: root.destructive ? ShellSettings.colors.extra.close : ShellSettings.colors.active.windowText
                    anchors.centerIn: parent
                }
            }
        }
    }
}
