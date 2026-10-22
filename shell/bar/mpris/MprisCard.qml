pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Widgets
import Quickshell.Services.Mpris

import qs
import qs.widgets

RowLayout {
    id: root

    required property MprisPlayer player
    required property ArtPalette theme
    required property int index
    property int count: 1

    spacing: 20

    function formatTime(seconds: real): string {
        const mins = Math.floor(seconds / 60);
        const secs = Math.floor(seconds % 60);
        return `${mins}:${secs.toString().padStart(2, "0")}`;
    }

    component ControlButton: IconButton {
        required property ArtPalette theme

        iconColor: theme.text
        hoverColor: theme.hover
        opacity: enabled ? 1 : 0.4
    }

    Timer {
        running: root.visible && (root.player?.isPlaying ?? false)
        interval: 1000
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    TextMetrics {
        id: timeMetrics
        text: "00:00"
        font.pixelSize: ShellSettings.tokens.fontLabel
    }

    Item {
        Layout.preferredWidth: height
        Layout.fillHeight: true
        Layout.leftMargin: 16
        Layout.topMargin: 16
        Layout.bottomMargin: 16

        RectangularShadow {
            anchors.fill: art
            visible: cover.status === Image.Ready
            radius: art.radius
            blur: 16
            spread: 2
            offset: Qt.vector2d(0, 4)
            color: Qt.rgba(0, 0, 0, 0.5)
        }

        ClippingRectangle {
            id: art
            anchors.fill: parent
            radius: 8
            color: root.theme.hover

            Image {
                id: cover
                anchors.fill: parent
                source: root.player?.trackArtUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(256, 256)
            }
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.rightMargin: 12

        ColumnLayout {
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            StyledText {
                text: root.player?.trackTitle || "Unknown Title"
                textColor: root.theme.text
                font.pixelSize: 15
                font.bold: true
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
                Layout.fillWidth: true
            }

            StyledText {
                text: {
                    const artist = root.player?.trackArtist || "Unknown Artist";
                    const album = root.player?.trackAlbum;
                    return album ? `${artist} - ${album}` : artist;
                }
                textColor: root.theme.subtext
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
                Layout.fillWidth: true
            }

            RowLayout {
                spacing: 8
                Layout.fillWidth: true
                Layout.topMargin: 4

                StyledText {
                    text: root.formatTime(root.player?.position ?? 0)
                    textColor: root.theme.subtext
                    font.pixelSize: ShellSettings.tokens.fontLabel
                    horizontalAlignment: Text.AlignRight
                    Layout.minimumWidth: timeMetrics.advanceWidth
                }

                StyledSlider {
                    from: 0
                    to: root.player?.length ?? 1
                    value: root.player?.position ?? 0
                    enabled: root.player?.canSeek ?? false
                    accentColor: root.theme.accent
                    railColor: root.theme.rail
                    Layout.fillWidth: true
                    onMoved: root.player.position = value
                }

                StyledText {
                    text: root.formatTime(root.player?.length ?? 0)
                    textColor: root.theme.subtext
                    font.pixelSize: ShellSettings.tokens.fontLabel
                    Layout.minimumWidth: timeMetrics.advanceWidth
                }
            }

            RowLayout {
                spacing: 16
                Layout.alignment: Qt.AlignHCenter

                ControlButton {
                    theme: root.theme
                    icon: "media-playlist-shuffle"
                    implicitSize: 18
                    iconSize: 18
                    enabled: (root.player?.canControl && root.player?.shuffleSupported) ?? false
                    opacity: !enabled ? 0 : root.player.shuffle ? 1 : 0.4
                    onClicked: root.player.shuffle = !root.player.shuffle
                }

                ControlButton {
                    theme: root.theme
                    icon: "media-skip-backward"
                    implicitSize: 24
                    iconSize: 17
                    enabled: root.player?.canGoPrevious ?? false
                    onClicked: root.player.previous()
                }

                ControlButton {
                    theme: root.theme
                    icon: root.player?.isPlaying ? "media-playback-pause" : "media-playback-start"
                    implicitSize: 26
                    iconSize: 19
                    enabled: root.player?.canTogglePlaying ?? false
                    onClicked: root.player.togglePlaying()
                }

                ControlButton {
                    theme: root.theme
                    icon: "media-skip-forward"
                    implicitSize: 24
                    iconSize: 17
                    enabled: root.player?.canGoNext ?? false
                    onClicked: root.player.next()
                }

                ControlButton {
                    readonly property int loopState: root.player?.loopState ?? MprisLoopState.None

                    theme: root.theme
                    icon: loopState === MprisLoopState.Track ? "media-playlist-repeat-song" : "media-playlist-repeat"
                    implicitSize: 18
                    iconSize: 18
                    enabled: (root.player?.canControl && root.player?.loopSupported) ?? false
                    opacity: !enabled ? 0 : loopState !== MprisLoopState.None ? 1 : 0.4

                    onClicked: {
                        switch (loopState) {
                        case MprisLoopState.None:
                            root.player.loopState = MprisLoopState.Playlist;
                            break;
                        case MprisLoopState.Playlist:
                            root.player.loopState = MprisLoopState.Track;
                            break;
                        default:
                            root.player.loopState = MprisLoopState.None;
                        }
                    }
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 8
            spacing: 6
            visible: root.count > 1

            Repeater {
                model: root.count

                Rectangle {
                    required property int index

                    width: 6
                    height: 6
                    radius: 3
                    color: index === root.index ? root.theme.accent : root.theme.rail
                }
            }
        }
    }
}
