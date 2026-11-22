import QtQuick
import Quickshell

import qs
import qs.widgets
import qs.services.compass

ListRow {
    id: root

    required property var node
    property bool local: false

    readonly property bool online: root.local || (root.node?.online ?? false)
    readonly property string address: root.node?.addresses?.[0] ?? ""
    readonly property bool exitCapable: !root.local && (root.node?.exit_node ?? false)
    readonly property bool isExit: !root.local && root.node !== null && Compass.exitNode?.peer === root.node.hostname

    icon: "computer"
    iconColor: root.online ? ShellSettings.colors.active.windowText : ShellSettings.tokens.textSecondary
    title: root.node?.hostname ?? ""
    subtitle: {
        if (root.local)
            return "This device";

        if (!root.online)
            return "Offline";

        switch (root.node?.path?.kind) {
        case "direct":
            return "Direct";
        case "relay":
            return "Relay";
        }

        return "Unreachable";
    }
    active: root.isExit
    hoverable: true

    IconButton {
        icon: "globe"
        iconColor: root.isExit ? ShellSettings.colors.active.highlight : ShellSettings.colors.active.windowText
        implicitSize: ShellSettings.tokens.iconSlot
        iconSize: 16
        visible: root.exitCapable

        onClicked: Compass.setExitNode(root.isExit ? "" : root.node.hostname)
    }

    IconButton {
        icon: copiedTimer.running ? "check-filled" : "edit-copy"
        implicitSize: ShellSettings.tokens.iconSlot
        iconSize: 16
        enabled: root.address !== ""

        onClicked: {
            Quickshell.clipboardText = root.address;
            copiedTimer.restart();
        }

        Timer {
            id: copiedTimer
            interval: 1200
        }
    }
}
