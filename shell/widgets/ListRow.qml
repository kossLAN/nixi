import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs

Item {
    id: root

    default property alias control: controlRow.data
    property string icon
    property string iconSource
    property color iconColor: ShellSettings.colors.active.windowText
    property string title
    property string subtitle
    property bool active: false
    property bool hoverable: false
    property real horizontalPadding: ShellSettings.tokens.padRow
    property real iconSlot: ShellSettings.tokens.iconSlot

    implicitWidth: row.implicitWidth + (2 * root.horizontalPadding)
    implicitHeight: ShellSettings.tokens.rowList

    HoverHandler {
        id: hoverHandler
        enabled: root.hoverable
    }

    Rectangle {
        anchors.fill: parent
        radius: ShellSettings.tokens.radiusControl
        color: root.active || hoverHandler.hovered ? ShellSettings.colors.active.light : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }
    }

    RowLayout {
        id: row
        spacing: 10

        anchors {
            fill: parent
            leftMargin: root.horizontalPadding
            rightMargin: root.horizontalPadding
        }

        Item {
            implicitWidth: root.iconSlot
            implicitHeight: root.iconSlot
            visible: root.icon !== "" || root.iconSource !== ""

            Layout.alignment: Qt.AlignVCenter

            StyledIcon {
                icon: root.icon
                color: root.iconColor
                implicitSize: ShellSettings.tokens.iconRow
                visible: root.icon !== ""
                anchors.centerIn: parent
            }

            IconImage {
                source: root.iconSource
                implicitSize: ShellSettings.tokens.iconRow
                visible: root.iconSource !== ""
                anchors.centerIn: parent
            }
        }

        ColumnLayout {
            spacing: 0

            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter

            StyledText {
                text: root.title
                elide: Text.ElideRight

                Layout.fillWidth: true
            }

            StyledText {
                text: root.subtitle
                color: ShellSettings.tokens.textSecondary
                elide: Text.ElideRight
                visible: root.subtitle !== ""

                Layout.fillWidth: true
            }
        }

        RowLayout {
            id: controlRow
            spacing: 4

            Layout.alignment: Qt.AlignVCenter
        }
    }
}
