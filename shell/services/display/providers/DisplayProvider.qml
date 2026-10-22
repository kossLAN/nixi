import QtQuick
import Quickshell

Scope {
    id: root

    property bool enabled: true
    property string name: ""
    property string providerId: "default"

    function matches(compositorId: string): bool {
        return false;
    }

    function dpms(state: bool): void {
    }
}
