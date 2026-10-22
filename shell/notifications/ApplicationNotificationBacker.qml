pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets

NotificationBacker {
    id: root

    required property Notification serverNotification
    property int closeAnimDuration: 10000

    readonly property string imageHint: serverNotification?.image ?? ""
    readonly property string imageHintName: imageHint.startsWith("image://icon/") ? imageHint.slice("image://icon/".length) : ""
    readonly property string appIconHint: serverNotification?.appIcon ?? ""

    readonly property string resolvedImage: {
        if (imageHintName !== "")
            return isPath(imageHintName) ? fileUrl(imageHintName) : "";

        if (imageHint !== "")
            return imageHint;

        return isPath(appIconHint) ? fileUrl(appIconHint) : "";
    }

    readonly property DesktopEntry appEntry: {
        if (DesktopEntries.applications.values.length === 0)
            return null;

        const appName = serverNotification?.appName ?? "";
        return DesktopEntries.byId(serverNotification?.desktopEntry ?? "") ?? (appName !== "" ? DesktopEntries.heuristicLookup(appName) : null);
    }

    readonly property string resolvedAppIcon: themeIcon(imageHintName) || themeIcon(appIconHint) || entryIcon(appEntry?.icon ?? "")

    property string imageSource: ""
    property string appIconSource: ""

    onResolvedImageChanged: {
        if (resolvedImage !== "")
            imageSource = resolvedImage;
    }

    onResolvedAppIconChanged: {
        if (resolvedAppIcon !== "")
            appIconSource = resolvedAppIcon;
    }

    Component.onCompleted: {
        imageSource = resolvedImage;
        appIconSource = resolvedAppIcon;
    }

    function isPath(source: string): bool {
        return source.startsWith("/") || source.startsWith("file:");
    }

    function fileUrl(path: string): string {
        return path.startsWith("/") ? `file://${path}` : path;
    }

    function themeIcon(name: string): string {
        return name !== "" && !isPath(name) && Quickshell.hasThemeIcon(name) ? Quickshell.iconPath(name) : "";
    }

    function entryIcon(icon: string): string {
        return isPath(icon) ? fileUrl(icon) : themeIcon(icon);
    }

    summary: serverNotification?.summary ?? ""
    groupKey: `${serverNotification?.appName ?? ""}\n${summary}`
    bodyText: serverNotification?.body ?? ""
    inlineReply: (serverNotification?.hasInlineReply ?? false) ? replyEditor : null

    RetainableLock {
        object: root.serverNotification
        locked: root.serverNotification !== null
    }

    body: Text {
        visible: root.serverNotification.body != ""
        color: ShellSettings.colors.active.text.darker(1.25)
        font.weight: Font.Normal
        font.pixelSize: 12
        wrapMode: Text.WrapAnywhere
        elide: Text.ElideRight
        maximumLineCount: 6

        text: root.serverNotification.body
    }

    // No component at all until an icon resolves; the views collapse the icon
    // slot on `icon` being null rather than on the loaded item's visibility
    icon: root.imageSource !== "" || root.appIconSource !== "" ? iconComponent : null

    Component {
        id: iconComponent

        NotificationIcon {
            imageSource: root.imageSource
            appIconSource: root.appIconSource
        }
    }

    buttons: CloseButton {
        paused: root.hovered || root.replying
        duration: root.closeAnimDuration
        implicitHeight: 20
        implicitWidth: 20

        onFinished: root.hide()
        onClicked: root.discard()
    }

    Component {
        id: replyEditor

        RowLayout {
            id: replyRow
            spacing: 8

            property bool expanded: false

            onExpandedChanged: {
                root.replying = expanded;

                if (expanded)
                    replyInput.forceActiveFocus();
                else
                    replyInput.clear();
            }

            function send(): void {
                if (replyInput.text === "")
                    return;

                root.serverNotification.sendInlineReply(replyInput.text);
                expanded = false;
            }

            Keys.onEscapePressed: replyRow.expanded = false

            StyledButton {
                visible: !replyRow.expanded
                color: ShellSettings.colors.active.alternateBase
                onClicked: replyRow.expanded = true

                Layout.preferredWidth: replyLabel.width + 16
                Layout.preferredHeight: 28

                StyledText {
                    id: replyLabel
                    anchors.centerIn: parent
                    text: "Reply"
                    font.pixelSize: ShellSettings.tokens.fontTitle
                    color: ShellSettings.colors.active.windowText
                }
            }

            StyledTextInput {
                id: replyInput
                visible: replyRow.expanded
                placeholderText: root.serverNotification?.inlineReplyPlaceholder || "Reply"

                onAccepted: replyRow.send()

                Layout.fillWidth: true
                Layout.preferredHeight: 28
            }

            StyledButton {
                visible: replyRow.expanded
                onClicked: replyRow.send()

                Layout.preferredWidth: 28
                Layout.preferredHeight: 28

                StyledIcon {
                    icon: "mail-send"
                    implicitSize: 18
                    anchors.centerIn: parent
                }
            }
        }
    }
}
