pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

import qs
import qs.widgets

StyledRectangle {
    id: root

    required property var request
    property var selection: null
    property int currentTab: 0
    readonly property bool previewsReady: screensPage.previewsReady && workspacesPage.previewsReady
    property bool ready: false

    signal accepted(var selection, bool allowToken)
    signal rejected

    implicitWidth: ShellSettings.tokens.popupWide
    implicitHeight: content.implicitHeight + (2 * ShellSettings.tokens.padPanel)

    function select(type: string, target: string): void {
        root.selection = {
            type: type,
            target: target
        };
    }

    function isSelected(type: string, target: string): bool {
        return root.selection?.type === type && root.selection?.target === target;
    }

    function share(): void {
        if (root.selection !== null)
            root.accepted(root.selection, rememberSwitch.checked);
    }

    function screenFor(name: string): ShellScreen {
        return [...Quickshell.screens].find(screen => screen.name === name) ?? null;
    }

    function workspaceScreen(name: string): ShellScreen {
        const workspace = Hyprland.workspaces.values.find(workspace => workspace.name === name);
        return workspace?.active ? root.screenFor(workspace.monitor?.name ?? "") : null;
    }

    Binding {
        when: root.previewsReady
        root.ready: true
        restoreMode: Binding.RestoreNone
    }

    Timer {
        interval: 500
        running: !root.ready
        onTriggered: root.ready = true
    }

    ColumnLayout {
        id: content
        spacing: 8

        anchors {
            fill: parent
            margins: ShellSettings.tokens.padPanel
        }

        StyledText {
            text: "Choose what to share"
            font.pixelSize: ShellSettings.tokens.fontTitle
            font.weight: Font.Medium
            elide: Text.ElideRight

            Layout.fillWidth: true
        }

        TopBar {
            color: ShellSettings.colors.active.base
            currentIndex: root.currentTab
            model: [
                {
                    icon: "video-display-symbolic",
                    label: "Screens"
                },
                {
                    icon: "window",
                    label: "Windows"
                },
                {
                    icon: "view-grid",
                    label: "Workspaces"
                }
            ]

            onActivated: index => root.currentTab = index

            Layout.fillWidth: true
            Layout.preferredHeight: 36
        }

        StackLayout {
            currentIndex: root.currentTab

            Layout.fillWidth: true
            Layout.maximumHeight: 400

            SharePickerPage {
                id: screensPage
                model: root.request.outputs
                emptyText: "No screens to share"

                delegate: SharePickerTile {
                    id: screenTile

                    required property var modelData

                    title: screenTile.modelData.name
                    subtitle: `${screenTile.modelData.width}x${screenTile.modelData.height}`
                    icon: "video-display-symbolic"
                    captureSource: root.screenFor(screenTile.modelData.name)
                    checked: root.isSelected("screen", screenTile.modelData.name)

                    onClicked: root.select("screen", screenTile.modelData.name)
                    onDoubleClicked: root.share()
                }
            }

            SharePickerPage {
                model: root.request.windows
                emptyText: "No windows to share"

                delegate: SharePickerTile {
                    id: windowTile

                    required property var modelData

                    title: windowTile.modelData.title || windowTile.modelData.class
                    subtitle: windowTile.modelData.class
                    iconSource: Quickshell.iconPath(DesktopEntries.heuristicLookup(windowTile.modelData.class)?.icon ?? "", "application-x-executable")
                    captureSource: Hyprland.toplevels.values.find(toplevel => toplevel.address === windowTile.modelData.address)?.wayland ?? null
                    checked: root.isSelected("window", windowTile.modelData.handle)

                    onClicked: root.select("window", windowTile.modelData.handle)
                    onDoubleClicked: root.share()
                }
            }

            SharePickerPage {
                id: workspacesPage
                model: root.request.workspaces
                emptyText: "No workspaces to share"

                delegate: SharePickerTile {
                    id: workspaceTile

                    required property var modelData

                    title: `Workspace ${workspaceTile.modelData.name}`
                    subtitle: workspaceTile.modelData.outputs.join(", ")
                    icon: "view-grid"
                    captureSource: root.workspaceScreen(workspaceTile.modelData.name)
                    checked: root.isSelected("workspace", workspaceTile.modelData.id)

                    onClicked: root.select("workspace", workspaceTile.modelData.id)
                    onDoubleClicked: root.share()
                }
            }
        }

        ListRow {
            title: "Remember this choice"
            subtitle: "Let the app share it again without asking"
            horizontalPadding: 0

            Layout.fillWidth: true

            ToggleSwitch {
                id: rememberSwitch
                checked: root.request.allowToken
            }
        }

        RowLayout {
            spacing: 6

            Layout.fillWidth: true
            Layout.topMargin: 4
            Layout.preferredHeight: 28

            StyledButton {
                onClicked: root.rejected()

                Layout.fillWidth: true
                Layout.fillHeight: true

                StyledText {
                    text: "Cancel"
                    anchors.centerIn: parent
                }
            }

            StyledButton {
                enabled: root.selection !== null
                opacity: enabled ? 1 : 0.5
                onClicked: root.share()

                Layout.fillWidth: true
                Layout.fillHeight: true

                StyledText {
                    text: "Share"
                    anchors.centerIn: parent
                }
            }
        }
    }
}
