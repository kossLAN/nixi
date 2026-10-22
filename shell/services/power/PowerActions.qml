pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.lockscreen
import qs.services.display
import qs.services.popup

Singleton {
    id: root

    property string pendingAction: ""

    readonly property var logoutCommand: {
        if (Display.providerId === "hyprland")
            return ["hyprctl", "repl", "hl.dispatch(hl.dsp.exit())"];
        if (Display.providerId === "jay")
            return ["jay", "quit"];

        const sessionId = Quickshell.env("XDG_SESSION_ID") || "";
        if (sessionId !== "")
            return ["loginctl", "terminate-session", sessionId];

        return [];
    }
    readonly property bool canLogout: logoutCommand.length > 0
    readonly property var pendingConfirmation: {
        if (pendingAction === "logout")
            return {
                title: "Log out?",
                text: "All applications in this session will be closed.",
                label: "Log out"
            };
        if (pendingAction === "reboot")
            return {
                title: "Restart?",
                text: "Unsaved work in open applications may be lost.",
                label: "Restart"
            };
        if (pendingAction === "poweroff")
            return {
                title: "Shut down?",
                text: "Unsaved work in open applications may be lost.",
                label: "Shut down"
            };

        return null;
    }

    function lock(): void {
        LockScreen.api.lock();
    }

    function suspend(): void {
        Quickshell.execDetached(["systemctl", "suspend"]);
    }

    function request(action: string): void {
        if (action === "logout" && !root.canLogout)
            return;

        root.pendingAction = action;
    }

    function confirm(): void {
        const action = root.pendingAction;
        root.pendingAction = "";

        if (action === "reboot")
            Quickshell.execDetached(["systemctl", "reboot"]);
        else if (action === "poweroff")
            Quickshell.execDetached(["systemctl", "poweroff"]);
        else if (action === "logout")
            Quickshell.execDetached(root.logoutCommand);
    }

    PopupBacker {
        id: confirmPopup

        popupKey: "power-confirm"
        title: root.pendingConfirmation?.title ?? ""
        show: root.pendingConfirmation !== null
        minimumWidth: 260
        maximumWidth: 320

        onClosed: root.pendingAction = ""

        ConfirmPopup {
            anchors.fill: parent

            title: confirmPopup.title
            text: root.pendingConfirmation?.text ?? ""
            confirmLabel: root.pendingConfirmation?.label ?? ""
            destructive: true

            onAccepted: root.confirm()
            onRejected: confirmPopup.close()
        }
    }
}
