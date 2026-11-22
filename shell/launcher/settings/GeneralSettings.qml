pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets

SettingsBacker {
    icon: "adjustlevels"

    summary: "Shell surfaces, features and developer tools"
    label: "General"

    content: Item {
        ColumnLayout {
            spacing: 16

            anchors {
                fill: parent
                margins: ShellSettings.tokens.padPanel
            }

            SettingsSection {
                title: "Shell"

                SettingsCard {
                    title: "Bar"
                    subtitle: `Top panel, ${ShellSettings.sizing.barHeight} px`
                    icon: "window"

                    controls: ToggleSwitch {
                        checked: ShellSettings.settings.barEnabled

                        onCheckedChanged: {
                            if (ShellSettings.settings.barEnabled !== checked) {
                                ShellSettings.settings.barEnabled = checked;
                            }
                        }
                    }

                    Layout.fillWidth: true
                }

                SettingsCard {
                    title: "Launcher"
                    subtitle: "Search button in the bar"
                    icon: "view-grid"

                    controls: ToggleSwitch {
                        checked: ShellSettings.settings.searchEnabled

                        onCheckedChanged: {
                            if (ShellSettings.settings.searchEnabled !== checked) {
                                ShellSettings.settings.searchEnabled = checked;
                            }
                        }
                    }

                    Layout.fillWidth: true
                }

                SettingsCard {
                    title: "Control Center"
                    subtitle: "Power actions and quick toggles"
                    icon: "notification-inactive"

                    controls: ToggleSwitch {
                        checked: ShellSettings.settings.controlCenterEnabled

                        onCheckedChanged: {
                            if (ShellSettings.settings.controlCenterEnabled !== checked) {
                                ShellSettings.settings.controlCenterEnabled = checked;
                            }
                        }
                    }

                    Layout.fillWidth: true
                }

                Layout.fillWidth: true
            }

            SettingsSection {
                title: "Features"

                SettingsCard {
                    title: "Bluetooth"
                    subtitle: "Tray item and popup"
                    icon: "bluetooth-active"

                    controls: ToggleSwitch {
                        checked: ShellSettings.settings.bluetoothEnabled

                        onCheckedChanged: {
                            if (ShellSettings.settings.bluetoothEnabled !== checked) {
                                ShellSettings.settings.bluetoothEnabled = checked;
                            }
                        }
                    }

                    Layout.fillWidth: true
                }

                SettingsCard {
                    title: "Compass"
                    subtitle: "Mesh VPN tray item"
                    icon: "compass"

                    controls: ToggleSwitch {
                        checked: ShellSettings.settings.compassEnabled

                        onCheckedChanged: {
                            if (ShellSettings.settings.compassEnabled !== checked) {
                                ShellSettings.settings.compassEnabled = checked;
                            }
                        }
                    }

                    Layout.fillWidth: true
                }

                SettingsCard {
                    title: "Screen Recording"
                    subtitle: "gpu-screen-recorder"
                    icon: "simplescreenrecorder-panel"

                    controls: ToggleSwitch {
                        checked: ShellSettings.settings.gsrEnabled

                        onCheckedChanged: {
                            if (ShellSettings.settings.gsrEnabled !== checked) {
                                ShellSettings.settings.gsrEnabled = checked;
                            }
                        }
                    }

                    Layout.fillWidth: true
                }

                SettingsCard {
                    title: "Calendar"
                    subtitle: "CalDAV accounts"
                    icon: "office-calendar-symbolic"

                    controls: ToggleSwitch {
                        checked: ShellSettings.settings.calendarEnabled

                        onCheckedChanged: {
                            if (ShellSettings.settings.calendarEnabled !== checked) {
                                ShellSettings.settings.calendarEnabled = checked;
                            }
                        }
                    }

                    Layout.fillWidth: true
                }

                SettingsCard {
                    title: "CPU Gauge"
                    subtitle: "Shown in the bar"
                    icon: "cpu-frequency-indicator"

                    controls: ToggleSwitch {
                        checked: ShellSettings.settings.cpuGaugeEnabled

                        onCheckedChanged: {
                            if (ShellSettings.settings.cpuGaugeEnabled !== checked) {
                                ShellSettings.settings.cpuGaugeEnabled = checked;
                            }
                        }
                    }

                    Layout.fillWidth: true
                }

                SettingsCard {
                    title: "Memory Gauge"
                    subtitle: "Shown in the bar"
                    icon: "indicator-sensors-memory"

                    controls: ToggleSwitch {
                        checked: ShellSettings.settings.memoryGaugeEnabled

                        onCheckedChanged: {
                            if (ShellSettings.settings.memoryGaugeEnabled !== checked) {
                                ShellSettings.settings.memoryGaugeEnabled = checked;
                            }
                        }
                    }

                    Layout.fillWidth: true
                }

                Layout.fillWidth: true
            }

            SettingsSection {
                title: "Developer"

                SettingsCard {
                    title: "Debug"
                    subtitle: "Debug page and notification spawner"
                    icon: "tools-report-bug"

                    controls: ToggleSwitch {
                        checked: ShellSettings.settings.debugEnabled

                        onCheckedChanged: {
                            if (ShellSettings.settings.debugEnabled !== checked) {
                                ShellSettings.settings.debugEnabled = checked;
                            }
                        }
                    }

                    Layout.fillWidth: true
                }

                Layout.fillWidth: true
            }

            Item {
                Layout.fillHeight: true
            }
        }
    }
}
