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

    readonly property string controller: `${Quickshell.env("HOME")}/dot-files/scripts/audio-control`
    property bool visible: false
    property int volume: 0
    property bool muted: false
    property string defaultSink: ""
    property var sinks: []
    property string errorMessage: ""

    function toggle() {
        visible = !visible;
        errorMessage = "";
        if (visible)
            refresh();
    }

    function refresh() {
        if (!statusProcess.running)
            statusProcess.running = true;
    }

    function updateStatus(output) {
        try {
            const state = JSON.parse(output);
            sinks = state.sinks;
            defaultSink = state.defaultSink;
            const active = sinks.find(sink => sink.name === defaultSink);
            if (active) {
                volume = active.volume;
                muted = active.muted;
            }
        } catch (error) {
            errorMessage = `Could not read audio status: ${error}`;
        }
    }

    function runCommand(args) {
        if (actionProcess.running)
            return;
        errorMessage = "";
        actionProcess.command = ["python3", controller, ...args];
        actionProcess.running = true;
    }

    function changeVolume(amount) {
        volume = Math.max(0, Math.min(150, volume + amount));
        runCommand(["volume", String(volume)]);
    }

    IpcHandler {
        target: "audio"
        function toggle(): void {
            root.toggle();
        }
    }

    Timer {
        interval: 2500
        repeat: true
        running: root.visible
        onTriggered: root.refresh()
    }

    Process {
        id: statusProcess
        command: ["python3", root.controller, "status"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.updateStatus(text)
        }
        stderr: StdioCollector {
            id: statusError
        }
        onExited: (exitCode) => {
            if (exitCode !== 0)
                root.errorMessage = statusError.text.trim() || "Could not read audio status.";
        }
    }

    Process {
        id: actionProcess
        command: []
        running: false
        stderr: StdioCollector {
            id: actionError
        }
        onExited: (exitCode) => {
            if (exitCode !== 0)
                root.errorMessage = actionError.text.trim() || `Audio action failed (exit ${exitCode}).`;
            root.refresh();
        }
    }

    PanelWindow {
        visible: root.visible
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "transparent"
        exclusiveZone: 0
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: root.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Item {
            anchors.fill: parent
            focus: root.visible
            Keys.onEscapePressed: root.visible = false

            Rectangle {
                anchors.fill: parent
                color: "#b8000000"
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.visible = false
                }
            }

            Rectangle {
                id: card
                anchors.centerIn: parent
                width: Math.min(parent.width - 40, 460)
                height: Math.min(parent.height - 40, 490)
                radius: 16
                color: root.backgroundColor
                border.color: root.accentColor
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 14

                    Row {
                        width: parent.width
                        height: 32

                        Text {
                            text: "Audio"
                            color: root.textColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 20
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Item {
                            width: parent.width - closeButton.width - 50
                            height: 1
                        }

                        Text {
                            id: closeButton
                            text: "×"
                            width: 30
                            height: 30
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            color: closeMouse.containsMouse ? root.textColor : root.mutedColor
                            font.pixelSize: 23
                            MouseArea {
                                id: closeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.visible = false
                            }
                        }
                    }

                    // Volume / mute row: status on the left, button pinned to the right
                    Item {
                        width: parent.width
                        height: 34

                        Row {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 10

                            Text {
                                text: root.muted ? "󰝟" : "󰕾"
                                color: root.accentColor
                                font.family: "GohuFont 14 Nerd Font Mono"
                                font.pixelSize: 25
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                text: `${root.volume}%${root.muted ? " · muted" : ""}`
                                color: root.textColor
                                font.family: "GohuFont 14 Nerd Font Mono"
                                font.pixelSize: 16
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Rectangle {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: 92
                            height: 34
                            radius: 8
                            color: muteMouse.containsMouse ? root.surfaceColor : Qt.darker(root.backgroundColor, 1.12)
                            border.color: root.mutedColor
                            border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: root.muted ? "Unmute" : "Mute"
                                color: root.textColor
                                font.family: "GohuFont 14 Nerd Font Mono"
                                font.pixelSize: 12
                            }
                            MouseArea {
                                id: muteMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.runCommand(["mute"])
                            }
                        }
                    }

                    Row {
                        width: parent.width
                        height: 28
                        spacing: 8

                        Rectangle {
                            width: 30
                            height: 28
                            radius: 6
                            color: downMouse.containsMouse ? root.surfaceColor : "transparent"
                            Text {
                                anchors.centerIn: parent
                                text: "−"
                                color: root.textColor
                                font.pixelSize: 18
                            }
                            MouseArea {
                                id: downMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.changeVolume(-5)
                            }
                        }

                        Item {
                            id: volumeTrack
                            width: parent.width - 76
                            height: parent.height

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width
                                height: 8
                                radius: 4
                                color: root.surfaceColor
                            }
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width * Math.min(root.volume, 150) / 150
                                height: 8
                                radius: 4
                                color: root.accentColor
                            }
                            MouseArea {
                                anchors.fill: parent
                                function setFromPointer(x) {
                                    root.volume = Math.round(Math.max(0, Math.min(1, x / width)) * 150);
                                }
                                onPressed: (mouse) => setFromPointer(mouse.x)
                                onPositionChanged: (mouse) => {
                                    if (pressed)
                                        setFromPointer(mouse.x);
                                }
                                onReleased: root.runCommand(["volume", String(root.volume)])
                            }
                        }

                        Rectangle {
                            width: 30
                            height: 28
                            radius: 6
                            color: upMouse.containsMouse ? root.surfaceColor : "transparent"
                            Text {
                                anchors.centerIn: parent
                                text: "+"
                                color: root.textColor
                                font.pixelSize: 18
                            }
                            MouseArea {
                                id: upMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.changeVolume(5)
                            }
                        }
                    }

                    Text {
                        text: "Output device"
                        color: root.mutedColor
                        font.family: "GohuFont 14 Nerd Font Mono"
                        font.pixelSize: 12
                    }

                    Flickable {
                        width: parent.width
                        height: Math.min(150, Math.max(46, sinkList.implicitHeight))
                        clip: true
                        contentHeight: sinkList.implicitHeight

                        Column {
                            id: sinkList
                            width: parent.width
                            spacing: 6

                            Repeater {
                                model: root.sinks
                                delegate: Rectangle {
                                    required property var modelData
                                    width: sinkList.width
                                    height: 46
                                    radius: 8
                                    color: modelData.name === root.defaultSink ? root.surfaceColor : Qt.darker(root.backgroundColor, 1.08)
                                    border.color: modelData.name === root.defaultSink ? root.accentColor : root.mutedColor
                                    border.width: 1

                                    Row {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 10
                                        spacing: 10

                                        Text {
                                            text: modelData.name.toLowerCase().includes("bluez") ? "󰋋" : "󰓃"
                                            color: root.accentColor
                                            font.family: "GohuFont 14 Nerd Font Mono"
                                            font.pixelSize: 19
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                        Text {
                                            width: parent.width - 40
                                            text: modelData.description + (modelData.name === root.defaultSink ? "  ·  active" : "")
                                            color: root.textColor
                                            font.family: "GohuFont 14 Nerd Font Mono"
                                            font.pixelSize: 12
                                            elide: Text.ElideRight
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: root.runCommand(["sink", modelData.name])
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        width: parent.width
                        text: root.errorMessage || "Esc or click outside to close"
                        color: root.errorMessage ? "#ff6b6b" : root.mutedColor
                        font.family: "GohuFont 14 Nerd Font Mono"
                        font.pixelSize: 11
                        wrapMode: Text.Wrap
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
