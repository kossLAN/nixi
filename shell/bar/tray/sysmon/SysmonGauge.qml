pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

import qs
import qs.widgets
import qs.bar.tray

TrayBacker {
    id: root

    property real value: 0
    property string title: ""
    property string detail: ""

    readonly property string percent: `${Math.round(value * 100)}%`
    readonly property color valueColor: value > 0.9 ? ShellSettings.colors.extra.close : ShellSettings.colors.active.windowText
    readonly property real iconSize: ShellSettings.sizing.barHeight - 4

    button: StyledMouseArea {
        implicitWidth: row.implicitWidth + 8
        onClicked: root.clicked()

        Row {
            id: row
            spacing: 3
            anchors.centerIn: parent

            StyledIcon {
                source: root.iconSource
                implicitSize: root.iconSize
                anchors.verticalCenter: parent.verticalCenter
            }

            StyledText {
                id: percentText
                text: root.percent
                color: root.valueColor
                font.pixelSize: ShellSettings.tokens.fontBar
                width: Math.max(metrics.width, implicitWidth)
                horizontalAlignment: Text.AlignHCenter
                anchors.verticalCenter: parent.verticalCenter

                TextMetrics {
                    id: metrics
                    font: percentText.font
                    text: "88%"
                }
            }
        }
    }

    menu: PopupContent {
        implicitWidth: Math.min(ShellSettings.tokens.popupNarrow, header.implicitWidth + 40)

        PopupHeader {
            id: header
            icon: root.icon
            title: root.title
            subtitle: root.detail

            Layout.fillWidth: true

            StyledText {
                text: root.percent
                color: root.valueColor
                font.pixelSize: ShellSettings.tokens.fontTitle
                font.weight: Font.Medium
            }
        }
    }
}
