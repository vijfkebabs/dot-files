import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root

    property color barBase: "#111019"
    property color barText: "#EDA3FF"
    property color barMuted: "#9B54CE"
    property color barAccent: "#7C44C5"
    property color barSurface: "#211b28"
    property color barGreen: "#205D36"
    property color barRed: "#7A817D"

    function updateTheme(css) {
        function color(name, fallback) {
            const match = css.match(new RegExp("@define-color\\s+" + name + "\\s+(#[0-9A-Fa-f]{6})\\s*;"));
            return match ? match[1] : fallback;
        }

        barBase = color("base", barBase);
        barText = color("text", barText);
        barMuted = color("overlay0", barMuted);
        barAccent = color("blue", barAccent);
        barGreen = color("green", barGreen);
        barRed = color("red", barRed);
        barSurface = Qt.rgba(
            barBase.r * 0.9 + barText.r * 0.1,
            barBase.g * 0.9 + barText.g * 0.1,
            barBase.b * 0.9 + barText.b * 0.1,
            1
        );
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.config/waybar/wallust/colors-waybar.css`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.updateTheme(text())
    }

    // ---- shared stats (cpu, gpu, ram, disk, battery) ----
    readonly property string fontName: "GohuFont 14 Nerd Font Mono"
    readonly property real charWidth: 7.05
    readonly property int barHeight: 28
    readonly property int gap: 6        // px between the cpu and ram hover boxes
    readonly property bool debug: Quickshell.env("STATS_DEBUG") === "1"

    property int cpu: 8
    property string tempStr: "50°C"
    property string gpuName: ""
    property string gpuStr: "n/a"       // "45%" or "n/a"
    property int gpuUsage: 0
    property string gpuTempStr: "n/a"
    property real memUsed: 7.9
    property real memTotal: 30.8
    property real diskUsed: 142
    property real diskTotal: 235
    property string diskUsedStr: "142.0"
    property string diskTotalStr: "235.0"
    property bool diskAvailable: true
    property int battery: 100
    property bool charging: false

    // hover-box geometry: ram abuts the battery menu, cpu sits left of ram
    readonly property int ramHotRight: Math.round(136 + charWidth * (String(battery).length - 3 + (charging ? 1 : 0)))
    readonly property int ramHotWidth: Math.round(charWidth * (String(memUsed.toFixed(1)).length + 3)) + 6
    readonly property int cpuRowLen: String(cpu).length + tempStr.length + 3
    readonly property int gpuRowLen: gpuStr.length + gpuTempStr.length + 2
    readonly property int cpuHotWidth: Math.round(charWidth * Math.max(cpuRowLen, gpuRowLen)) + 6
    readonly property int cpuHotRight: ramHotRight + ramHotWidth + gap

    Process {
        id: stats
        command: ["sh", "-c",
            'LC_ALL=C top -bn1 | awk \'/Cpu\\(s\\)/ {for (i=1;i<=NF;i++) if ($i=="id,") {printf "%d\\n", 100-$(i-1); exit}}\'; '
            + 'sensors 2>/dev/null | awk \'/Package id 0:/ && !t {t=$4; sub(/^[+]/,"",t); gsub(/[^0-9.]/,"",t); print int(t+0.5); t=1}\'; '
            + 'if command -v nvidia-smi >/dev/null 2>&1; then s=$(cat /sys/bus/pci/drivers/nvidia/*/power/runtime_status 2>/dev/null | head -n1); o=""; [ "$s" != suspended ] && o=$(nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits 2>/dev/null | head -n1); u=${o%%,*}; t=${o##*, }; case "$u$t" in ""|*[!0-9]*) echo n/a; echo n/a;; *) echo "$u%"; echo $((t*1000));; esac; else f=$(ls /sys/class/drm/card*/gt/gt0/rc6_residency_ms /sys/class/drm/card*/power/rc6_residency_ms 2>/dev/null | head -n1); if [ -r "$f" ]; then a=$(cat $f); t=$(date +%s%3N); sleep 0.5; b=$(cat $f); u=$(date +%s%3N); p=$((100-(b-a)*100/(u-t))); [ $p -lt 0 ] && p=0; [ $p -gt 100 ] && p=100; echo "$p%"; else echo n/a; fi; echo n/a; fi; '
            + 'awk \'/^MemTotal/ {t=$2} /^MemAvailable/ {a=$2} END {printf "%.1f\\n%.1f\\n", (t-a)/1048576, t/1048576}\' /proc/meminfo; '
            + 'df --output=used,size / 2>/dev/null | tail -n1 | awk \'{printf "%.1f\\n%.1f\\n", $1/1048576, $2/1048576}\'; '
            + 'cat /sys/class/power_supply/BAT*/capacity | head -n1; '
            + 'cat /sys/class/power_supply/BAT*/status | head -n1']
        stdout: StdioCollector {
            onStreamFinished: {
                const v = text.split("\n");
                root.cpu = parseInt(v[0]) || 0;
                root.tempStr = v[1] ? (parseInt(v[1]) + "°C") : "n/a";
                root.gpuStr = v[2] || "n/a";
                root.gpuUsage = (root.gpuStr === "n/a") ? 0 : parseInt(root.gpuStr);
                root.gpuTempStr = v[3] && v[3] !== "n/a" ? (parseInt(v[3]) / 1000).toFixed(0) + "°C" : (v[2] && v[2] !== "n/a" && v[3] === "n/a" ? root.tempStr : "n/a");
                root.memUsed = parseFloat(v[4]) || 0;
                root.memTotal = parseFloat(v[5]) || 1;
                root.diskUsed = parseFloat(v[6]) || 0;
                root.diskTotal = parseFloat(v[7]) || 1;
                root.diskAvailable = !isNaN(root.diskTotal) && root.diskTotal > 0;
                root.diskUsedStr = root.diskAvailable ? root.diskUsed.toFixed(1) : "n/a";
                root.diskTotalStr = root.diskAvailable ? root.diskTotal.toFixed(1) : "n/a";
                root.battery = v[8] ? parseInt(v[8]) : 100;
                root.charging = v[9] === "Charging" || v[9] === "Not charging";
            }
        }
    }
    Timer {
        interval: 4000
        running: true; repeat: true; triggeredOnStart: true
        onTriggered: stats.running = true
    }

    // Detect the GPU(s) once (lspci / /sys/class/drm). Single GPU here is used automatically;
    // if several are present the first one is polled. Values fall back to "n/a" when unreadable.
    Process {
        id: gpuDetect
        command: ["sh", "-c", "lspci -nn | awk '/VGA compatible controller|3D controller|Display controller/{print; exit}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.gpuName = text.trim();
                console.log("Detected GPU:", root.gpuName);
            }
        }
    }

    WallpaperPicker {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }

    PowerMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }

    NotificationMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
        greenColor: root.barGreen
        dangerColor: root.barRed
    }

    BluetoothMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }

    WifiMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }

    AudioMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }
    BatteryMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }
    RamMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
        used: root.memUsed
        total: root.memTotal
        diskUsed: root.diskUsed
        diskTotal: root.diskTotal
        diskUsedStr: root.diskUsedStr
        diskTotalStr: root.diskTotalStr
        diskAvailable: root.diskAvailable
        hotRight: root.ramHotRight
        hotWidth: root.ramHotWidth
    }
    CpuMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
        cpu: root.cpu
        temp: root.tempStr
        gpuStr: root.gpuStr
        gpuUsage: root.gpuUsage
        gpuTemp: root.gpuTempStr
        hotRight: root.cpuHotRight
        hotWidth: root.cpuHotWidth
    }
    CalendarMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }
}
