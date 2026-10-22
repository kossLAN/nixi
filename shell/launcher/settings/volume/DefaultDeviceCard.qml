pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs
import qs.widgets
import qs.launcher.settings

FloatingCard {
    id: root

    required property string title
    required property string icon
    required property string mutedIcon
    required property PwNode node

    Layout.fillWidth: true

    PwNodePeakMonitor {
        id: peakMonitor
        node: root.node
    }

    RowLayout {
        spacing: 10
        Layout.fillWidth: true

        StyledIcon {
            icon: root.icon
            implicitSize: 22
        }

        ColumnLayout {
            spacing: 1
            Layout.fillWidth: true

            StyledText {
                text: root.title
                font.pixelSize: ShellSettings.tokens.fontTitle
                font.weight: Font.Medium
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            StyledText {
                text: root.node ? (root.node.nickname || root.node.description) : "No device"
                color: ShellSettings.tokens.textSecondary
                font.pixelSize: ShellSettings.tokens.fontBody
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        StyledMouseArea {
            enabled: root.node?.audio !== null
            Layout.preferredWidth: 24
            Layout.preferredHeight: 24

            onClicked: {
                if (root.node?.audio) {
                    root.node.audio.muted = !root.node.audio.muted;
                }
            }

            StyledIcon {
                anchors.centerIn: parent
                icon: {
                    if (root.node?.audio?.muted) {
                        return root.mutedIcon;
                    } else if (root.node?.audio && root.node.audio.volume > 0.66) {
                        return "audio-volume-high";
                    } else if (root.node?.audio && root.node.audio.volume > 0.33) {
                        return "audio-volume-medium";
                    } else {
                        return "audio-volume-low";
                    }
                }
            }
        }
    }

    VolumeSlider {
        implicitHeight: 6
        handleHeight: 12
        peak: peakMonitor.peak
        value: root.node?.audio?.volume ?? 0

        Layout.fillWidth: true
        Layout.topMargin: 4
        Layout.leftMargin: 6
        Layout.rightMargin: 6

        onValueChanged: {
            if (!root.node || !root.node.audio || !root.node.ready)
                return;
            root.node.audio.volume = value;
        }
    }
}
