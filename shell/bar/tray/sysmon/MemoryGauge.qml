import Quickshell

import qs
import qs.services.sysmon

SysmonGauge {
    id: root

    trayId: "memory"
    enabled: ShellSettings.settings.memoryGaugeEnabled
    icon: "indicator-sensors-memory"
    iconSource: Quickshell.iconPath("indicator-sensors-memory")
    title: "Memory"
    value: SystemMonitor.memoryUsage
    detail: `${formatBytes(SystemMonitor.memoryUsed)} of ${formatBytes(SystemMonitor.memoryTotal)}`

    function formatBytes(bytes) {
        return `${(bytes / (1024 * 1024 * 1024)).toFixed(1)} GiB`;
    }
}
