import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: root

    required property color backgroundColor
    required property color textColor
    required property color mutedColor
    required property color accentColor
    required property color surfaceColor

    readonly property string fontName: "GohuFont 14 Nerd Font Mono"
    readonly property int barHeight: 28
    readonly property real charWidth: 7.05
    readonly property bool debug: Quickshell.env("STATS_DEBUG") === "1"

    property int cpu: 8
    property string temp: ""
    property real used: 7.9
    property real total: 16
    property int battery: 100
    property bool charging: false

    // hover box over the CPU and RAM modules; baseline is "8% 7.9G 100%"
    readonly property int hotRight: Math.round(136 + charWidth * (String(battery).length - 3 + (charging ? 1 : 0)))
    readonly property int hotWidth: Math.round(130 + charWidth * (String(cpu).length - 1 + used.toFixed(1).length - 3))

    property bool visible: false
    property bool overHotspot: false
    property bool overCard: false

    function updateHover() {
        if (overHotspot || overCard) {
            closeTimer.stop();
            if (overHotspot)
                visible = true;
        } else {
            closeTimer.restart();
        }
    }
    onOverHotspotChanged: updateHover()
    onOverCardChanged: updateHover()
    onVisibleChanged: {
        if (!visible) overCard = false;
        else stats.running = true;
    }
    Timer { id: closeTimer; interval: 50; onTriggered: root.visible = false }

    // same as the Waybar on-click
    function openBtop() {
        visible = false;
        Quickshell.execDetached(["kitty", "--class", "btop-float", "-e", "btop"]);
    }

    Process {
        id: stats
        command: ["sh", "-c",
            'LC_ALL=C top -bn1 | awk \'/Cpu\\(s\\)/ {for (i=1;i<=NF;i++) if ($i=="id,") v=100-$(i-1)} END {printf "%d\\n", v}\'; '
            + 'sensors 2>/dev/null | awk \'/Package id 0:/ && !t {t=$4; sub(/^[+]/,"",t)} END {print t}\'; '
            + 'awk \'/^MemTotal/ {t=$2} /^MemAvailable/ {a=$2} END {printf "%.1f\\n%.1f\\n", (t-a)/1048576, t/1048576}\' /proc/meminfo; '
            + 'cat /sys/class/power_supply/BAT*/capacity | head -n1; '
            + 'cat /sys/class/power_supply/BAT*/status | head -n1']
        stdout: StdioCollector {
            onStreamFinished: {
                const v = text.split("\n");
                root.cpu = parseInt(v[0]) || 0;
                root.temp = v[1] || "";
                root.used = parseFloat(v[2]) || 0;
                root.total = parseFloat(v[3]) || 1;
                root.battery = v[4] ? parseInt(v[4]) : 100;
                root.charging = v[5] === "Charging" || v[5] === "Not charging";
            }
        }
    }
    Timer {
        interval: root.visible ? 2000 : 4000
        running: true; repeat: true; triggeredOnStart: true
        onTriggered: stats.running = true
    }

    // Invisible hover area on top of the CPU and RAM modules
    PanelWindow {
        anchors { top: true; right: true }
        margins.right: root.hotRight
        implicitWidth: root.hotWidth
        implicitHeight: root.barHeight
        color: root.debug ? "#66ffff00" : "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onContainsMouseChanged: root.overHotspot = containsMouse
            onClicked: root.openBtop()
        }
    }

    // The popup
    PanelWindow {
        visible: root.visible
        anchors { top: true; right: true }
        margins.top: root.barHeight
        margins.right: Math.max(8, root.hotRight + root.hotWidth / 2 - implicitWidth / 2)
        implicitWidth: 280
        implicitHeight: content.implicitHeight + 28
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        Rectangle {
            anchors.fill: parent
            color: root.backgroundColor
            border.color: root.accentColor
            border.width: 1

            HoverHandler { onHoveredChanged: root.overCard = hovered }
            MouseArea { anchors.fill: parent; onClicked: root.openBtop() }

            Column {
                id: content
                x: 14
                y: 14
                width: parent.width - 28
                spacing: 10

                Repeater {
                    model: [
                        { name: "󰻠  CPU", value: root.cpu + "%  " + root.temp, part: root.cpu / 100 },
                        { name: "󰍛  RAM", value: root.used.toFixed(1) + " / " + root.total.toFixed(1) + "G", part: root.used / root.total }
                    ]
                    delegate: Column {
                        required property var modelData
                        width: content.width
                        spacing: 6

                        Item {
                            width: parent.width
                            height: 18
                            Text {
                                text: modelData.name
                                color: root.textColor
                                font.family: root.fontName
                                font.pixelSize: 14
                            }
                            Text {
                                anchors.right: parent.right
                                text: modelData.value
                                color: root.textColor
                                font.family: root.fontName
                                font.pixelSize: 14
                            }
                        }
                        Rectangle {
                            width: parent.width
                            height: 8
                            color: root.surfaceColor
                            Rectangle {
                                width: parent.width * Math.max(0, Math.min(1, modelData.part))
                                height: parent.height
                                color: root.accentColor
                            }
                        }
                    }
                }

                Text {
                    text: "Click to open btop"
                    color: root.mutedColor
                    font.family: root.fontName
                    font.pixelSize: 11
                }
            }
        }
    }
}
