import Quickshell

import qs
import qs.services.sysmon

SysmonGauge {
    trayId: "cpu"
    enabled: ShellSettings.settings.cpuGaugeEnabled
    icon: "cpu-frequency-indicator"
    iconSource: Quickshell.iconPath("cpu-frequency-indicator")
    title: "CPU"
    value: SystemMonitor.cpuUsage
    detail: SystemMonitor.cpuName
}
