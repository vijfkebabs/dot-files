import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: root

    property color lineColor: "white"
    property string source: ""
    property int serial: 0
    property int done: 0
    property bool active: false

    // emitted once every screen fully shows the new wallpaper
    signal covered()

    function play(path) {
        clearTimer.stop();
        active = false;
        source = path;
        done = 0;
        serial++;
        active = true;
    }

    function clear() {
        clearTimer.restart();
    }

    function screenDone() {
        if (++done === Quickshell.screens.length)
            covered();
    }

    // gives awww time to draw underneath before the overlay goes away
    Timer {
        id: clearTimer
        interval: 400
        onTriggered: root.active = false
    }

    Variants {
        model: root.active ? Quickshell.screens : []

        PanelWindow {
            id: win
            required property var modelData
            readonly property string runtimeDir: Quickshell.env("XDG_RUNTIME_DIR")
            readonly property string prefix: `file://${runtimeDir}/walltrace-${modelData.name}-${root.serial}`
            property bool started: false

            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "transparent"
            mask: Region {}
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.exclusionMode: ExclusionMode.Ignore

            function tryStart() {
                if (!started && orderImage.status === Image.Ready && baseImage.status === Image.Ready) {
                    started = true;
                    animation.start();
                }
            }

            Process {
                id: trace
                command: [
                    "python3",
                    `${Quickshell.env("HOME")}/Documents/dot-files/scripts/trace-wallpaper`,
                    root.source,
                    String(Math.round(win.modelData.width * win.modelData.devicePixelRatio)),
                    String(Math.round(win.modelData.height * win.modelData.devicePixelRatio)),
                    win.runtimeDir,
                    win.modelData.name,
                    String(root.serial)
                ]
                stderr: StdioCollector { }
                onExited: (exitCode) => {
                    if (exitCode === 0) {
                        orderImage.source = `${win.prefix}-order.png`;
                        baseImage.source = `${win.prefix}-base.png`;
                    } else {
                        // no trace possible: just apply the wallpaper
                        root.screenDone();
                    }
                }
            }

            Component.onCompleted: trace.running = true

            Image {
                id: orderImage
                visible: false
                cache: false
                smooth: false
                asynchronous: true
                onStatusChanged: win.tryStart()
            }

            Image {
                id: baseImage
                visible: false
                cache: false
                asynchronous: true
                onStatusChanged: win.tryStart()
            }

            ShaderEffect {
                id: effect
                anchors.fill: parent
                visible: win.started
                property var orderMap: orderImage
                property var wallpaper: baseImage
                property real draw: 0
                property real fill: 0
                property color lineColor: root.lineColor
                fragmentShader: Qt.resolvedUrl("walltrace.frag.qsb")
            }

            SequentialAnimation {
                id: animation
                NumberAnimation { target: effect; property: "draw"; from: 0; to: 1; duration: 1600 }
                NumberAnimation { target: effect; property: "fill"; from: 0; to: 1; duration: 800; easing.type: Easing.InOutCubic }
                ScriptAction { script: root.screenDone() }
            }
        }
    }
}
