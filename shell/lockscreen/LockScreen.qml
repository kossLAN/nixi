pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs

Singleton {
    id: root
    property alias api: ipc

    PersistentProperties {
        id: persist
        property bool locked: false
    }

    IpcHandler {
        id: ipc
        target: "lockscreen"

        function lock(): void {
            context.state.activeScreen = "";
            persist.locked = true;
        }
    }

    LockContext {
        id: context
        locked: persist.locked

        Connections {
            target: context.state

            function onUnlocked() {
                persist.locked = false;
            }
        }
    }

    WlSessionLock {
        id: lock
        locked: persist.locked

        WlSessionLockSurface {
            id: surface

            LockSurface {
                state: context.state
                screenName: surface.screen?.name ?? ""
                wallpaper: ShellSettings.settings.wallpaperUrl || "root:resources/general/greeter.jpg"
                anchors.fill: parent
            }
        }
    }

    function init() {
    }
}
