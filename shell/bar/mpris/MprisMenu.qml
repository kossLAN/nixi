pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

import qs
import qs.bar
import qs.widgets
import qs.services.mpris
import NixiUtils

StyledMouseArea {
    id: root

    required property var bar
    property bool showMenu: false

    readonly property var player: Mpris.trackedPlayer
    readonly property string trackTitle: player?.trackTitle ?? ""
    readonly property bool isPlaying: player?.isPlaying ?? false

    property string displayedTitle
    property bool displayedPlaying

    visible: player !== null
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    implicitWidth: contentRow.implicitWidth + 8
    implicitHeight: contentRow.implicitHeight

    Component.onCompleted: {
        displayedTitle = trackTitle;
        displayedPlaying = isPlaying;
    }

    onTrackTitleChanged: crossfade.restart()
    onIsPlayingChanged: crossfade.restart()

    onClicked: event => {
        if (event.button === Qt.LeftButton)
            showMenu = !showMenu;
        else
            player?.togglePlaying();
    }

    SequentialAnimation {
        id: crossfade

        NumberAnimation {
            target: contentRow
            property: "opacity"
            to: 0
            duration: 100
        }

        ScriptAction {
            script: {
                root.displayedTitle = root.trackTitle;
                root.displayedPlaying = root.isPlaying;
            }
        }

        NumberAnimation {
            target: contentRow
            property: "opacity"
            to: 1
            duration: 100
        }
    }

    RowLayout {
        id: contentRow
        spacing: 5

        anchors {
            fill: parent
            leftMargin: 4
            rightMargin: 4
        }

        StyledIcon {
            source: Quickshell.iconPath(root.displayedPlaying ? "media-pause" : "media-play")
            Layout.preferredWidth: root.height - 2
            Layout.preferredHeight: root.height - 2
            Layout.margins: 1
        }

        StyledText {
            text: root.displayedTitle
            font.pixelSize: ShellSettings.tokens.fontBar
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            Layout.fillWidth: true
        }
    }

    property PopupItem menu: PopupItem {
        id: menu
        owner: root
        popup: root.bar.popup
        show: root.showMenu
        centered: true
        onClosed: root.showMenu = false

        implicitWidth: ShellSettings.tokens.popupWide
        implicitHeight: 150

        readonly property var shownPlayer: Mpris.sortedPlayers[players.currentIndex] ?? null

        CachedImage {
            id: artCache
            source: menu.shownPlayer?.trackArtUrl ?? ""
        }

        ColorQuantizer {
            id: colorQuantizer
            source: artCache.ready ? artCache.cachedSource : ""
            depth: 3
            rescaleSize: 64
        }

        ArtPalette {
            id: artPalette
            swatches: colorQuantizer.colors
        }

        AudioSpectrum {
            id: spectrum
            running: root.showMenu && (menu.shownPlayer?.isPlaying ?? false)
            bandCount: 16
        }

        backgroundComponent: ClippingRectangle {
            color: "transparent"
            radius: ShellSettings.tokens.radiusSurface
            contentUnderBorder: true

            ShaderEffect {
                anchors.fill: parent
                fragmentShader: "root:resources/shaders/mpriswave.frag.qsb"

                property color topLeft: artPalette.topLeft
                property color topRight: artPalette.topRight
                property color bottomLeft: artPalette.bottomLeft
                property color bottomRight: artPalette.bottomRight
                property color waveColor: artPalette.vibrant
                readonly property list<real> levels: spectrum.bands
                property vector4d bands0: Qt.vector4d(levels[0], levels[1], levels[2], levels[3])
                property vector4d bands1: Qt.vector4d(levels[4], levels[5], levels[6], levels[7])
                property vector4d bands2: Qt.vector4d(levels[8], levels[9], levels[10], levels[11])
                property vector4d bands3: Qt.vector4d(levels[12], levels[13], levels[14], levels[15])
                property real time: 0

                NumberAnimation on time {
                    from: 0
                    to: 1
                    duration: 12000
                    loops: Animation.Infinite
                    paused: !spectrum.running
                }

                Behavior on topLeft {
                    ColorAnimation {
                        duration: 300
                    }
                }

                Behavior on topRight {
                    ColorAnimation {
                        duration: 300
                    }
                }

                Behavior on bottomLeft {
                    ColorAnimation {
                        duration: 300
                    }
                }

                Behavior on bottomRight {
                    ColorAnimation {
                        duration: 300
                    }
                }

                Behavior on waveColor {
                    ColorAnimation {
                        duration: 300
                    }
                }
            }
        }

        StyledListView {
            id: players
            anchors.fill: parent
            orientation: ListView.Horizontal
            snapMode: ListView.SnapOneItem
            highlightRangeMode: ListView.StrictlyEnforceRange
            clip: false
            model: Mpris.sortedPlayers

            delegate: MprisCard {
                required property var modelData

                player: modelData
                theme: artPalette
                count: players.count
                width: players.width
                height: players.height
            }
        }
    }
}
