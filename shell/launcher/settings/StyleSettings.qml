pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell.Io

import NixiUtils
import qs
import qs.widgets
import qs.services.qtengine

SettingsBacker {
    icon: "preferences-color-symbolic"

    summary: "Qt color scheme, fonts and icons"
    label: "Style"

    content: Item {
        id: menu

        function options(values: var): var {
            return values.map(value => {
                return {
                    label: value,
                    value: value
                };
            });
        }

        readonly property var fontSizes: [8, 9, 10, 11, 12, 13, 14].map(size => {
            return {
                label: `${size} pt`,
                value: size.toString()
            };
        })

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
                    title: "Color Scheme"
                    contentMargin: 4

                    GridLayout {
                        columns: 3
                        columnSpacing: 0
                        rowSpacing: 0

                        Layout.fillWidth: true

                        Repeater {
                            model: FolderListModel {
                                folder: `file://${QtEngine.presetsDir}`
                                nameFilters: ["*.colors"]
                                showDirs: false
                            }

                            delegate: StyledMouseArea {
                                id: preset

                                required property string fileName
                                required property string filePath

                                readonly property var scheme: QtEngine.parseColorScheme(schemeFile.text())
                                readonly property bool current: QtEngine.theme.colorScheme === QtEngine.presetPath(preset.fileName)

                                implicitHeight: ShellSettings.tokens.rowList

                                Layout.fillWidth: true
                                Layout.preferredWidth: 1

                                onClicked: QtEngine.theme.colorScheme = QtEngine.presetPath(preset.fileName)

                                FileView {
                                    id: schemeFile
                                    path: preset.filePath
                                }

                                Rectangle {
                                    color: preset.scheme.window
                                    radius: ShellSettings.tokens.radiusControl
                                    border.width: preset.current ? 2 : 1
                                    border.color: preset.current ? preset.scheme.selection : Qt.alpha(preset.scheme.text, 0.12)

                                    anchors {
                                        fill: parent
                                        margins: 3
                                    }

                                    RowLayout {
                                        spacing: 8

                                        anchors {
                                            fill: parent
                                            leftMargin: 10
                                            rightMargin: 10
                                        }

                                        StyledText {
                                            text: preset.scheme.name || preset.fileName.replace(/\.colors$/, "")
                                            textColor: preset.scheme.text
                                            font.weight: Font.Medium
                                            elide: Text.ElideRight

                                            Layout.fillWidth: true
                                        }

                                        RowLayout {
                                            spacing: 3

                                            Repeater {
                                                model: [preset.scheme.selection, preset.scheme.link, preset.scheme.visited]

                                                delegate: Rectangle {
                                                    required property color modelData

                                                    color: modelData
                                                    radius: height / 2
                                                    implicitWidth: 8
                                                    implicitHeight: 8
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                SettingsSection {
                    title: "Appearance"

                    SettingsCard {
                        title: "Widget Style"
                        icon: "window"

                        controls: StyledDropdown {
                            color: ShellSettings.colors.active.alternateBase
                            width: 140
                            model: menu.options(ThemeUtils.widgetStyles())

                            currentValue: QtEngine.theme.style
                            onSelected: value => QtEngine.theme.style = value
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "Quick Style"
                        icon: "tool-roundedrect-symbolic"

                        controls: StyledDropdown {
                            color: ShellSettings.colors.active.alternateBase
                            width: 140
                            model: menu.options(ThemeUtils.quickStyles())

                            currentValue: QtEngine.theme.quickStyle
                            onSelected: value => QtEngine.theme.quickStyle = value
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "Icon Theme"
                        icon: "shapes"

                        controls: StyledDropdown {
                            color: ShellSettings.colors.active.alternateBase
                            width: 140
                            model: menu.options(ThemeUtils.iconThemes())

                            currentValue: QtEngine.theme.iconTheme
                            onSelected: value => QtEngine.theme.iconTheme = value
                        }

                        Layout.fillWidth: true
                    }

                    Layout.fillWidth: true
                }

                SettingsSection {
                    title: "Fonts"

                    SettingsCard {
                        title: "Interface"
                        icon: "text-x-generic-symbolic"

                        controls: RowLayout {
                            spacing: 6

                            StyledTextInput {
                                text: QtEngine.theme.font.family
                                placeholderText: "Font family"

                                Layout.preferredWidth: 160

                                onAccepted: QtEngine.theme.font.family = text
                            }

                            StyledDropdown {
                                color: ShellSettings.colors.active.alternateBase
                                model: menu.fontSizes

                                Layout.preferredWidth: 80

                                currentValue: QtEngine.theme.font.size.toString()
                                onSelected: value => QtEngine.theme.font.size = parseInt(value)
                            }
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "Monospace"
                        icon: "input-keyboard"

                        controls: RowLayout {
                            spacing: 6

                            StyledTextInput {
                                text: QtEngine.theme.fontFixed.family
                                placeholderText: "Font family"

                                Layout.preferredWidth: 160

                                onAccepted: QtEngine.theme.fontFixed.family = text
                            }

                            StyledDropdown {
                                color: ShellSettings.colors.active.alternateBase
                                model: menu.fontSizes

                                Layout.preferredWidth: 80

                                currentValue: QtEngine.theme.fontFixed.size.toString()
                                onSelected: value => QtEngine.theme.fontFixed.size = parseInt(value)
                            }
                        }

                        Layout.fillWidth: true
                    }

                    Layout.fillWidth: true
                }

                SettingsSection {
                    title: "Behavior"

                    SettingsCard {
                        title: "Single-Click Activate"
                        subtitle: "Open files and folders with one click"
                        icon: "input-mouse"

                        controls: ToggleSwitch {
                            checked: QtEngine.misc.singleClickActivate

                            onCheckedChanged: {
                                if (QtEngine.misc.singleClickActivate !== checked) {
                                    QtEngine.misc.singleClickActivate = checked;
                                }
                            }
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "Menu Icons"
                        icon: "view-grid"

                        controls: ToggleSwitch {
                            checked: QtEngine.misc.menusHaveIcons

                            onCheckedChanged: {
                                if (QtEngine.misc.menusHaveIcons !== checked) {
                                    QtEngine.misc.menusHaveIcons = checked;
                                }
                            }
                        }

                        Layout.fillWidth: true
                    }

                    SettingsCard {
                        title: "Context Menu Shortcuts"
                        icon: "link"

                        controls: ToggleSwitch {
                            checked: QtEngine.misc.shortcutsForContextMenus

                            onCheckedChanged: {
                                if (QtEngine.misc.shortcutsForContextMenus !== checked) {
                                    QtEngine.misc.shortcutsForContextMenus = checked;
                                }
                            }
                        }

                        Layout.fillWidth: true
                    }

                    Layout.fillWidth: true
                }
            }
        }
    }
}
