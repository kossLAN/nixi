pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io

DisplayProvider {
    id: root

    name: "Jay"
    providerId: "jay"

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

        command: ["jay", "dpms", root.dpmsState ? "on" : "off"]
    }
}
