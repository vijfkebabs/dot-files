import QtQuick
import Quickshell
import Quickshell.Services.UPower
import "Theme.js" as Cfg

Scope {
    id: root

    required property color backgroundColor
    required property color textColor
    required property color mutedColor
    required property color accentColor
    required property color surfaceColor

    readonly property string fontName: Cfg.fontName

    required property int percent
    required property string status
    signal refreshRequested()

    readonly property bool plugged: status === "Charging" || status === "Not charging"
    // only the power controls are right of the battery, so the right edge is fixed
    readonly property int hotRight: Cfg.batteryBaseRight
    readonly property int hotWidth: Cfg.batteryHotWidth(percent, plugged)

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

    property bool visible: false
    onVisibleChanged: {
        if (visible)
            refreshRequested();
    }

    HoverPopup {
        menu: root
        hotRight: root.hotRight
        hotWidth: root.hotWidth
        popupWidth: 260
        popupHeight: content.implicitHeight + 28
        alignToHotspot: true
        useToggleOnHover: false
        defaultHotClick: false
        debugEnv: "BATTERY_DEBUG"
        debugColor: "#66ff00ff"

        content: Column {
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
