import QtQuick
import Quickshell
import Quickshell.Io
import "Theme.js" as Cfg

Scope {
    id: root

    required property color backgroundColor
    required property color textColor
    required property color mutedColor
    required property color accentColor
    required property color surfaceColor

    readonly property string fontName: Cfg.fontName

    // Hover box over Waybar's power icon (the last module, so it never moves)
    readonly property int hotRight: 0
    readonly property int hotWidth: 22

    property bool visible: false
    property bool pinned: false        // opened by click or IPC: stays open
    property string errorMessage: ""
    property var actionCommand: []

    onVisibleChanged: if (!visible) pinned = false;

    function close() {
        visible = false;
        errorMessage = "";
    }

    function toggle() {
        if (visible && pinned) {
            close();
        } else {
            pinned = true;
            visible = true;
            errorMessage = "";
        }
    }

    function runAction(actionName) {
        if (actionProcess.running)
            return;

        const commands = {
            lock: [`${Quickshell.env("HOME")}/.local/share/quickshell-lockscreen/lock.sh`],
            logout: [
                "bash", "-lc",
                "if [ -n \"$MANGO_INSTANCE_SIGNATURE\" ]; then mmsg dispatch quit; elif [ -n \"$HYPRLAND_INSTANCE_SIGNATURE\" ]; then hyprctl dispatch exit; else loginctl terminate-session \"$XDG_SESSION_ID\"; fi"
            ],
            reboot: ["systemctl", "reboot"],
            poweroff: ["systemctl", "poweroff"]
        };

        actionCommand = commands[actionName] || [];
        if (actionCommand.length === 0)
            return;

        errorMessage = "";
        actionProcess.running = true;
        visible = false;
    }

    IpcHandler {
        target: "power"
        function toggle(): void {
            root.toggle();
        }
    }

    Process {
        id: actionProcess
        command: root.actionCommand
        running: false
        stderr: StdioCollector { id: actionError }
        onExited: (exitCode) => {
            if (exitCode !== 0) {
                root.errorMessage = actionError.text.trim() || `Power action failed (exit ${exitCode}).`;
                root.pinned = true;
                root.visible = true;
            }
        }
    }

    HoverPopup {
        menu: root
        hotRight: root.hotRight
        hotWidth: root.hotWidth
        popupWidth: 200
        popupHeight: content.implicitHeight + 24
        useToggleOnHover: false
        defaultHotClick: false
        externalPinned: root.pinned
        handleClose: true
        debugEnv: "POWER_DEBUG"
        debugColor: "#660000ff"
        onHotClicked: root.toggle()
        onCloseRequested: root.close()

        content: Column {
            id: content
            x: 12
            y: 12
            width: parent.width - 24
            spacing: 8

            Repeater {
                model: [
                    { label: "Lock", action: "lock", icon: "󰌾" },
                    { label: "Log out", action: "logout", icon: "󰍃" },
                    { label: "Restart", action: "reboot", icon: "󰜉" },
                    { label: "Shut down", action: "poweroff", icon: "󰐥" }
                ]

                delegate: Rectangle {
                    required property var modelData
                    width: content.width
                    height: 40
                    color: buttonMouse.containsMouse ? root.surfaceColor : Qt.darker(root.backgroundColor, 1.12)
                    border.color: buttonMouse.containsMouse ? root.accentColor : root.mutedColor
                    border.width: 1

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        spacing: 12

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.icon
                            color: root.accentColor
                            font.family: root.fontName
                            font.pixelSize: 18
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.label
                            color: root.textColor
                            font.family: root.fontName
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

            Text {
                visible: root.errorMessage !== ""
                width: parent.width
                text: root.errorMessage
                color: "#ff6b6b"
                font.family: root.fontName
                font.pixelSize: 11
                wrapMode: Text.Wrap
            }
        }
    }
}
