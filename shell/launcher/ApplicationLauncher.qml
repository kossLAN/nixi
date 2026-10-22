import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import qs
import qs.widgets

LauncherBacker {
    id: root

    signal accepted

    icon: "view-grid"
    switcherParent: switcherParent

    content: WrapperItem {
        id: menu
        margin: 6

        property alias currentIndex: list.currentIndex
        property alias currentItem: list.currentItem
        property var matchesLength: list.model.values.length
        readonly property real delegateHeight: list.delegateHeight

        ColumnLayout {
            spacing: 6

            StyledRectangle {
                id: searchContainer

                color: ShellSettings.colors.active.base
                radius: 8

                Layout.preferredWidth: 525
                Layout.preferredHeight: 35

                RowLayout {
                    id: searchbox
                    anchors.fill: parent
                    anchors.margins: 5
                    spacing: 8

                    Item {
                        clip: true

                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        TextInput {
                            id: search
                            anchors.fill: parent
                            anchors.leftMargin: 4
                            color: ShellSettings.colors.active.text
                            verticalAlignment: TextInput.AlignVCenter
                            focus: true

                            Keys.forwardTo: [list]

                            onTextChanged: list.currentIndex = 0

                            onAccepted: {
                                if (list.currentItem)
                                    list.currentItem.activate();
                            }
                        }
                    }

                    Item {
                        id: switcherParent

                        Layout.preferredHeight: childrenRect.height
                        Layout.preferredWidth: childrenRect.width
                        Layout.alignment: Qt.AlignVCenter
                    }
                }
            }

            StyledListView {
                id: list

                readonly property real delegateHeight: 52
                readonly property int maxVisibleItems: 9

                visible: Layout.preferredHeight > 1
                clip: true
                cacheBuffer: 0 // works around QTBUG-131106

                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(model.values.length, maxVisibleItems) * delegateHeight

                model: ScriptModel {
                    values: {
                        const stxt = search.text.toLowerCase();

                        if (stxt === '')
                            return [];

                        return DesktopEntries.applications.values.map(object => {
                            const ntxt = object.name.toLowerCase();
                            let si = 0;
                            let ni = 0;

                            let matches = [];
                            let startMatch = -1;

                            for (let si = 0; si != stxt.length; ++si) {
                                const sc = stxt[si];

                                while (true) {
                                    // Drop any entries with letters that don't exist in order
                                    if (ni == ntxt.length)
                                        return null;

                                    const nc = ntxt[ni++];

                                    if (nc == sc) {
                                        if (startMatch == -1)
                                            startMatch = ni;
                                        break;
                                    } else {
                                        if (startMatch != -1) {
                                            matches.push({
                                                index: startMatch,
                                                length: ni - startMatch
                                            });

                                            startMatch = -1;
                                        }
                                    }
                                }
                            }

                            if (startMatch != -1) {
                                matches.push({
                                    index: startMatch,
                                    length: ni - startMatch + 1
                                });
                            }

                            return {
                                object: object,
                                matches: matches
                            };
                        }).filter(entry => entry !== null).sort((a, b) => {
                            let ai = 0;
                            let bi = 0;
                            let s = 0;

                            while (ai != a.matches.length && bi != b.matches.length) {
                                const am = a.matches[ai];
                                const bm = b.matches[bi];

                                s = bm.length - am.length;
                                if (s != 0)
                                    return s;

                                s = am.index - bm.index;
                                if (s != 0)
                                    return s;

                                ++ai;
                                ++bi;
                            }

                            s = a.matches.length - b.matches.length;
                            if (s != 0)
                                return s;

                            s = a.object.name.length - b.object.name.length;
                            if (s != 0)
                                return s;

                            return a.object.name.localeCompare(b.object.name);
                        }).map(entry => entry.object);
                    }
                }

                highlight: Rectangle {
                    radius: 6
                    color: ShellSettings.colors.active.accent
                }

                keyNavigationEnabled: true
                keyNavigationWraps: true
                highlightMoveVelocity: -1
                highlightMoveDuration: 100
                preferredHighlightBegin: list.topMargin
                preferredHighlightEnd: list.height - list.bottomMargin
                highlightRangeMode: ListView.ApplyRange
                snapMode: ListView.SnapToItem

                delegate: MouseArea {
                    id: entryMouseArea

                    required property DesktopEntry modelData
                    required property int index

                    implicitHeight: list.delegateHeight
                    implicitWidth: ListView.view.width

                    function activate(): void {
                        modelData.execute();
                        root.accepted();
                    }

                    onClicked: activate()

                    RowLayout {
                        spacing: 10

                        anchors {
                            verticalCenter: parent.verticalCenter
                            left: parent.left
                            right: parent.right
                            leftMargin: 5
                        }

                        IconImage {
                            asynchronous: true
                            implicitSize: 30
                            source: Quickshell.iconPath(entryMouseArea.modelData.icon, "application-x-executable")
                            Layout.alignment: Qt.AlignVCenter
                        }

                        ColumnLayout {
                            spacing: 2
                            Layout.fillWidth: true

                            StyledText {
                                text: entryMouseArea.modelData.name
                                textColor: entryMouseArea.ListView.isCurrentItem ? ShellSettings.colors.active.highlightedText : ShellSettings.colors.active.windowText
                                Layout.fillWidth: true

                                Behavior on color {
                                    ColorAnimation {
                                        duration: list.highlightMoveDuration
                                        easing.type: Easing.InOutQuad
                                    }
                                }
                            }

                            StyledText {
                                visible: entryMouseArea.modelData.comment !== ""
                                text: entryMouseArea.modelData.comment
                                textColor: entryMouseArea.ListView.isCurrentItem ? ShellSettings.colors.active.highlightedText : ShellSettings.colors.active.windowText
                                opacity: 0.7
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                Layout.fillWidth: true

                                Behavior on color {
                                    ColorAnimation {
                                        duration: list.highlightMoveDuration
                                        easing.type: Easing.InOutQuad
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
