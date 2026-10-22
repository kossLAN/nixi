pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Qt.labs.folderlistmodel
import Quickshell.Widgets

import qs
import qs.widgets
import qs.filepicker

SettingsBacker {
    icon: "image-x-generic-symbolic"

    summary: "Background image and wallpaper folder"
    label: "Wallpaper"

    content: Item {
        id: menu

        FilePicker {
            id: folderPicker
            folderMode: true

            onAccepted: ShellSettings.settings.wallpapersPath = selectedFile
        }

        ColumnLayout {
            spacing: 4

            anchors {
                fill: parent
                margins: ShellSettings.tokens.padPanel
            }

            Item {
                Layout.preferredWidth: 160 * 2.3
                Layout.preferredHeight: 90 * 2.3
                Layout.alignment: Qt.AlignCenter
                Layout.topMargin: 40

                RectangularShadow {
                    anchors.fill: preview
                    radius: preview.radius
                    blur: 16
                    spread: 2
                    color: Qt.rgba(0, 0, 0, 0.5)
                }

                ClippingRectangle {
                    id: preview
                    radius: ShellSettings.tokens.radiusSurface
                    anchors.fill: parent

                    Image {
                        source: ShellSettings.settings.wallpaperUrl
                        anchors.fill: parent
                    }
                }
            }

            StyledRectangle {
                color: ShellSettings.colors.active.base
                radius: ShellSettings.tokens.radiusControl
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.topMargin: 40

                GridView {
                    id: wallpaperGrid

                    readonly property int columns: 6

                    clip: true
                    cellWidth: width / columns
                    cellHeight: cellWidth

                    anchors {
                        fill: parent
                        margins: 8
                    }

                    model: FolderListModel {
                        id: builtinFolder
                        folder: ShellSettings.settings.wallpapersPath
                        nameFilters: ["*.jpg", "*.png", "*.jpeg", "*.webp"]
                    }

                    // The footer sits below the last row, so the tile is pulled
                    // back up into that row whenever it has a free cell.
                    footer: Item {
                        id: folderFooter

                        readonly property int column: builtinFolder.count % wallpaperGrid.columns

                        width: wallpaperGrid.width
                        height: folderFooter.column === 0 ? wallpaperGrid.cellHeight : 0

                        StyledMouseArea {
                            id: folderTile

                            x: folderFooter.column * wallpaperGrid.cellWidth + 4
                            y: (folderFooter.column === 0 ? 0 : -wallpaperGrid.cellHeight) + 4
                            width: wallpaperGrid.cellWidth - 8
                            height: wallpaperGrid.cellHeight - 8
                            radius: ShellSettings.tokens.radiusControl / 2

                            onClicked: folderPicker.open()

                            StyledIcon {
                                icon: "folder-symbolic"
                                color: folderTile.containsMouse ? ShellSettings.colors.active.windowText : ShellSettings.tokens.textSecondary
                                anchors.centerIn: parent
                            }
                        }
                    }

                    delegate: MouseArea {
                        id: wallpaper

                        required property string fileName
                        required property url filePath

                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        implicitWidth: wallpaperGrid.cellWidth
                        implicitHeight: wallpaperGrid.cellHeight

                        onClicked: ShellSettings.settings.wallpaperUrl = wallpaper.filePath

                        ClippingRectangle {
                            color: ShellSettings.colors.active.base
                            radius: ShellSettings.tokens.radiusControl / 2

                            anchors {
                                fill: parent
                                margins: 4
                            }

                            Image {
                                source: Qt.resolvedUrl(wallpaper.filePath)
                                fillMode: Image.PreserveAspectCrop
                                smooth: true
                                cache: false
                                asynchronous: true
                                anchors.fill: parent
                            }

                            Rectangle {
                                visible: wallpaper.containsMouse
                                color: ShellSettings.tokens.hover
                                anchors.fill: parent
                            }
                        }
                    }
                }
            }
        }
    }
}
