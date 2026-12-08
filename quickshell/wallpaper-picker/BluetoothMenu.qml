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

    readonly property string controller: `${Quickshell.env("HOME")}/Documents/dot-files/scripts/bluetooth-control`
    property bool visible: false
    property bool powered: false
    property bool discovering: false
    property var devices: []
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

    function runCommand(args) {
        if (actionProcess.running)
            return;
        errorMessage = "";
        actionProcess.command = ["python3", root.controller, ...args];
        actionProcess.running = true;
    }

    function updateStatus(output) {
        try {
            const state = JSON.parse(output);
            powered = state.powered;
            discovering = state.discovering;
            devices = state.devices;
        } catch (error) {
            errorMessage = `Could not read Bluetooth status: ${error}`;
        }
    }

    IpcHandler {
        target: "bluetooth"
        function toggle(): void {
            root.toggle();
        }
    }

    Timer {
        interval: 5000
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
                root.errorMessage = statusError.text.trim() || "Could not read Bluetooth status.";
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
                root.errorMessage = actionError.text.trim() || `Bluetooth action failed (exit ${exitCode}).`;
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
                width: Math.min(parent.width - 40, 480)
                height: Math.min(parent.height - 40, 500)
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
                        height: 34
                        spacing: 12

                        Text {
                            id: bluetoothTitle
                            text: "Bluetooth"
                            color: root.textColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 20
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Item {
                            width: Math.max(
                                0,
                                parent.width
                                    - bluetoothTitle.implicitWidth
                                    - powerStatus.implicitWidth
                                    - powerButton.width
                                    - closeButton.width
                                    - parent.spacing * 4
                            )
                            height: 1
                        }

                        Text {
                            id: powerStatus
                            text: root.powered ? "On" : "Off"
                            color: root.powered ? root.accentColor : root.mutedColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Rectangle {
                            id: powerButton
                            width: 76
                            height: 30
                            radius: 7
                            color: powerMouse.containsMouse ? root.surfaceColor : "transparent"
                            border.color: root.accentColor
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                anchors.centerIn: parent
                                text: root.powered ? "Turn off" : "Turn on"
                                color: root.textColor
                                font.family: "GohuFont 14 Nerd Font Mono"
                                font.pixelSize: 10
                            }
                            MouseArea {
                                id: powerMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.runCommand(["power", "toggle"])
                            }
                        }

                        Rectangle {
                            id: closeButton
                            width: 30
                            height: 30
                            radius: 7
                            color: closeMouse.containsMouse ? root.surfaceColor : "transparent"
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                anchors.centerIn: parent
                                text: "×"
                                color: root.mutedColor
                                font.pixelSize: 22
                            }
                            MouseArea {
                                id: closeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.visible = false
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 40
                        radius: 8
                        color: scanMouse.containsMouse ? root.surfaceColor : "transparent"
                        border.color: root.mutedColor
                        Text {
                            anchors.centerIn: parent
                            text: root.discovering ? "Stop scanning" : "Scan for devices"
                            color: root.textColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 12
                        }
                        MouseArea {
                            id: scanMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: root.powered
                            onClicked: root.runCommand(["scan", "toggle"])
                        }
                    }

                    Text {
                        visible: root.errorMessage !== ""
                        width: parent.width
                        text: root.errorMessage
                        color: "#ff6b6b"
                        font.family: "GohuFont 14 Nerd Font Mono"
                        font.pixelSize: 11
                        wrapMode: Text.Wrap
                    }

                    Text {
                        text: root.devices.length === 0 ? "No devices found. Start a scan to discover nearby devices." : "Devices"
                        color: root.mutedColor
                        font.family: "GohuFont 14 Nerd Font Mono"
                        font.pixelSize: 11
                    }

                    ListView {
                        id: deviceList
                        width: parent.width
                        height: Math.max(0, parent.height - 150)
                        clip: true
                        spacing: 8
                        model: root.devices
                        boundsBehavior: Flickable.StopAtBounds

                        delegate: Rectangle {
                            required property var modelData
                            width: deviceList.width
                            height: 58
                            radius: 8
                            color: root.surfaceColor

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 10
                                spacing: 10

                                Column {
                                    width: parent.width - 104
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 3
                                    Text {
                                        width: parent.width
                                        text: modelData.name
                                        color: root.textColor
                                        font.family: "GohuFont 14 Nerd Font Mono"
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        text: modelData.connected ? "Connected" : (modelData.paired ? "Paired" : modelData.address)
                                        color: modelData.connected ? root.accentColor : root.mutedColor
                                        font.family: "GohuFont 14 Nerd Font Mono"
                                        font.pixelSize: 10
                                    }
                                }

                                Rectangle {
                                    width: 82
                                    height: 32
                                    radius: 6
                                    color: deviceMouse.containsMouse ? root.backgroundColor : "transparent"
                                    border.color: root.accentColor
                                    anchors.verticalCenter: parent.verticalCenter
                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.connected ? "Disconnect" : (modelData.paired ? "Connect" : "Pair")
                                        color: root.textColor
                                        font.family: "GohuFont 14 Nerd Font Mono"
                                        font.pixelSize: 10
                                    }
                                    MouseArea {
                                        id: deviceMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: root.runCommand([
                                            modelData.connected ? "disconnect" : "connect",
                                            modelData.address
                                        ])
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
