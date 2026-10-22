pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs
import qs.bar
import qs.widgets
import qs.notifications

Item {
    id: root

    required property list<NotificationBacker> backers
    required property PopupItem menu
    property bool expanded: false

    readonly property bool stacked: backers.length > 1
    readonly property bool open: stacked && expanded
    readonly property real spacing: 4
    readonly property real peekHeight: 20
    readonly property real deepPeekHeight: 6
    readonly property real foldedHeight: 32
    readonly property real peekExtent: backers.length > 2 ? peekHeight + deepPeekHeight : stacked ? peekHeight : 0

    property real headHeight: 0
    readonly property real collapsedHeight: headHeight + peekExtent
    readonly property real expandedHeight: column.implicitHeight + spacing + footer.implicitHeight

    property real progress: open ? 1 : 0
    property real slide: 0
    property bool populated: false
    property var dismissing: []

    signal toggleRequested

    function dismiss(delay: int) {
        root.dismissing = [...root.backers];
        exitPause.duration = delay;
        reviveAnimation.stop();
        exitAnimation.restart();
    }

    function discard(backers: var) {
        for (const backer of backers) {
            if (Notifications.notifications.includes(backer))
                backer.discard();
        }
    }

    implicitHeight: collapsedHeight + (expandedHeight - collapsedHeight) * progress

    transform: Translate {
        x: root.slide
    }

    Component.onCompleted: populated = true

    Behavior on progress {
        NumberAnimation {
            duration: 320
            easing.type: Easing.OutQuint
        }
    }

    MouseArea {
        id: stackArea
        anchors.fill: parent
        enabled: root.stacked && !root.open
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggleRequested()
    }

    Column {
        id: column
        width: parent.width

        Repeater {
            model: ScriptModel {
                values: [...root.backers]
            }

            delegate: Item {
                id: slot

                required property NotificationBacker modelData
                required property int index

                readonly property bool head: index === 0
                readonly property int depth: Math.min(index, 2)
                readonly property real fold: head ? 0 : 1 - root.progress
                readonly property real gap: index < root.backers.length - 1 ? root.spacing : 0
                readonly property real peekOffset: depth === 2 ? root.peekHeight + root.deepPeekHeight : root.peekHeight
                property real presence: 1
                property real swipe: 0

                function dismiss() {
                    dismissAnimation.restart();
                }

                width: column.width
                implicitHeight: (card.implicitHeight + gap) * presence
                z: -index

                Component.onCompleted: {
                    if (root.populated)
                        appearAnimation.start();
                }

                Binding {
                    when: slot.head
                    target: root
                    property: "headHeight"
                    value: card.implicitHeight
                    restoreMode: Binding.RestoreNone
                }

                NotificationItem {
                    id: card

                    readonly property real inset: 6 * slot.depth * slot.fold

                    menu: root.menu
                    backer: slot.modelData
                    enabled: slot.head || root.open
                    clip: slot.fold > 0
                    contentOpacity: Math.max(0, 1 - 2 * slot.fold)
                    color: ShellSettings.colors.active.base.darker(1 + 0.1 * slot.depth * slot.fold)
                    border.color: ShellSettings.colors.active.light.darker(1 + 0.12 * slot.depth * slot.fold)

                    x: inset + slot.swipe
                    y: (root.headHeight + slot.peekOffset - root.foldedHeight - slot.y) * slot.fold
                    width: slot.width - 2 * inset
                    height: implicitHeight + (root.foldedHeight - implicitHeight) * slot.fold

                    onCloseRequested: {
                        if (root.open)
                            slot.dismiss();
                        else
                            root.dismiss(0);
                    }
                }

                Row {
                    readonly property color textColor: stackArea.containsMouse ? ShellSettings.colors.active.windowText : ShellSettings.tokens.textSecondary

                    visible: slot.index === 1 && opacity > 0
                    opacity: Math.max(0, 1 - 3 * (1 - slot.fold))
                    height: root.peekHeight
                    spacing: 4

                    anchors {
                        bottom: card.bottom
                        horizontalCenter: card.horizontalCenter
                    }

                    StyledText {
                        text: `${root.backers.length - 1} more`
                        color: parent.textColor
                        font.pixelSize: ShellSettings.tokens.fontLabel
                        font.weight: Font.Medium
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    StyledIcon {
                        icon: "pan-down"
                        implicitSize: 8
                        color: parent.textColor
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                ParallelAnimation {
                    id: appearAnimation

                    NumberAnimation {
                        target: slot
                        property: "presence"
                        from: root.open ? 0 : 1
                        to: 1
                        duration: 250
                        easing.type: Easing.OutCubic
                    }

                    NumberAnimation {
                        target: slot
                        property: "swipe"
                        from: slot.width / 3
                        to: 0
                        duration: 250
                        easing.type: Easing.OutCubic
                    }

                    NumberAnimation {
                        target: slot
                        property: "opacity"
                        from: 0
                        to: 1
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }

                SequentialAnimation {
                    id: dismissAnimation

                    ParallelAnimation {
                        NumberAnimation {
                            target: slot
                            property: "swipe"
                            to: slot.width / 3
                            duration: 180
                            easing.type: Easing.InCubic
                        }

                        NumberAnimation {
                            target: slot
                            property: "opacity"
                            to: 0
                            duration: 180
                            easing.type: Easing.InCubic
                        }
                    }

                    NumberAnimation {
                        target: slot
                        property: "presence"
                        to: 0
                        duration: 200
                        easing.type: Easing.OutCubic
                    }

                    ScriptAction {
                        script: Qt.callLater(() => root.discard([slot.modelData]))
                    }
                }
            }
        }
    }

    StyledMouseArea {
        id: footer

        readonly property color textColor: containsMouse ? ShellSettings.colors.active.windowText : ShellSettings.tokens.textSecondary

        visible: root.progress > 0
        enabled: root.open
        opacity: Math.max(0, 2 * root.progress - 1)
        radius: height / 2
        y: root.collapsedHeight + (column.implicitHeight + root.spacing - root.collapsedHeight) * root.progress
        implicitWidth: footerRow.implicitWidth + 16
        implicitHeight: 22
        anchors.horizontalCenter: parent.horizontalCenter

        onClicked: root.toggleRequested()

        Row {
            id: footerRow
            spacing: 4
            anchors.centerIn: parent

            StyledText {
                text: "Show less"
                color: footer.textColor
                font.pixelSize: ShellSettings.tokens.fontLabel
                font.weight: Font.Medium
                anchors.verticalCenter: parent.verticalCenter
            }

            StyledIcon {
                icon: "pan-down"
                implicitSize: 8
                rotation: 180
                color: footer.textColor
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    SequentialAnimation {
        id: exitAnimation

        PauseAnimation {
            id: exitPause
        }

        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "slide"
                to: root.width / 3
                duration: 200
                easing.type: Easing.InCubic
            }

            NumberAnimation {
                target: root
                property: "opacity"
                to: 0
                duration: 200
                easing.type: Easing.InCubic
            }
        }

        ScriptAction {
            script: Qt.callLater(() => {
                root.discard(root.dismissing);
                root.dismissing = [];

                if (root.backers.length > 0)
                    reviveAnimation.start();
            })
        }
    }

    ParallelAnimation {
        id: reviveAnimation

        NumberAnimation {
            target: root
            property: "slide"
            to: 0
            duration: 250
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: root
            property: "opacity"
            to: 1
            duration: 250
            easing.type: Easing.OutCubic
        }
    }
}
