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
    property real used: 7.9
    property real total: 30.8
    property real diskUsed: 142
    property real diskTotal: 235
    property string diskUsedStr: "142.0"
    property string diskTotalStr: "235.0"
    property bool diskAvailable: true

    // ---- geometry (set by shell.qml) ----
    property int hotRight: 136
    property int hotWidth: 48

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
        debugColor: "#6600ffff"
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
                    { name: "󰍛  RAM", value: root.used.toFixed(1) + "G / " + root.total.toFixed(1) + "G", part: root.used / root.total },
                    { name: "󰋊  /", value: root.diskAvailable ? root.diskUsedStr + "G / " + root.diskTotalStr + "G" : "n/a", part: root.diskAvailable ? root.diskUsed / root.diskTotal : 0 }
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
