pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import qs
import qs.services.popup as PopupService
import qs.widgets

SettingsBacker {
    id: root

    icon: "tools-report-bug"

    enabled: ShellSettings.settings.debugEnabled
    pinnedBottom: true

    summary: "Popups and developer tools"
    label: "Debug"
    property bool textPopupOpen: false

    content: Item {
        PopupService.PopupBacker {
            id: textPopup

            popupKey: "debug-text"
            title: "Debug Popup"
            show: root.textPopupOpen
            minimumWidth: 240
            maximumWidth: 420

            onClosed: root.textPopupOpen = false

            PopupService.TextPopup {
                anchors.fill: parent
                title: "Debug Popup"
                text: "This is a debug text popup."
            }
        }

        ColumnLayout {
            spacing: 16

            anchors {
                fill: parent
                margins: ShellSettings.tokens.padPanel
            }

            SettingsSection {
                title: "Popup"

                SettingsCard {
                    title: "Text Popup"

                    Layout.fillWidth: true

                    controls: StyledButton {
                        implicitWidth: 96
                        implicitHeight: 28

                        onClicked: root.textPopupOpen = true

                        StyledText {
                            text: "Open"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter

                            anchors.fill: parent
                        }
                    }
                }

                Layout.fillWidth: true
            }

            Item {
                Layout.fillHeight: true
            }
        }
    }
}
