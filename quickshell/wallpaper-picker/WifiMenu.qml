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

    readonly property string controller: `${Quickshell.env("HOME")}/Documents/dot-files/scripts/wifi-control`
    property bool visible: false
    property bool enabled: false
    property string connectedSsid: ""
    property string pendingSsid: ""
    property string password: ""
    property var networks: []
    property string errorMessage: ""

    function toggle() {
        visible = !visible;
        errorMessage = "";
        pendingSsid = "";
        password = "";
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

    function connectNetwork(network) {
        if (network.security && network.security !== "--") {
            pendingSsid = network.ssid;
            password = "";
            passwordInput.forceActiveFocus();
            return;
        }
        runCommand(["connect", network.ssid]);
    }

    function updateStatus(output) {
        try {
            const state = JSON.parse(output);
            enabled = state.enabled;
            connectedSsid = state.connected;
            networks = state.networks;
        } catch (error) {
            errorMessage = `Could not read Wi-Fi status: ${error}`;
        }
    }

    IpcHandler {
        target: "wifi"
        function toggle(): void {
            root.toggle();
        }
    }

    Timer {
        interval: 8000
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
                root.errorMessage = statusError.text.trim() || "Could not read Wi-Fi status.";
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
                root.errorMessage = actionError.text.trim() || `Wi-Fi action failed (exit ${exitCode}).`;
            else {
                root.pendingSsid = "";
                root.password = "";
            }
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
                height: Math.min(parent.height - 40, 540)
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
                            id: wifiTitle
                            text: "Wi-Fi"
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
                                    - wifiTitle.implicitWidth
                                    - wifiStatus.width
                                    - radioButton.width
                                    - closeButton.width
                                    - parent.spacing * 4
                            )
                            height: 1
                        }

                        Text {
                            id: wifiStatus
                            width: 110
                            text: root.connectedSsid || (root.enabled ? "On" : "Off")
                            color: root.connectedSsid ? root.accentColor : root.mutedColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 11
                            elide: Text.ElideMiddle
                            horizontalAlignment: Text.AlignRight
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Rectangle {
                            id: radioButton
                            width: 76
                            height: 30
                            radius: 7
                            color: radioMouse.containsMouse ? root.surfaceColor : "transparent"
                            border.color: root.accentColor
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                anchors.centerIn: parent
                                text: root.enabled ? "Turn off" : "Turn on"
                                color: root.textColor
                                font.family: "GohuFont 14 Nerd Font Mono"
                                font.pixelSize: 10
                            }
                            MouseArea {
                                id: radioMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.runCommand(["radio", "toggle"])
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
                        opacity: root.enabled ? 1 : 0.5
                        Text {
                            anchors.centerIn: parent
                            text: "Scan for networks"
                            color: root.textColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 12
                        }
                        MouseArea {
                            id: scanMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: root.enabled && !actionProcess.running
                            onClicked: root.runCommand(["scan"])
                        }
                    }

                    Rectangle {
                        visible: root.pendingSsid !== ""
                        width: parent.width
                        height: 40
                        radius: 8
                        color: root.surfaceColor

                        TextInput {
                            id: passwordInput
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 94
                            verticalAlignment: TextInput.AlignVCenter
                            color: root.textColor
                            selectionColor: root.accentColor
                            selectedTextColor: root.backgroundColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 12
                            echoMode: TextInput.Password
                            text: root.password
                            onTextChanged: root.password = text
                            Keys.onReturnPressed: root.runCommand(["connect", root.pendingSsid, root.password])
                        }
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            visible: passwordInput.text.length === 0
                            text: `Password for ${root.pendingSsid}`
                            color: root.mutedColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 11
                        }
                        Rectangle {
                            width: 78
                            height: 30
                            radius: 6
                            anchors.right: parent.right
                            anchors.rightMargin: 5
                            anchors.verticalCenter: parent.verticalCenter
                            color: connectMouse.containsMouse ? root.backgroundColor : "transparent"
                            border.color: root.accentColor
                            Text {
                                anchors.centerIn: parent
                                text: "Connect"
                                color: root.textColor
                                font.family: "GohuFont 14 Nerd Font Mono"
                                font.pixelSize: 10
                            }
                            MouseArea {
                                id: connectMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.runCommand(["connect", root.pendingSsid, root.password])
                            }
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
                        text: root.networks.length === 0 ? "No networks found. Scan to refresh nearby networks." : "Networks"
                        color: root.mutedColor
                        font.family: "GohuFont 14 Nerd Font Mono"
                        font.pixelSize: 11
                    }

                    ListView {
                        id: networkList
                        width: parent.width
                        height: Math.max(100, parent.height - 160 - (root.pendingSsid !== "" ? 54 : 0) - (root.errorMessage !== "" ? 24 : 0))
                        clip: true
                        spacing: 8
                        model: root.networks
                        boundsBehavior: Flickable.StopAtBounds

                        delegate: Rectangle {
                            required property var modelData
                            width: networkList.width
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
                                        text: modelData.ssid
                                        color: root.textColor
                                        font.family: "GohuFont 14 Nerd Font Mono"
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        text: modelData.connected
                                            ? `Connected · ${modelData.signal}%`
                                            : `${modelData.security || "Open"} · ${modelData.signal}%`
                                        color: modelData.connected ? root.accentColor : root.mutedColor
                                        font.family: "GohuFont 14 Nerd Font Mono"
                                        font.pixelSize: 10
                                    }
                                }

                                Rectangle {
                                    width: 82
                                    height: 32
                                    radius: 6
                                    color: networkMouse.containsMouse ? root.backgroundColor : "transparent"
                                    border.color: root.accentColor
                                    anchors.verticalCenter: parent.verticalCenter
                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.connected ? "Disconnect" : "Connect"
                                        color: root.textColor
                                        font.family: "GohuFont 14 Nerd Font Mono"
                                        font.pixelSize: 10
                                    }
                                    MouseArea {
                                        id: networkMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: !actionProcess.running
                                        onClicked: {
                                            if (modelData.connected)
                                                root.runCommand(["disconnect"]);
                                            else
                                                root.connectNetwork(modelData);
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
}
