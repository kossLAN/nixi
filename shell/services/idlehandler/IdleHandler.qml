pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import qs.services.display
import qs.lockscreen

Singleton {
    id: root

    property var minsToLock: 5
    property var minsToMonitorOff: 7
    property alias keepAwake: persist.keepAwake

    Component.onCompleted: console.info("Started IdleHandler")

    PersistentProperties {
        id: persist

        property bool keepAwake: false
    }

    IdleMonitor {
        id: lock
        enabled: !root.keepAwake
        respectInhibitors: true
        timeout: root.minsToLock * 60

        onIsIdleChanged: {
            if (isIdle)
                LockScreen.api.lock();
        }
    }

    IdleMonitor {
        id: monitorOff
        enabled: !root.keepAwake
        respectInhibitors: true
        timeout: root.minsToMonitorOff * 60

        onIsIdleChanged: {
            if (isIdle)
                Display.api.dpmsOff();
            else
                Display.api.dpmsOn();
        }
    }

    function init(): void {
    }
}
