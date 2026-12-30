import QtQuick
import Quickshell
import Quickshell.Wayland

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

    readonly property string fontName: "GohuFont 14 Nerd Font Mono"
    readonly property int barHeight: 28
    readonly property bool debug: Quickshell.env("STATS_DEBUG") === "1"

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
    }
    Timer { id: closeTimer; interval: 50; onTriggered: root.visible = false }

    // same as the Waybar on-click
    function openBtop() {
        visible = false;
        Quickshell.execDetached(["kitty", "--class", "btop-float", "-e", "btop"]);
    }

    // Invisible hover area over the custom/cpu module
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
}
