pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import qs.services.display.providers

Singleton {
    id: root

    readonly property string compositorId: _detectCompositor()
    property list<DisplayProvider> providers: [
        HyprlandDisplayProvider {},
        JayDisplayProvider {},
        NoopDisplayProvider {}
    ]

    readonly property var currentProvider: providers.find(provider => provider.enabled && provider.matches(compositorId)) ?? providers[providers.length - 1]
    readonly property string providerId: currentProvider?.providerId ?? "noop"

    property alias api: ipc

    IpcHandler {
        id: ipc
        target: "display"

        function dpmsOn(): void {
            root.dpms(true);
        }

        function dpmsOff(): void {
            root.dpms(false);
        }
    }

    function _detectCompositor(): string {
        const desktop = (Quickshell.env("XDG_CURRENT_DESKTOP") || "").toLowerCase();

        if (desktop.includes("hyprland"))
            return "hyprland";
        if (desktop.includes("jay"))
            return "jay";

        return "";
    }

    function dpms(state: bool): void {
        currentProvider.dpms(state);
    }

    function init(): void {
    }
}
