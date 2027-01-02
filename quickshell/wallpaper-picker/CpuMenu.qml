import QtQuick
import Quickshell
import "Theme.js" as Cfg

Scope {
    id: root

    required property color backgroundColor
    required property color textColor
    required property color mutedColor
    required property color accentColor
    required property color surfaceColor

    // ---- values (set by shell.qml) ----
    property int cpu: 8
    property string temp: "50°C"
    property string gpuStr: "n/a"   // "45%" or "n/a"
    property int gpuUsage: 0
    property string gpuTemp: "n/a"

    // ---- geometry (set by shell.qml) ----
    property int hotRight: 190
    property int hotWidth: 62

    readonly property string fontName: Cfg.fontName
    property bool visible: false

    // same as the Waybar on-click
    function openBtop() {
        visible = false;
        Quickshell.execDetached(["kitty", "--class", "btop-float", "-e", "btop"]);
    }

    HoverPopup {
        menu: root
        hotRight: root.hotRight
        hotWidth: root.hotWidth
        popupWidth: 280
        popupHeight: content.implicitHeight + 28
        alignToHotspot: true
        useToggleOnHover: false
        defaultHotClick: false
        cardClickEnabled: true
        debugEnv: "STATS_DEBUG"
        debugColor: "#66ffff00"
        onHotClicked: root.openBtop()
        onCardClicked: root.openBtop()

        content: Column {
            id: content
            x: 14
            y: 14
            width: parent.width - 28
            spacing: 10

            Repeater {
                model: [
                    { name: "󰻠  CPU", value: root.cpu + "%  " + root.temp, part: root.cpu / 100, ok: root.temp !== "n/a" },
                    { name: "󰢮  GPU", value: root.gpuStr + "  " + root.gpuTemp, part: root.gpuUsage / 100, ok: root.gpuStr !== "n/a" }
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
                            color: modelData.ok ? root.textColor : root.mutedColor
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
