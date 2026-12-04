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

    property bool visible: false
    property string errorMessage: ""
    property var actionCommand: []

    function close() {
        visible = false;
        errorMessage = "";
    }

    function toggle() {
        visible = !visible;
        errorMessage = "";
    }

    function runAction(action) {
        if (action.running)
            return;

        const commands = {
            lock: [`${Quickshell.env("HOME")}/.local/share/quickshell-lockscreen/lock.sh`],
            suspend: ["systemctl", "suspend"],
            logout: [
                "bash", "-lc",
                "if [ -n \"$MANGO_INSTANCE_SIGNATURE\" ]; then mmsg dispatch quit; elif [ -n \"$HYPRLAND_INSTANCE_SIGNATURE\" ]; then hyprctl dispatch exit; else loginctl terminate-session \"$XDG_SESSION_ID\"; fi"
            ],
            reboot: ["systemctl", "reboot"],
            poweroff: ["systemctl", "poweroff"]
        };

        actionCommand = commands[action] || [];
        if (actionCommand.length === 0)
            return;

        errorMessage = "";
        action.running = true;
        visible = false;
    }

    IpcHandler {
        target: "power"
        function toggle(): void {
            root.toggle();
        }
    }

    Process {
        id: action
        command: root.actionCommand
        running: false
        stderr: StdioCollector { id: actionError }
        onExited: (exitCode) => {
            if (exitCode !== 0) {
                root.errorMessage = actionError.text.trim() || `Power action failed (exit ${exitCode}).`;
                root.visible = true;
            }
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
            Keys.onEscapePressed: root.close()

            Rectangle {
                anchors.fill: parent
                color: "#b8000000"

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.close()
                }
            }

            Rectangle {
                id: card
                anchors.centerIn: parent
                width: Math.min(parent.width - 40, 520)
                height: 330
                radius: 16
                color: root.backgroundColor
                border.color: root.accentColor
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 16

                    Text {
                        text: "Power menu"
                        color: root.textColor
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 22
                        font.bold: true
                    }

                    Grid {
                        width: parent.width
                        columns: 2
                        spacing: 10

                        Repeater {
                            model: [
                                { label: "Lock", action: "lock", icon: "󰌾" },
                                { label: "Suspend", action: "suspend", icon: "󰤄" },
                                { label: "Log out", action: "logout", icon: "󰍃" },
                                { label: "Restart", action: "reboot", icon: "󰜉" },
                                { label: "Shut down", action: "poweroff", icon: "󰐥" }
                            ]

                            delegate: Rectangle {
                                required property var modelData
                                width: (card.width - 58) / 2
                                height: 66
                                radius: 10
                                color: buttonMouse.containsMouse ? root.surfaceColor : Qt.darker(root.backgroundColor, 1.12)
                                border.color: buttonMouse.containsMouse ? root.accentColor : root.mutedColor
                                border.width: 1

                                Row {
                                    anchors.fill: parent
                                    anchors.leftMargin: 16
                                    spacing: 14

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.icon
                                        color: root.accentColor
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 22
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.label
                                        color: root.textColor
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 14
                                    }
                                }

                                MouseArea {
                                    id: buttonMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: root.runAction(modelData.action)
                                }
                            }
                        }
                    }

                    Text {
                        width: parent.width
                        text: root.errorMessage || "Esc or click outside to close"
                        color: root.errorMessage ? "#ff6b6b" : root.mutedColor
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 11
                        wrapMode: Text.Wrap
                    }
                }
            }
        }
    }
}
