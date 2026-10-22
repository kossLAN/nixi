pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets
import qs.services.calendar

SettingsBacker {
    icon: "office-calendar-symbolic"

    enabled: ShellSettings.settings.calendarEnabled

    summary: "CalDAV accounts and sync"
    label: "Calendar"

    content: Item {
        id: menu

        property var expandedIds: ({})

        function isExpanded(id, fallback) {
            return expandedIds[id] ?? fallback;
        }

        function setExpanded(id, expanded) {
            const next = Object.assign({}, expandedIds);
            next[id] = expanded;
            expandedIds = next;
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
                    title: "Status"

                    SettingsCard {
                        title: "Sync all accounts"
                        icon: "view-refresh"

                        controls: StyledButton {
                            implicitWidth: 90
                            implicitHeight: 28
                            color: ShellSettings.colors.active.alternateBase

                            onClicked: Calendar.syncAll()

                            StyledText {
                                text: "Sync now"
                                font.pixelSize: ShellSettings.tokens.fontBody
                                anchors.centerIn: parent
                            }
                        }

                        Layout.fillWidth: true
                    }
                }

                ColumnLayout {
                    spacing: 6

                    Layout.fillWidth: true

                    StyledText {
                        text: "Accounts"
                        color: ShellSettings.tokens.textSecondary
                        font.pixelSize: ShellSettings.tokens.fontLabel
                        font.weight: Font.Medium
                        font.capitalization: Font.AllUppercase
                        font.letterSpacing: 0.44

                        Layout.fillWidth: true
                        Layout.leftMargin: 4
                    }

                    StyledText {
                        text: "No accounts configured"
                        color: ShellSettings.tokens.textSecondary
                        visible: (Calendar.config.accounts ?? []).length === 0

                        Layout.fillWidth: true
                        Layout.margins: 4
                    }

                    Repeater {
                        model: Calendar.config.accounts

                        StyledRectangle {
                            id: card

                            required property var modelData
                            readonly property string accountId: modelData.id
                            readonly property var account: Calendar.accounts.find(a => a.accountId === card.accountId) ?? null
                            readonly property bool expanded: menu.isExpanded(accountId, modelData.url === "")
                            readonly property string statusText: {
                                if (!account)
                                    return "";
                                if (account.status === "syncing")
                                    return "Syncing…";
                                if (account.status === "error")
                                    return account.error;
                                if (account.message !== "")
                                    return account.message;
                                if (account.status === "ok")
                                    return `${account.calendars.length} calendars · ${account.events.length} events`;
                                return modelData.enabled ? "Not synced" : "Disabled";
                            }

                            property string draftName: modelData.name
                            property string draftUrl: modelData.url
                            property string draftUsername: modelData.username
                            property string draftPassword: modelData.password

                            color: ShellSettings.colors.active.base
                            clip: true
                            implicitHeight: expanded ? 46 + dropdownContent.implicitHeight : 42

                            Layout.fillWidth: true

                            function save() {
                                Calendar.updateAccount(accountId, {
                                    name: draftName,
                                    url: draftUrl,
                                    username: draftUsername,
                                    password: draftPassword
                                });
                                Calendar.accountFor(accountId)?.sync();
                            }

                            Behavior on implicitHeight {
                                SmoothedAnimation {
                                    duration: 200
                                }
                            }

                            RowLayout {
                                id: mainRow
                                spacing: 8
                                height: 30

                                anchors {
                                    top: parent.top
                                    left: parent.left
                                    right: parent.right
                                    margins: 6
                                }

                                StyledIcon {
                                    icon: "office-calendar-symbolic"
                                    implicitSize: 16
                                }

                                ColumnLayout {
                                    spacing: 0
                                    Layout.fillWidth: true

                                    StyledText {
                                        text: card.modelData.name || card.modelData.url || "New account"
                                        font.pixelSize: ShellSettings.tokens.fontBody
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    StyledText {
                                        text: card.statusText
                                        font.pixelSize: ShellSettings.tokens.fontLabel
                                        elide: Text.ElideRight
                                        visible: text !== ""
                                        color: card.account?.status === "error" ? ShellSettings.colors.extra.close : ShellSettings.tokens.textSecondary
                                        Layout.fillWidth: true
                                    }
                                }

                                ToggleSwitch {
                                    checked: card.modelData.enabled

                                    onCheckedChanged: {
                                        if (card.modelData.enabled !== checked) {
                                            Calendar.updateAccount(card.accountId, {
                                                enabled: checked
                                            });
                                        }
                                    }
                                }

                                ExpandArrow {
                                    expanded: card.expanded

                                    Layout.preferredWidth: 24
                                    Layout.preferredHeight: 24

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: menu.setExpanded(card.accountId, !card.expanded)
                                    }
                                }
                            }

                            ColumnLayout {
                                id: dropdownContent
                                spacing: 6
                                opacity: card.expanded ? 1 : 0
                                visible: opacity > 0

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 150
                                    }
                                }

                                anchors {
                                    top: mainRow.bottom
                                    left: parent.left
                                    right: parent.right
                                    margins: 8
                                    topMargin: 4
                                }

                                StyledTextInput {
                                    text: card.draftName
                                    placeholderText: "Name"
                                    color: ShellSettings.colors.active.alternateBase
                                    onTextChanged: card.draftName = text
                                    onAccepted: card.save()

                                    Layout.fillWidth: true
                                }

                                StyledTextInput {
                                    text: card.draftUrl
                                    placeholderText: "Server URL"
                                    color: ShellSettings.colors.active.alternateBase
                                    onTextChanged: card.draftUrl = text
                                    onAccepted: card.save()

                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    spacing: 6
                                    Layout.fillWidth: true

                                    StyledTextInput {
                                        text: card.draftUsername
                                        placeholderText: "Username"
                                        color: ShellSettings.colors.active.alternateBase
                                        onTextChanged: card.draftUsername = text
                                        onAccepted: card.save()

                                        Layout.fillWidth: true
                                    }

                                    StyledTextInput {
                                        text: card.draftPassword
                                        placeholderText: "Password"
                                        isSensitive: true
                                        color: ShellSettings.colors.active.alternateBase
                                        onTextChanged: card.draftPassword = text
                                        onAccepted: card.save()

                                        Layout.fillWidth: true
                                    }
                                }

                                RowLayout {
                                    spacing: 6
                                    Layout.fillWidth: true

                                    StyledText {
                                        text: "Refresh every"
                                        font.pixelSize: ShellSettings.tokens.fontBody
                                    }

                                    StyledDropdown {
                                        color: ShellSettings.colors.active.alternateBase
                                        width: 90
                                        model: [5, 15, 30, 60].map(m => ({
                                                    label: `${m} min`,
                                                    value: `${m}`
                                                }))
                                        currentValue: `${card.modelData.refreshMinutes}`
                                        onSelected: value => Calendar.updateAccount(card.accountId, {
                                                refreshMinutes: parseInt(value)
                                            })
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                    }

                                    StyledButton {
                                        enabled: !(card.account?.busy ?? false)
                                        color: ShellSettings.colors.active.alternateBase
                                        Layout.preferredWidth: 60
                                        Layout.preferredHeight: 28

                                        onClicked: card.account?.test()

                                        StyledText {
                                            text: "Test"
                                            font.pixelSize: ShellSettings.tokens.fontBody
                                            anchors.centerIn: parent
                                        }
                                    }

                                    StyledButton {
                                        enabled: card.draftUrl !== ""
                                        Layout.preferredWidth: 100
                                        Layout.preferredHeight: 28

                                        onClicked: card.save()

                                        StyledText {
                                            text: "Save & sync"
                                            font.pixelSize: ShellSettings.tokens.fontBody
                                            anchors.centerIn: parent
                                        }
                                    }
                                }

                                StyledText {
                                    text: (card.account?.calendars ?? []).length > 0 ? "Calendars" : "Save & sync to discover calendars"
                                    font.pixelSize: ShellSettings.tokens.fontBody
                                    font.bold: (card.account?.calendars ?? []).length > 0
                                    color: (card.account?.calendars ?? []).length > 0 ? ShellSettings.colors.active.windowText : ShellSettings.tokens.textSecondary
                                }

                                Repeater {
                                    model: card.account?.calendars ?? []

                                    RowLayout {
                                        id: calendarRow

                                        required property var modelData

                                        spacing: 8
                                        Layout.fillWidth: true

                                        Rectangle {
                                            width: 10
                                            height: 10
                                            radius: width / 2
                                            color: calendarRow.modelData.color || ShellSettings.colors.active.accent
                                        }

                                        StyledText {
                                            text: calendarRow.modelData.name
                                            font.pixelSize: ShellSettings.tokens.fontBody
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }

                                        ToggleSwitch {
                                            checked: Calendar.calendarEnabled(card.accountId, calendarRow.modelData.href)

                                            onCheckedChanged: {
                                                if (Calendar.calendarEnabled(card.accountId, calendarRow.modelData.href) !== checked) {
                                                    Calendar.setCalendarEnabled(card.accountId, calendarRow.modelData.href, checked);
                                                }
                                            }
                                        }
                                    }
                                }

                                StyledButton {
                                    color: ShellSettings.colors.active.alternateBase
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 24

                                    onClicked: Calendar.removeAccount(card.accountId)

                                    RowLayout {
                                        spacing: 4
                                        anchors.centerIn: parent

                                        StyledIcon {
                                            icon: "edit-delete"
                                            implicitSize: 16
                                        }

                                        StyledText {
                                            text: "Remove account"
                                            font.pixelSize: ShellSettings.tokens.fontBody
                                        }
                                    }
                                }
                            }
                        }
                    }

                    StyledButton {
                        color: ShellSettings.colors.active.alternateBase
                        Layout.fillWidth: true
                        Layout.preferredHeight: 28

                        onClicked: menu.setExpanded(Calendar.addAccount(), true)

                        RowLayout {
                            spacing: 4
                            anchors.centerIn: parent

                            StyledIcon {
                                icon: "list-add"
                                implicitSize: 16
                            }

                            StyledText {
                                text: "Add account"
                                font.pixelSize: ShellSettings.tokens.fontBody
                            }
                        }
                    }
                }
            }
        }
    }
}
