import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    id: root

    required property color textColor
    required property color mutedColor
    required property color accentColor

    property var now: new Date()
    readonly property string timeText: `${twoDigits(now.getHours())}:${twoDigits(now.getMinutes())}`
    readonly property string secondsText: twoDigits(now.getSeconds())
    readonly property string dateText: Qt.formatDate(now, "dddd, d MMMM yyyy")

    function twoDigits(value) {
        return value.toString().padStart(2, "0");
    }

    PanelWindow {
        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: 280
        color: "transparent"
        exclusiveZone: 0
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Timer {
            interval: Math.max(1, 1000 - new Date().getMilliseconds())
            repeat: false
            running: true
            onTriggered: {
                root.now = new Date();
                interval = Math.max(1, 1000 - root.now.getMilliseconds());
                start();
            }
        }

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 144
            y: 130
            spacing: 2

            Row {
                spacing: 8

                Text {
                    id: timeLabel
                    text: root.timeText
                    color: root.textColor
                    font.family: "DepartureMono Nerd Font Mono"
                    font.pixelSize: 64
                    font.weight: Font.DemiBold
                    style: Text.Outline
                    styleColor: "#99000000"
                }

                Text {
                    text: root.secondsText
                    color: root.accentColor
                    font.family: "DepartureMono Nerd Font Mono"
                    font.pixelSize: 22
                    anchors.baseline: timeLabel.baseline
                    style: Text.Outline
                    styleColor: "#99000000"
                }
            }

            Text {
                text: root.dateText
                color: root.mutedColor
                font.family: "DepartureMono Nerd Font Mono"
                font.pixelSize: 12
                style: Text.Outline
                styleColor: "#99000000"
            }
        }
    }
}
