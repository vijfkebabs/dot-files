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

    // Hover box over Waybar's power icon (the last module, so it never moves)
    readonly property int hotRight: 0
    readonly property int hotWidth: 22
    readonly property int barHeight: 28
    readonly property bool debug: Quickshell.env("POWER_DEBUG") === "1"

    property bool visible: false
    property bool pinned: false        // opened by click or IPC: stays open
    property string errorMessage: ""
    property var actionCommand: []
    property bool overHotspot: false
    property bool overCard: false

    function updateHover() {
        if (overHotspot || overCard) {
            closeTimer.stop();
            if (overHotspot)
                visible = true;
        } else if (!pinned) {
            closeTimer.restart();
        }
    }
    onOverHotspotChanged: updateHover()
    onOverCardChanged: updateHover()
    onVisibleChanged: if (!visible) { pinned = false; overCard = false; }
    Timer { id: closeTimer; interval: 50; onTriggered: root.close() }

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

    // Invisible hover area on top of the power icon
    PanelWindow {
        anchors { top: true; right: true }
        margins.right: root.hotRight
        implicitWidth: root.hotWidth
        implicitHeight: root.barHeight
        color: root.debug ? "#660000ff" : "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onContainsMouseChanged: root.overHotspot = containsMouse
            onClicked: root.toggle()
        }
    }

    // The popup
    PanelWindow {
        visible: root.visible
        anchors { top: true; right: true }
        margins.top: root.barHeight
        margins.right: 4
        implicitWidth: 200
        implicitHeight: content.implicitHeight + 24
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        Rectangle {
            anchors.fill: parent
            color: root.backgroundColor
            border.color: root.accentColor
            border.width: 1

            HoverHandler { onHoveredChanged: root.overCard = hovered }

            Column {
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
                                font.family: "GohuFont 14 Nerd Font Mono"
                                font.pixelSize: 18
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.label
                                color: root.textColor
                                font.family: "GohuFont 14 Nerd Font Mono"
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
                    font.family: "GohuFont 14 Nerd Font Mono"
                    font.pixelSize: 11
                    wrapMode: Text.Wrap
                }
            }
        }
    }
}
