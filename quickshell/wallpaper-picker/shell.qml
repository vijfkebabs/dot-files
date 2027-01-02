import QtQuick
import Quickshell
import "Theme.js" as Cfg

ShellRoot {
    id: root

    Theme { id: theme }
    Stats { id: stats }

    // hover-box geometry: ram abuts the battery menu, cpu sits left of ram
    readonly property int ramHotRight: Cfg.ramHotRight(stats.battery, stats.charging)
    readonly property int ramHotWidth: Cfg.ramHotWidth(stats.ram)
    readonly property int cpuHotWidth: Cfg.cpuHotWidth(stats.cpu, stats.tempStr, stats.gpuStr, stats.gpuTempStr)
    readonly property int cpuHotRight: ramHotRight + ramHotWidth + Cfg.gap

    WallpaperPicker {
        backgroundColor: theme.barBase
        textColor: theme.barText
        mutedColor: theme.barMuted
        accentColor: theme.barAccent
        surfaceColor: theme.barSurface
    }

    PowerMenu {
        backgroundColor: theme.barBase
        textColor: theme.barText
        mutedColor: theme.barMuted
        accentColor: theme.barAccent
        surfaceColor: theme.barSurface
    }

    NotificationMenu {
        backgroundColor: theme.barBase
        textColor: theme.barText
        mutedColor: theme.barMuted
        accentColor: theme.barAccent
        surfaceColor: theme.barSurface
        greenColor: theme.barGreen
        dangerColor: theme.barRed
    }

    BluetoothMenu {
        backgroundColor: theme.barBase
        textColor: theme.barText
        mutedColor: theme.barMuted
        accentColor: theme.barAccent
        surfaceColor: theme.barSurface
    }

    WifiMenu {
        backgroundColor: theme.barBase
        textColor: theme.barText
        mutedColor: theme.barMuted
        accentColor: theme.barAccent
        surfaceColor: theme.barSurface
    }

    AudioMenu {
        backgroundColor: theme.barBase
        textColor: theme.barText
        mutedColor: theme.barMuted
        accentColor: theme.barAccent
        surfaceColor: theme.barSurface
        cpu: stats.cpu
        ram: stats.ram
        battery: stats.battery
        charging: stats.charging
    }
    BatteryMenu {
        backgroundColor: theme.barBase
        textColor: theme.barText
        mutedColor: theme.barMuted
        accentColor: theme.barAccent
        surfaceColor: theme.barSurface
        percent: stats.battery
        status: stats.batteryStatus
        onRefreshRequested: stats.requestRefresh()
    }
    RamMenu {
        backgroundColor: theme.barBase
        textColor: theme.barText
        mutedColor: theme.barMuted
        accentColor: theme.barAccent
        surfaceColor: theme.barSurface
        used: stats.memUsed
        total: stats.memTotal
        diskUsed: stats.diskUsed
        diskTotal: stats.diskTotal
        diskUsedStr: stats.diskUsedStr
        diskTotalStr: stats.diskTotalStr
        diskAvailable: stats.diskAvailable
        hotRight: root.ramHotRight
        hotWidth: root.ramHotWidth
    }
    CpuMenu {
        backgroundColor: theme.barBase
        textColor: theme.barText
        mutedColor: theme.barMuted
        accentColor: theme.barAccent
        surfaceColor: theme.barSurface
        cpu: stats.cpu
        temp: stats.tempStr
        gpuStr: stats.gpuStr
        gpuUsage: stats.gpuUsage
        gpuTemp: stats.gpuTempStr
        hotRight: root.cpuHotRight
        hotWidth: root.cpuHotWidth
    }
    CalendarMenu {
        backgroundColor: theme.barBase
        textColor: theme.barText
        mutedColor: theme.barMuted
        accentColor: theme.barAccent
        surfaceColor: theme.barSurface
    }
}
