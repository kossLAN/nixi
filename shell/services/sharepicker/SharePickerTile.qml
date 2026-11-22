pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland
import Quickshell.Widgets

import qs
import qs.widgets

StyledMouseArea {
    id: root

    property string title
    property string subtitle
    property string icon
    property string iconSource
    property QtObject captureSource: null
    readonly property bool previewReady: root.captureSource === null || preview.hasContent

    implicitWidth: 160
    implicitHeight: content.implicitHeight + (2 * ShellSettings.tokens.padRow)

    ColumnLayout {
        id: content
        spacing: 4

        anchors {
            fill: parent
            margins: ShellSettings.tokens.padRow
        }

        ClippingRectangle {
            color: ShellSettings.colors.active.base
            radius: ShellSettings.tokens.radiusControl / 2
            border.width: root.checked ? 2 : 1
            border.color: root.checked ? ShellSettings.colors.active.highlight : Qt.alpha(ShellSettings.colors.active.text, 0.12)

            Layout.fillWidth: true
            Layout.preferredHeight: width * 9 / 16

            ScreencopyView {
                id: preview
                captureSource: root.captureSource
                constraintSize: Qt.size(parent.width, parent.height)
                anchors.centerIn: parent
            }

            StyledIcon {
                visible: !preview.hasContent && root.icon !== ""
                icon: root.icon
                implicitSize: 32
                color: ShellSettings.tokens.textSecondary
                anchors.centerIn: parent
            }

            IconImage {
                visible: !preview.hasContent && root.iconSource !== ""
                source: root.iconSource
                implicitSize: 32
                anchors.centerIn: parent
            }
        }

        ListRow {
            icon: root.icon
            iconSource: root.iconSource
            title: root.title
            subtitle: root.subtitle
            horizontalPadding: 0

            Layout.fillWidth: true
        }
    }
}
