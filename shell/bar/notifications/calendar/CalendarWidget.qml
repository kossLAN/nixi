pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets
import qs.services.calendar

StyledRectangle {
    id: root

    color: ShellSettings.colors.active.base

    property int viewYear: new Date().getFullYear()
    property int viewMonth: new Date().getMonth()
    property date selectedDate: new Date()
    property int gridWidth: 266
    readonly property int firstDow: Qt.locale().firstDayOfWeek
    readonly property string selectedKey: Calendar.dayKey(selectedDate)
    readonly property var selectedEvents: Calendar.eventsOn(selectedKey)

    readonly property var cells: {
        const first = new Date(viewYear, viewMonth, 1);
        const offset = ((first.getDay() || 7) - firstDow + 7) % 7;
        const byDay = Calendar.eventsByDay;
        const today = Calendar.todayKey;
        const out = [];

        for (let i = 0; i < 42; i++) {
            const date = new Date(viewYear, viewMonth, 1 - offset + i);
            const key = Calendar.dayKey(date);
            const dots = [];

            for (const event of byDay[key] ?? []) {
                const color = event.color || "";
                if (!dots.includes(color))
                    dots.push(color);
                if (dots.length === 3)
                    break;
            }

            out.push({
                date: date,
                day: date.getDate(),
                key: key,
                inMonth: date.getMonth() === viewMonth,
                isToday: key === today,
                dots: dots
            });
        }

        return out;
    }

    function showMonth(delta) {
        const date = new Date(viewYear, viewMonth + delta, 1);
        viewYear = date.getFullYear();
        viewMonth = date.getMonth();
    }

    function goToday() {
        selectedDate = new Date();
        viewYear = selectedDate.getFullYear();
        viewMonth = selectedDate.getMonth();
    }

    RowLayout {
        spacing: 0
        anchors.fill: parent

        ColumnLayout {
            spacing: 6

            Layout.preferredWidth: root.gridWidth
            Layout.minimumWidth: root.gridWidth
            Layout.maximumWidth: root.gridWidth
            Layout.fillHeight: true
            Layout.margins: ShellSettings.tokens.padPanel

            RowLayout {
                spacing: 6

                Layout.fillWidth: true
                Layout.preferredHeight: 24

                StyledText {
                    text: Qt.formatDate(new Date(root.viewYear, root.viewMonth, 1), "MMMM yyyy")
                    font.pixelSize: ShellSettings.tokens.fontTitle
                    font.weight: Font.Medium

                    Layout.fillWidth: true

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.goToday()
                    }
                }

                IconButton {
                    icon: "pan-start"
                    implicitSize: 24
                    iconSize: 12
                    iconColor: ShellSettings.tokens.textSecondary
                    color: ShellSettings.tokens.hover
                    hoverColor: ShellSettings.colors.active.light
                    onClicked: root.showMonth(-1)
                }

                IconButton {
                    icon: "pan-end"
                    implicitSize: 24
                    iconSize: 12
                    iconColor: ShellSettings.tokens.textSecondary
                    color: ShellSettings.tokens.hover
                    hoverColor: ShellSettings.colors.active.light
                    onClicked: root.showMonth(1)
                }
            }

            RowLayout {
                spacing: 2

                Layout.fillWidth: true
                Layout.preferredHeight: 18

                Repeater {
                    model: 7

                    StyledText {
                        required property int index

                        text: Qt.locale().dayName(((root.firstDow - 1 + index) % 7) + 1, Locale.ShortFormat)
                        color: ShellSettings.tokens.textSecondary
                        font.pixelSize: ShellSettings.tokens.fontLabel
                        font.weight: Font.Medium
                        horizontalAlignment: Text.AlignHCenter

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                    }
                }
            }

            GridLayout {
                columns: 7
                rowSpacing: 2
                columnSpacing: 2

                Layout.fillWidth: true

                Repeater {
                    model: 42

                    MouseArea {
                        id: cell

                        required property int index
                        readonly property var info: root.cells[index]
                        readonly property bool selected: info.key === root.selectedKey

                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 26

                        onClicked: {
                            root.selectedDate = info.date;

                            if (!info.inMonth) {
                                root.viewYear = info.date.getFullYear();
                                root.viewMonth = info.date.getMonth();
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: ShellSettings.tokens.radiusControl
                            color: cell.selected ? ShellSettings.colors.active.accent : cell.containsMouse ? ShellSettings.tokens.hover : "transparent"
                        }

                        StyledText {
                            text: cell.info.day
                            color: {
                                if (cell.selected)
                                    return ShellSettings.colors.active.highlightedText;

                                return cell.info.inMonth || cell.info.isToday ? ShellSettings.colors.active.windowText : ShellSettings.tokens.textSecondary;
                            }
                            font.weight: cell.info.isToday ? Font.DemiBold : Font.Normal

                            anchors {
                                centerIn: parent
                                verticalCenterOffset: cell.info.dots.length > 0 ? -2 : 0
                            }
                        }

                        Row {
                            spacing: 2

                            anchors {
                                horizontalCenter: parent.horizontalCenter
                                bottom: parent.bottom
                                bottomMargin: 3
                            }

                            Repeater {
                                model: cell.info.dots

                                Rectangle {
                                    required property string modelData

                                    width: 3
                                    height: 3
                                    radius: 1.5
                                    color: {
                                        if (modelData !== "")
                                            return modelData;

                                        return cell.selected ? ShellSettings.colors.active.highlightedText : ShellSettings.colors.active.accent;
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }
        }

        ColumnLayout {
            spacing: 8

            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumWidth: 0
            Layout.preferredWidth: 0
            Layout.margins: ShellSettings.tokens.padPanel

            StyledText {
                text: Qt.formatDate(root.selectedDate, "ddd d")
                font.pixelSize: ShellSettings.tokens.fontTitle
                font.weight: Font.Medium
                elide: Text.ElideRight

                Layout.fillWidth: true
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                StyledListView {
                    clip: true
                    spacing: 8
                    model: root.selectedEvents
                    anchors.fill: parent

                    delegate: RowLayout {
                        id: row

                        required property var modelData

                        width: ListView.view.width
                        spacing: 8

                        Rectangle {
                            radius: 1
                            color: row.modelData.color || ShellSettings.colors.active.accent

                            Layout.preferredWidth: 2
                            Layout.fillHeight: true
                        }

                        ColumnLayout {
                            spacing: 0

                            Layout.fillWidth: true

                            StyledText {
                                text: row.modelData.summary
                                elide: Text.ElideRight

                                Layout.fillWidth: true
                            }

                            StyledText {
                                text: row.modelData.allDay ? "All day" : `${Qt.formatTime(row.modelData.start, "h:mm AP")} – ${Qt.formatTime(row.modelData.end, "h:mm AP")}`
                                color: ShellSettings.tokens.textSecondary
                                elide: Text.ElideRight

                                Layout.fillWidth: true
                            }
                        }
                    }
                }

                StyledText {
                    text: "No events"
                    color: ShellSettings.tokens.textSecondary
                    visible: root.selectedEvents.length === 0
                    anchors.centerIn: parent
                }
            }
        }
    }
}
