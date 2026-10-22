pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import Qt5Compat.GraphicalEffects
import Quickshell.Widgets

import qs
import qs.widgets
import qs.services.mpris

Item {
    id: root
    required property LockState state
    required property string wallpaper
    required property string screenName

    property bool promptVisible: false
    readonly property bool showingPrompt: root.promptVisible && Window.active
    readonly property bool isActiveScreen: root.state.activeScreen === root.screenName

    focus: true

    function showPrompt(initial: string): void {
        root.promptVisible = true;
        passwordBox.forceActiveFocus();
        if (initial)
            passwordBox.text = initial;
    }

    function hidePrompt(): void {
        if (!root.promptVisible || root.state.unlockInProgress)
            return;

        root.promptVisible = false;
        passwordBox.text = "";
        root.forceActiveFocus();
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            root.hidePrompt();
            event.accepted = true;
        } else if (!root.showingPrompt) {
            const printable = event.text.length > 0 && event.text.charCodeAt(0) >= 0x20 && event.text !== "\x7f";
            root.showPrompt(printable ? event.text : "");
            event.accepted = true;
        }
    }

    Window.onActiveChanged: {
        if (!Window.active)
            root.hidePrompt();
        else if (root.state.activeScreen === "")
            root.state.activeScreen = root.screenName;
    }

    HoverHandler {
        onHoveredChanged: {
            if (hovered)
                root.state.activeScreen = root.screenName;
        }
    }

    Timer {
        id: idleTimer
        interval: 60000
        running: root.showingPrompt
        onTriggered: root.hidePrompt()
    }

    Item {
        anchors.fill: parent

        Image {
            id: bgImage
            source: root.wallpaper
            fillMode: Image.PreserveAspectCrop
            anchors.fill: parent
            visible: false
        }

        FastBlur {
            anchors.fill: bgImage
            source: bgImage
            radius: 80
            transparentBorder: false
        }

        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: root.showingPrompt ? 0.45 : 0.3

            Behavior on opacity {
                NumberAnimation {
                    duration: 300
                    easing.type: Easing.OutCubic
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "transparent"

            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: Qt.rgba(0, 0, 0, 0.2)
                }
                GradientStop {
                    position: 0.5
                    color: Qt.rgba(0, 0, 0, 0.1)
                }
                GradientStop {
                    position: 1.0
                    color: Qt.rgba(0, 0, 0, 0.4)
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: !root.showingPrompt
        onClicked: root.showPrompt("")
    }

    Item {
        id: clockView
        anchors.fill: parent
        opacity: !root.showingPrompt && root.isActiveScreen ? 1 : 0
        visible: opacity > 0
        enabled: !root.showingPrompt && root.isActiveScreen

        Behavior on opacity {
            NumberAnimation {
                duration: 350
                easing.type: Easing.OutCubic
            }
        }

        transform: Translate {
            y: root.showingPrompt ? -80 : 0

            Behavior on y {
                NumberAnimation {
                    duration: 350
                    easing.type: Easing.OutCubic
                }
            }
        }

        ColumnLayout {
            id: clockColumn
            spacing: 4

            anchors {
                centerIn: parent
                verticalCenterOffset: -60
            }

            Text {
                id: clock
                horizontalAlignment: Text.AlignHCenter
                renderType: Text.NativeRendering
                font.pointSize: 72
                color: "white"
                text: {
                    const now = this.date;
                    let hours = now.getHours();
                    const minutes = now.getMinutes().toString().padStart(2, '0');
                    hours = hours % 12;
                    hours = hours ? hours : 12;
                    return `${hours}:${minutes}`;
                }

                property var date: new Date()
                Layout.alignment: Qt.AlignHCenter

                Timer {
                    running: true
                    repeat: true
                    interval: 1000
                    onTriggered: clock.date = new Date()
                }

                layer.enabled: true
                layer.effect: DropShadow {
                    horizontalOffset: 0
                    verticalOffset: 0
                    radius: 20
                    samples: 41
                    color: Qt.rgba(1, 1, 1, 0.3)
                }
            }
        }

        // Floating MPRIS player card
        Item {
            id: mprisContainer
            visible: Mpris.trackedPlayer !== null
            width: 344
            height: mprisContent.implicitHeight + 24

            anchors {
                top: clockColumn.bottom
                topMargin: 32
                horizontalCenter: parent.horizontalCenter
            }

            RectangularShadow {
                anchors.fill: mprisCard
                radius: mprisCard.radius
                blur: 16
                spread: 2
                offset: Qt.vector2d(0, 4)
                color: Qt.rgba(0, 0, 0, 0.5)
            }

            StyledRectangle {
                id: mprisCard
                anchors.fill: parent

                RowLayout {
                    id: mprisContent
                    anchors {
                        fill: parent
                        margins: 12
                    }
                    spacing: 12

                    Item {
                        Layout.preferredWidth: 48
                        Layout.preferredHeight: 48

                        Image {
                            id: miniAlbumArt
                            source: Qt.resolvedUrl(Mpris.trackedPlayer?.trackArtUrl ?? "")
                            fillMode: Image.PreserveAspectCrop
                            anchors.fill: parent

                            sourceSize {
                                width: 96
                                height: 96
                            }

                            layer.enabled: true
                            layer.effect: OpacityMask {
                                maskSource: Rectangle {
                                    width: miniAlbumArt.width
                                    height: miniAlbumArt.height
                                    radius: 6
                                    color: "black"
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        StyledText {
                            text: Mpris.trackedPlayer?.trackTitle || "Unknown"
                            font.pixelSize: ShellSettings.tokens.fontBody
                            font.bold: true
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                            Layout.maximumWidth: 160
                        }

                        StyledText {
                            text: Mpris.trackedPlayer?.trackArtist || "Unknown"
                            font.pixelSize: ShellSettings.tokens.fontLabel
                            opacity: 0.6
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                            Layout.maximumWidth: 160
                        }
                    }

                    RowLayout {
                        spacing: 8
                        Layout.alignment: Qt.AlignVCenter

                        IconButton {
                            iconColor: ShellSettings.colors.active.windowText
                            hoverColor: ShellSettings.colors.active.accent
                            icon: "media-skip-backward"
                            implicitSize: 18
                            iconSize: 20
                            opacity: Mpris.trackedPlayer?.canGoPrevious ? 1.0 : 0.4
                            onClicked: {
                                if (Mpris.trackedPlayer?.canGoPrevious)
                                    Mpris.trackedPlayer.previous();
                            }
                        }

                        IconButton {
                            iconColor: ShellSettings.colors.active.windowText
                            hoverColor: ShellSettings.colors.active.accent
                            icon: Mpris.trackedPlayer?.isPlaying ? "media-playback-pause" : "media-playback-start"
                            implicitSize: 22
                            iconSize: 17
                            opacity: Mpris.trackedPlayer?.canTogglePlaying ? 1.0 : 0.4
                            onClicked: {
                                if (Mpris.trackedPlayer?.canTogglePlaying)
                                    Mpris.trackedPlayer.togglePlaying();
                            }
                        }

                        IconButton {
                            iconColor: ShellSettings.colors.active.windowText
                            hoverColor: ShellSettings.colors.active.accent
                            icon: "media-skip-forward"
                            implicitSize: 18
                            iconSize: 20
                            opacity: Mpris.trackedPlayer?.canGoNext ? 1.0 : 0.4
                            onClicked: {
                                if (Mpris.trackedPlayer?.canGoNext)
                                    Mpris.trackedPlayer.next();
                            }
                        }
                    }
                }
            }
        }
    }

    ColumnLayout {
        id: promptView
        anchors.centerIn: parent
        spacing: 2
        opacity: root.showingPrompt ? 1 : 0
        visible: opacity > 0
        enabled: root.showingPrompt

        Behavior on opacity {
            NumberAnimation {
                duration: 350
                easing.type: Easing.OutCubic
            }
        }

        transform: Translate {
            y: root.showingPrompt ? 0 : 80

            Behavior on y {
                NumberAnimation {
                    duration: 350
                    easing.type: Easing.OutCubic
                }
            }
        }

        ClippingRectangle {
            id: profileImage
            Layout.preferredWidth: 96
            Layout.preferredHeight: 96
            Layout.alignment: Qt.AlignHCenter

            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: profileImage.width
                    height: profileImage.height
                    radius: width / 2
                    color: "black"
                }
            }

            Image {
                source: "root:resources/general/pfp.jpg"
                anchors.fill: parent
            }
        }

        Item {
            id: field
            Layout.preferredWidth: 320
            Layout.preferredHeight: 38
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 18
            scale: passwordBox.activeFocus ? 1.02 : 1.0

            Behavior on scale {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }

            transform: Translate {
                id: shakeTransform
                x: 0
            }

            RectangularShadow {
                anchors.fill: fieldBackground
                radius: fieldBackground.radius
                blur: 16
                spread: 2
                offset: Qt.vector2d(0, 4)
                color: Qt.rgba(0, 0, 0, 0.5)
            }

            StyledRectangle {
                id: fieldBackground
                anchors.fill: parent
                radius: ShellSettings.tokens.radiusControl
                color: ShellSettings.colors.active.base

                TextInput {
                    id: passwordBox
                    anchors {
                        fill: parent
                        leftMargin: 12
                        rightMargin: 12
                    }
                    verticalAlignment: Text.AlignVCenter
                    color: ShellSettings.colors.active.text
                    echoMode: TextInput.Password
                    inputMethodHints: Qt.ImhSensitiveData
                    font.pointSize: 11
                    clip: true
                    enabled: !root.state.unlockInProgress

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: "Password"
                        color: ShellSettings.colors.active.placeholderText
                        font.pointSize: 11
                        visible: passwordBox.text.length === 0
                        renderType: Text.NativeRendering
                    }

                    onTextChanged: {
                        root.state.currentText = text;
                        if (idleTimer.running)
                            idleTimer.restart();
                    }
                    onAccepted: root.state.tryUnlock()

                    Connections {
                        target: root.state

                        function onCurrentTextChanged() {
                            if (!shakeAnimation.running) {
                                passwordBox.text = root.state.currentText;
                            }
                        }

                        function onShowFailureChanged() {
                            if (root.state.showFailure && !shakeAnimation.running) {
                                shakeAnimation.start();
                            }
                        }
                    }
                }
            }

            SequentialAnimation {
                id: shakeAnimation

                NumberAnimation {
                    target: shakeTransform
                    property: "x"
                    to: -8
                    duration: 50
                    easing.type: Easing.OutQuad
                }
                NumberAnimation {
                    target: shakeTransform
                    property: "x"
                    to: 8
                    duration: 100
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: shakeTransform
                    property: "x"
                    to: -6
                    duration: 80
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: shakeTransform
                    property: "x"
                    to: 6
                    duration: 80
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: shakeTransform
                    property: "x"
                    to: -3
                    duration: 60
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: shakeTransform
                    property: "x"
                    to: 0
                    duration: 50
                    easing.type: Easing.OutQuad
                }

                onFinished: {
                    passwordBox.text = "";
                }
            }
        }
    }

    // testing button
    Button {
        visible: ShellSettings.settings.debugEnabled
        text: "Emergency Unlock"
        onClicked: root.state.unlocked()

        anchors {
            right: parent.right
            bottom: parent.bottom
            margins: 20
        }
    }
}
