import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    readonly property string runtimeDir: Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"
    readonly property string statePath: runtimeDir + "/quickshell/stats.json"
    readonly property string refreshPath: runtimeDir + "/quickshell/stats.refresh"
    readonly property string daemonPath: Quickshell.env("HOME") + "/.config/quickshell/shared/statsd.py"

    property int cpu: 8
    property string tempStr: "50°C"
    property string gpuStr: "n/a"
    property int gpuUsage: 0
    property string gpuTempStr: "n/a"
    property real memUsed: 7.9
    property real memTotal: 30.8
    property string ram: "7.9"
    property real diskUsed: 142
    property real diskTotal: 235
    property string diskUsedStr: "142.0"
    property string diskTotalStr: "235.0"
    property bool diskAvailable: true
    property int battery: 100
    property bool charging: false
    property string batteryStatus: "Full"
    property real updatedAt: 0

    function applyState(raw) {
        try {
            const s = JSON.parse(raw);
            if (s.cpu !== undefined) root.cpu = s.cpu;
            if (s.tempStr !== undefined) root.tempStr = s.tempStr;
            if (s.gpuStr !== undefined) root.gpuStr = s.gpuStr;
            if (s.gpuUsage !== undefined) root.gpuUsage = s.gpuUsage;
            if (s.gpuTempStr !== undefined) root.gpuTempStr = s.gpuTempStr;
            if (s.memUsed !== undefined) root.memUsed = s.memUsed;
            if (s.memTotal !== undefined) root.memTotal = s.memTotal;
            if (s.ram !== undefined) root.ram = s.ram;
            if (s.diskUsed !== undefined) root.diskUsed = s.diskUsed;
            if (s.diskTotal !== undefined) root.diskTotal = s.diskTotal;
            if (s.diskUsedStr !== undefined) root.diskUsedStr = s.diskUsedStr;
            if (s.diskTotalStr !== undefined) root.diskTotalStr = s.diskTotalStr;
            if (s.diskAvailable !== undefined) root.diskAvailable = s.diskAvailable;
            if (s.battery !== undefined) root.battery = s.battery;
            if (s.charging !== undefined) root.charging = s.charging;
            if (s.batteryStatus !== undefined) root.batteryStatus = s.batteryStatus;
            if (s.updatedAt !== undefined) root.updatedAt = s.updatedAt;
        } catch (e) {
            // partial write while daemon is updating; next reload picks it up
        }
    }

    function requestRefresh() {
        Quickshell.execDetached(["touch", root.refreshPath]);
    }

    property bool stateReady: false

    FileView {
        id: stateFile
        path: root.stateReady ? root.statePath : ""
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.applyState(text())
    }

    Process {
        id: fileCheck
        command: ["test", "-f", root.statePath]
        running: false
        onExited: (exitCode) => {
            if (exitCode === 0) {
                root.stateReady = true;
                stateFile.reload();
            } else {
                Quickshell.execDetached(["python3", root.daemonPath]);
                retryTimer.restart();
            }
        }
    }

    Timer {
        id: retryTimer
        interval: 100
        onTriggered: if (!root.stateReady) fileCheck.running = true
    }

    Timer {
        interval: 250
        running: true
        onTriggered: fileCheck.running = true
    }

    Timer {
        interval: 1000
        running: root.stateReady
        repeat: true
        onTriggered: stateFile.reload()
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (Date.now() - root.updatedAt > 12000)
                Quickshell.execDetached(["python3", root.daemonPath]);
        }
    }
}
