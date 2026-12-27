import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.UPower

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
    readonly property bool debug: Quickshell.env("BATTERY_DEBUG") === "1"

    property int percent: 100
    property string status: "Full"

    readonly property bool plugged: status === "Charging" || status === "Not charging"
    // only the power controls are right of the battery, so the right edge is fixed
    readonly property int hotRight: 86
    readonly property int hotWidth: Math.round(50 + charWidth * (String(percent).length - 3 + (plugged ? 1 : 0)))

    readonly property string timeText: {
        if (status === "Full" || percent >= 100)
            return "Battery is full";
        if (status === "Charging")
            return duration(UPower.displayDevice.timeToFull, "until full");
        if (status === "Not charging")
            return "Plugged in, not charging";
        return duration(UPower.displayDevice.timeToEmpty, "remaining");
    }

    function duration(seconds, suffix) {
        if (!(seconds > 0))
            return "Calculating time…";
        const minutes = Math.round(seconds / 60);
        const h = Math.floor(minutes / 60);
        return (h > 0 ? h + "h " : "") + (minutes % 60) + "m " + suffix;
    }

    readonly property string profileName:
        PowerProfiles.profile === PowerProfile.PowerSaver ? "󰌪  Power saver"
        : PowerProfiles.profile === PowerProfile.Performance ? "󰓅  Performance"
        : "󰾅  Balanced"

    function cycleProfile() {
        const list = [PowerProfile.PowerSaver, PowerProfile.Balanced];
        if (PowerProfiles.hasPerformanceProfile)
            list.push(PowerProfile.Performance);
        PowerProfiles.profile = list[(list.indexOf(PowerProfiles.profile) + 1) % list.length];
    }

    Process {
        id: reader
        command: ["sh", "-c",
            "cat /sys/class/power_supply/BAT*/capacity | head -n1; cat /sys/class/power_supply/BAT*/status | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const v = text.trim().split("\n");
                if (v.length < 2) return;
                root.percent = parseInt(v[0]);
                root.status = v[1];
            }
        }
    }
    Timer {
        interval: 4000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: reader.running = true
    }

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
        else reader.running = true;
    }
    Timer { id: closeTimer; interval: 50; onTriggered: root.visible = false }

    // Invisible hover area on top of the battery module
    PanelWindow {
        anchors { top: true; right: true }
        margins.right: root.hotRight
        implicitWidth: root.hotWidth
        implicitHeight: root.barHeight
        color: root.debug ? "#66ff00ff" : "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onContainsMouseChanged: root.overHotspot = containsMouse
        }
    }

    // The popup
    PanelWindow {
        visible: root.visible
        anchors { top: true; right: true }
        margins.top: root.barHeight
        margins.right: Math.max(8, root.hotRight + root.hotWidth / 2 - implicitWidth / 2)
        implicitWidth: 260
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

            Column {
                id: content
                x: 14
                y: 14
                width: parent.width - 28
                spacing: 10

                Text {
                    text: root.percent + "%"
                    color: root.textColor
                    font.family: root.fontName
                    font.pixelSize: 22
                }
                Rectangle {
                    width: parent.width
                    height: 8
                    color: root.surfaceColor
                    Rectangle {
                        width: parent.width * Math.min(root.percent, 100) / 100
                        height: parent.height
                        color: root.accentColor
                    }
                }
                Text {
                    text: root.timeText
                    color: root.mutedColor
                    font.family: root.fontName
                    font.pixelSize: 13
                }
                Rectangle {
                    width: parent.width
                    height: 36
                    color: profileMouse.containsMouse ? root.surfaceColor : "transparent"
                    border.color: root.mutedColor
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: root.profileName
                        color: root.textColor
                        font.family: root.fontName
                        font.pixelSize: 14
                    }
                    MouseArea {
                        id: profileMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.cycleProfile()
                    }
                }
                Text {
                    text: "Click the profile to cycle"
                    color: root.mutedColor
                    font.family: root.fontName
                    font.pixelSize: 11
                }
            }
        }
    }
}
