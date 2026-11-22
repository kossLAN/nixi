pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Greetd
import qs
import qs.lockscreen

ShellRoot {
    id: root
    readonly property string session: Quickshell.env("GREETER_SESSION") || "start-hyprland"

    GreeterContext {
        id: context

        onLaunch: {
            lock.locked = false;
            Greetd.launch(root.session.split(","));
        }
    }

    WlSessionLock {
        id: lock
        locked: true

        WlSessionLockSurface {
            id: surface

            LockSurface {
                state: context.state
                screenName: surface.screen?.name ?? ""
                wallpaper: "root:resources/general/greeter.jpg"
                anchors.fill: parent
            }
        }
    }
}
