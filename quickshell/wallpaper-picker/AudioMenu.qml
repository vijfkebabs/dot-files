import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "Theme.js" as Cfg

Scope {
    id: root

    required property color backgroundColor
    required property color textColor
    required property color mutedColor
    required property color accentColor
    required property color surfaceColor

    readonly property string controller: `${Quickshell.env("HOME")}/dot-files/scripts/audio-control`
    readonly property string fontName: Cfg.fontName
    property bool visible: false
    property bool pinned: false        // opened by click or IPC: stays open
    property int volume: 0
    property bool muted: false
    property string defaultSink: ""
    property var sinks: []
    property string errorMessage: ""

    // ---- position of the hover box over Waybar's volume module ----
    required property int cpu
    required property string ram
    required property int battery
    required property bool charging

    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: root.sink ? [root.sink] : [] }
    readonly property int liveVolume: Math.round((sink?.audio?.volume ?? 0) * 100)

    readonly property int hotRight: Cfg.audioHotRight(cpu, ram, battery, charging)
    // icon + space + "35%" or "muted"
    readonly property int hotWidth: Cfg.audioHotWidth(sink?.audio?.muted ?? false, liveVolume)

    property bool dragging: false
    onVisibleChanged: if (!visible) { pinned = false; dragging = false; }

    function toggle() {
        if (visible && pinned) {
            visible = false;
        } else {
            pinned = true;
            visible = true;
            errorMessage = "";
            refresh();
        }
    }

    // ---- audio ----
    function refresh() {
        if (!statusProcess.running)
            statusProcess.running = true;
    }

    function updateStatus(output) {
        try {
            const state = JSON.parse(output);
            sinks = state.sinks;
            defaultSink = state.defaultSink;
            const active = sinks.find(s => s.name === defaultSink);
            if (active && !dragging) {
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
        function toggle(): void { root.toggle(); }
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
        stdout: StdioCollector { onStreamFinished: root.updateStatus(text) }
        stderr: StdioCollector { id: statusError }
        onExited: (exitCode) => {
            if (exitCode !== 0)
                root.errorMessage = statusError.text.trim() || "Could not read audio status.";
        }
    }

    Process {
        id: actionProcess
        stderr: StdioCollector { id: actionError }
        onExited: (exitCode) => {
            if (exitCode !== 0)
                root.errorMessage = actionError.text.trim() || `Audio action failed (exit ${exitCode}).`;
            root.refresh();
        }
    }

    HoverPopup {
        menu: root
        hotRight: root.hotRight
        hotWidth: root.hotWidth
        popupWidth: 340
        popupHeight: content.implicitHeight + 28
        alignToHotspot: true
        useToggleOnHover: false
        defaultHotClick: false
        externalPinned: root.pinned
        keepOpen: root.dragging
        debugEnv: "AUDIO_DEBUG"
        debugColor: "#6600ff00"
        onHotClicked: root.toggle()
        onHotWheel: wheel => {
            root.volume = root.liveVolume;
            root.changeVolume(wheel.angleDelta.y > 0 ? 2 : -2);
        }
        onHoverOpened: {
            root.errorMessage = "";
            root.refresh();
        }

        content: Column {
            id: content
            x: 14
            y: 14
            width: parent.width - 28
            spacing: 10

            Item {
                width: parent.width
                height: 28
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: `${root.muted ? "󰝟" : "󰕾"}  ${root.volume}%${root.muted ? " · muted" : ""}`
                    color: root.textColor
                    font.family: root.fontName
                    font.pixelSize: 15
                }
                MenuButton {
                    textColor: root.textColor; hoverColor: root.surfaceColor; fontName: root.fontName
                    anchors.right: parent.right
                    width: 70
                    label: root.muted ? "Unmute" : "Mute"
                    onActivated: root.runCommand(["mute"])
                }
            }

            Row {
                width: parent.width
                height: 28
                spacing: 8

                MenuButton {
                    textColor: root.textColor; hoverColor: root.surfaceColor; fontName: root.fontName
                    label: "−"; onActivated: root.changeVolume(-5)
                }

                Item {
                    width: parent.width - 76
                    height: parent.height
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 8
                        color: root.surfaceColor
                    }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * Math.min(root.volume, 150) / 150
                        height: 8
                        color: root.accentColor
                    }
                    MouseArea {
                        anchors.fill: parent
                        function setFromPointer(x) {
                            root.volume = Math.round(Math.max(0, Math.min(1, x / width)) * 150);
                        }
                        onPressed: mouse => { root.dragging = true; setFromPointer(mouse.x); }
                        onPositionChanged: mouse => { if (pressed) setFromPointer(mouse.x); }
                        onReleased: {
                            root.runCommand(["volume", String(root.volume)]);
                            root.dragging = false;
                        }
                        onCanceled: root.dragging = false
                    }
                }

                MenuButton {
                    textColor: root.textColor; hoverColor: root.surfaceColor; fontName: root.fontName
                    label: "+"; onActivated: root.changeVolume(5)
                }
            }

            Text {
                text: "Output device"
                color: root.mutedColor
                font.family: root.fontName
                font.pixelSize: 12
            }

            Repeater {
                model: root.sinks
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool active: modelData.name === root.defaultSink
                    width: content.width
                    height: 36
                    color: active ? root.surfaceColor : Qt.darker(root.backgroundColor, 1.08)
                    border.color: active ? root.accentColor : root.mutedColor
                    border.width: 1

                    Text {
                        anchors.fill: parent
                        anchors.margins: 10
                        verticalAlignment: Text.AlignVCenter
                        text: (modelData.name.toLowerCase().includes("bluez") ? "󰋋  " : "󰓃  ")
                            + modelData.description
                        color: root.textColor
                        font.family: root.fontName
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.runCommand(["sink", modelData.name])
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
