pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Polkit
import qs
import qs.widgets

StyledRectangle {
    id: root

    required property AuthFlow flow

    implicitWidth: rootLayout.implicitWidth + 24
    implicitHeight: rootLayout.implicitHeight + 24

    ColumnLayout {
        id: rootLayout
        spacing: 12

        anchors {
            fill: parent
            margins: 12
        }

        RowLayout {
            spacing: 8

            Layout.fillWidth: true

            IconImage {
                source: Quickshell.iconPath(root.flow?.iconName ?? "dialog-password", "dialog-password")

                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
            }

            StyledText {
                text: root.flow?.message ?? ""
                wrapMode: Text.Wrap
                verticalAlignment: Text.AlignVCenter

                Layout.fillWidth: true
            }
        }

        StyledText {
            visible: (root.flow?.supplementaryMessage ?? "") !== ""
            text: root.flow?.supplementaryMessage ?? ""
            color: (root.flow?.supplementaryIsError ?? false) ? "#ff6b6b" : ShellSettings.colors.active.text
            wrapMode: Text.Wrap
            font.italic: true

            Layout.fillWidth: true
        }

        RowLayout {
            visible: root.flow?.isResponseRequired ?? false
            spacing: 4

            Layout.fillWidth: true
            Layout.preferredHeight: 32

            StyledTextInput {
                id: textInput
                color: ShellSettings.colors.active.base
                isSensitive: !(root.flow?.responseVisible ?? false)
                placeholderText: root.flow?.inputPrompt ?? ""
                focus: true

                Layout.fillWidth: true
                Layout.fillHeight: true

                onAccepted: if (root.flow)
                    root.flow.submit(text)

                Keys.onEscapePressed: {
                    console.info("Polkit Agent Request Cancelled");
                    if (root.flow)
                        root.flow.cancelAuthenticationRequest();
                }

                Connections {
                    target: root.flow

                    function onFailedChanged() {
                        if (root.flow?.failed ?? false) {
                            textInput.shaking = true;
                        }
                    }

                    function onIsResponseRequiredChanged() {
                        if (root.flow?.isResponseRequired ?? false) {
                            textInput.clear();
                            textInput.forceActiveFocus();
                        }
                    }
                }
            }

            StyledButton {
                color: ShellSettings.colors.active.mid

                Layout.preferredWidth: height
                Layout.fillHeight: true

                onClicked: if (root.flow)
                    root.flow.cancelAuthenticationRequest()

                StyledIcon {
                    icon: "window-close"
                    implicitSize: 19
                    anchors.centerIn: parent
                }
            }

            StyledButton {
                color: ShellSettings.colors.active.mid

                Layout.preferredWidth: height
                Layout.fillHeight: true

                onClicked: if (root.flow)
                    root.flow.submit(textInput.text)

                StyledIcon {
                    icon: "object-select"
                    implicitSize: 19
                    anchors.centerIn: parent
                }
            }
        }
    }
}
