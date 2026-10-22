pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets
import qs.services.gsr

SettingsBacker {
    icon: "simplescreenrecorder-panel"

    enabled: ShellSettings.settings.gsrEnabled

    summary: "gpu-screen-recorder capture and replay"
    label: "Recording"

    content: Item {
        id: menu

        function audioDevices() {
            if (GpuScreenRecord.config.audioInput === "")
                return [];

            return GpuScreenRecord.config.audioInput.split(",").map(device => device.trim()).filter(device => device !== "");
        }

        function hasAudioDevice(device: string): bool {
            return audioDevices().indexOf(device) !== -1;
        }

        function setAudioDeviceEnabled(device: string, enabled: bool): void {
            let devices = audioDevices().filter(entry => entry !== device);

            if (enabled)
                devices.push(device);

            GpuScreenRecord.config.audioInput = devices.join(",");
        }

        Flickable {
            id: scrollView

            clip: true
            contentWidth: width
            contentHeight: settingsContent.implicitHeight
            boundsBehavior: Flickable.StopAtBounds

            anchors {
                fill: parent
                margins: ShellSettings.tokens.padPanel
            }

            ColumnLayout {
                id: settingsContent

                spacing: 16
                width: scrollView.width

                SettingsSection {
                    title: "Capture"

                    SettingsCard {
                        title: "Show Cursor"
                        icon: "edit-select"

                        controls: ToggleSwitch {
                            checked: GpuScreenRecord.config.cursor

                            onCheckedChanged: {
                                if (GpuScreenRecord.config.cursor !== checked) {
                                    GpuScreenRecord.config.cursor = checked;
                                }
                            }
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "Capture"
                        icon: "media-record"

                        controls: StyledDropdown {
                            color: ShellSettings.colors.active.alternateBase
                            width: 120
                            model: [
                                {
                                    label: "Screen",
                                    value: "screen"
                                },
                                {
                                    label: "Portal",
                                    value: "portal"
                                }
                            ]

                            currentValue: GpuScreenRecord.config.window
                            onSelected: value => GpuScreenRecord.config.window = value
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "FPS"
                        icon: "kt-speed-limits"

                        controls: StyledDropdown {
                            color: ShellSettings.colors.active.alternateBase
                            width: 80
                            model: ["30", "60", "120", "144", "165", "240"].map(x => {
                                return {
                                    label: x,
                                    value: x
                                };
                            })

                            currentValue: GpuScreenRecord.config.fps.toString()
                            onSelected: value => GpuScreenRecord.config.fps = parseInt(value)
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "Resolution"
                        icon: "video-display-symbolic"

                        controls: StyledTextInput {
                            text: GpuScreenRecord.config.size
                            width: 120
                            placeholderText: "e.g., 1920x1080"

                            onAccepted: GpuScreenRecord.config.size = text
                        }

                        Layout.fillWidth: true
                    }

                    Layout.fillWidth: true
                }

                SettingsSection {
                    title: "Encoding"

                    SettingsCard {
                        title: "Codec"
                        icon: "preferences-color-symbolic"

                        controls: StyledDropdown {
                            color: ShellSettings.colors.active.alternateBase
                            width: 100
                            model: [
                                {
                                    label: "H.264",
                                    value: "h264"
                                },
                                {
                                    label: "HEVC",
                                    value: "hevc"
                                },
                                {
                                    label: "AV1",
                                    value: "av1"
                                },
                                {
                                    label: "VP8",
                                    value: "vp8"
                                },
                                {
                                    label: "VP9",
                                    value: "vp9"
                                }
                            ]

                            currentValue: GpuScreenRecord.config.codec
                            onSelected: value => GpuScreenRecord.config.codec = value
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "Quality"
                        icon: "tools"

                        controls: StyledDropdown {
                            color: ShellSettings.colors.active.alternateBase
                            width: 100
                            model: [
                                {
                                    label: "Ultra",
                                    value: "ultra"
                                },
                                {
                                    label: "Very High",
                                    value: "very_high"
                                },
                                {
                                    label: "High",
                                    value: "high"
                                },
                                {
                                    label: "Medium",
                                    value: "medium"
                                }
                            ]

                            currentValue: GpuScreenRecord.config.quality
                            onSelected: value => GpuScreenRecord.config.quality = value
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "Container"
                        icon: "package-x-generic-symbolic"

                        controls: StyledDropdown {
                            color: ShellSettings.colors.active.alternateBase
                            width: 80
                            model: [
                                {
                                    label: "MP4",
                                    value: "mp4"
                                },
                                {
                                    label: "MKV",
                                    value: "mkv"
                                },
                                {
                                    label: "FLV",
                                    value: "flv"
                                },
                                {
                                    label: "WebM",
                                    value: "webm"
                                }
                            ]

                            currentValue: GpuScreenRecord.config.containerFormat
                            onSelected: value => GpuScreenRecord.config.containerFormat = value
                        }

                        Layout.fillWidth: true
                    }

                    Layout.fillWidth: true
                }

                SettingsSection {
                    title: "Replay"

                    SettingsCard {
                        title: "Buffer Size"
                        icon: "edit-undo-history"

                        controls: StyledDropdown {
                            color: ShellSettings.colors.active.alternateBase
                            width: 100
                            model: [
                                {
                                    label: "Disabled",
                                    value: "0"
                                },
                                {
                                    label: "15 sec",
                                    value: "15"
                                },
                                {
                                    label: "30 sec",
                                    value: "30"
                                },
                                {
                                    label: "60 sec",
                                    value: "60"
                                },
                                {
                                    label: "120 sec",
                                    value: "120"
                                },
                                {
                                    label: "300 sec",
                                    value: "300"
                                }
                            ]

                            currentValue: GpuScreenRecord.config.replayBufferSize.toString()
                            onSelected: value => GpuScreenRecord.config.replayBufferSize = parseInt(value)
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "Storage"
                        icon: "drive-harddisk"

                        controls: StyledDropdown {
                            color: ShellSettings.colors.active.alternateBase
                            width: 80
                            model: [
                                {
                                    label: "RAM",
                                    value: "ram"
                                },
                                {
                                    label: "Disk",
                                    value: "disk"
                                }
                            ]

                            currentValue: GpuScreenRecord.config.replayStorage
                            onSelected: value => GpuScreenRecord.config.replayStorage = value
                        }

                        Layout.fillWidth: true
                    }

                    Layout.fillWidth: true
                }

                SettingsSection {
                    title: "Audio"

                    SettingsCard {
                        title: "Output"
                        icon: "audio-volume-high"

                        controls: RowLayout {
                            implicitWidth: 80
                            implicitHeight: 28

                            Item {
                                Layout.fillWidth: true
                            }

                            ToggleSwitch {
                                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

                                checked: menu.hasAudioDevice("default_output")

                                onCheckedChanged: {
                                    if (menu.hasAudioDevice("default_output") !== checked) {
                                        menu.setAudioDeviceEnabled("default_output", checked);
                                    }
                                }
                            }
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "Input"
                        icon: "audio-input-microphone"

                        controls: RowLayout {
                            implicitWidth: 80
                            implicitHeight: 28

                            Item {
                                Layout.fillWidth: true
                            }

                            ToggleSwitch {
                                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

                                checked: menu.hasAudioDevice("default_input")

                                onCheckedChanged: {
                                    if (menu.hasAudioDevice("default_input") !== checked) {
                                        menu.setAudioDeviceEnabled("default_input", checked);
                                    }
                                }
                            }
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "Audio Codec"
                        icon: "audio-x-generic-symbolic"

                        controls: StyledDropdown {
                            color: ShellSettings.colors.active.alternateBase
                            width: 80
                            model: [
                                {
                                    label: "Opus",
                                    value: "opus"
                                },
                                {
                                    label: "AAC",
                                    value: "aac"
                                },
                                {
                                    label: "FLAC",
                                    value: "flac"
                                }
                            ]

                            currentValue: GpuScreenRecord.config.audioCodec
                            onSelected: value => GpuScreenRecord.config.audioCodec = value
                        }

                        Layout.fillWidth: true
                    }

                    Layout.fillWidth: true
                }
            }
        }
    }
}
