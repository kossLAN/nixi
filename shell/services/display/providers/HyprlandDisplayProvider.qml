pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io

DisplayProvider {
    id: root

    name: "Hyprland"
    providerId: "hyprland"

    property bool dpmsState: true

    function matches(compositorId: string): bool {
        return compositorId === root.providerId;
    }

    function dpms(state: bool): void {
        if (dpmsProcess.running)
            return;

        dpmsState = state;
        dpmsProcess.running = true;
    }

    Process {
        id: dpmsProcess

        // :sob:
        command: ["hyprctl", "repl", `hl.dispatch(hl.dsp.dpms({ action = "${root.dpmsState ? "on" : "off"}" }))`]
    }
}
