pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

import qs
import qs.widgets
import qs.services.gsr

import qs.bar.tray

TrayBacker {
    id: root

    trayId: "gsr"
    iconSource: Quickshell.iconPath("media-record")

    button: StyledMouseArea {
        onClicked: root.clicked()

        GsrIcon {
            running: GpuScreenRecord.isRunning

            anchors {
                fill: parent
                margins: 5
            }
        }
    }

    menu: PopupContent {
        implicitWidth: 280

        TopBar {
            enabled: !GpuScreenRecord.isRunning
            opacity: enabled ? 1 : 0.5
            color: ShellSettings.colors.active.base
            currentIndex: GpuScreenRecord.isReplayMode ? 1 : 0
            model: [
                {
                    icon: "simplescreenrecorder-panel",
                    label: "Record"
                },
                {
                    icon: "media-playlist-repeat",
                    label: "Replay"
                }
            ]

            onActivated: index => {
                if (index === 0)
                    GpuScreenRecord.config.replayBufferSize = 0;
                else if (!GpuScreenRecord.isReplayMode)
                    GpuScreenRecord.config.replayBufferSize = 30;
            }

            Layout.fillWidth: true
            Layout.preferredHeight: 36
        }

        RowLayout {
            spacing: 4

            Layout.fillWidth: true
            Layout.preferredHeight: 28

            StyledMouseArea {
                visible: GpuScreenRecord.isRunning && GpuScreenRecord.isReplayMode
                color: ShellSettings.tokens.hover
                hoverColor: ShellSettings.colors.active.light
                onClicked: GpuScreenRecord.saveReplay()

                Layout.fillWidth: true
                Layout.fillHeight: true

                RowLayout {
                    spacing: 6
                    anchors.centerIn: parent

                    StyledIcon {
                        icon: "document-save"
                        implicitSize: ShellSettings.tokens.iconSmall
                    }

                    StyledText {
                        text: `Save Last ${GpuScreenRecord.config.replayBufferSize}s`
                    }
                }
            }

            StyledMouseArea {
                color: GpuScreenRecord.isRunning ? ShellSettings.tokens.dangerTint : ShellSettings.tokens.hover
                hoverColor: GpuScreenRecord.isRunning ? Qt.alpha(ShellSettings.colors.extra.close, 0.24) : ShellSettings.colors.active.light
                onClicked: GpuScreenRecord.toggle()

                Layout.fillWidth: true
                Layout.fillHeight: true

                RowLayout {
                    spacing: 6
                    anchors.centerIn: parent

                    StyledIcon {
                        icon: GpuScreenRecord.isRunning ? "media-playback-stop" : "media-record"
                        color: ShellSettings.colors.extra.close
                        implicitSize: ShellSettings.tokens.iconSmall
                    }

                    StyledText {
                        text: {
                            if (GpuScreenRecord.isRunning)
                                return GpuScreenRecord.isReplayMode ? "Stop" : "Stop Recording";

                            return GpuScreenRecord.isReplayMode ? "Start Replay Buffer" : "Start Recording";
                        }
                        color: GpuScreenRecord.isRunning ? ShellSettings.colors.extra.close : ShellSettings.colors.active.windowText
                    }
                }
            }
        }
    }
}
