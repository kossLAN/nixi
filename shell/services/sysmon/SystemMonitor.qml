pragma Singleton

import Quickshell
import NixiUtils

import qs

Singleton {
    id: root

    readonly property alias cpuName: stats.cpuName
    readonly property alias cpuUsage: stats.cpuUsage
    readonly property alias memoryUsage: stats.memoryUsage
    readonly property alias memoryUsed: stats.memoryUsed
    readonly property alias memoryTotal: stats.memoryTotal

    SystemStats {
        id: stats
        running: ShellSettings.settings.cpuGaugeEnabled || ShellSettings.settings.memoryGaugeEnabled
    }
}
