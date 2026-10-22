pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import qs.notifications

Singleton {
    id: root

    property bool available: false
    property real value: 0
    property int pendingPercent: -1

    function refresh(): void {
        if (!infoProcess.running)
            infoProcess.running = true;
    }

    function set(value: real): void {
        if (!root.available)
            return;

        root.pendingPercent = Math.round(Math.max(0.01, Math.min(1, value)) * 100);
        root.value = root.pendingPercent / 100;
        writeTimer.start();
    }

    Process {
        id: infoProcess
        command: ["brightnessctl", "-m", "--class=backlight", "info"]
        running: true

        stdout: SplitParser {
            onRead: data => {
                const fields = data.trim().split(",");
                const current = Number(fields[2]);
                const max = Number(fields[4]);

                if (fields.length < 5 || !(max > 0))
                    return;

                root.available = true;

                if (!writeTimer.running)
                    root.value = current / max;
            }
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                root.available = false;
        }
    }

    Timer {
        id: writeTimer
        interval: 50

        onTriggered: {
            if (root.pendingPercent < 0)
                return;

            Quickshell.execDetached(["brightnessctl", "--class=backlight", "set", `${root.pendingPercent}%`]);
            root.pendingPercent = -1;
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: root.available && Notifications.centerOpen
        onTriggered: root.refresh()
    }

    Connections {
        target: Notifications

        function onCenterOpenChanged(): void {
            if (Notifications.centerOpen)
                root.refresh();
        }
    }
}
