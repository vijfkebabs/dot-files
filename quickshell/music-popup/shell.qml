import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire

ShellRoot {
    id: root

    // Position of the invisible hover area over Waybar's mpris module.
    readonly property int baseRight: 315      // offset at "35% 8% 7.9G 100%"
    readonly property real charWidth: 7.05

    // Values of the Waybar modules to the right of mpris
    property int cpu: 8
    property string ram: "7.9"
    property int battery: 100
    property bool charging: false

    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: root.sink ? [root.sink] : [] }

    // how many characters wider (or narrower) those modules are than at baseRight
    readonly property int extraChars:
        (sink?.audio?.muted ? 5 : String(Math.round((sink?.audio?.volume ?? 0) * 100)).length + 1) - 3
        + String(cpu).length + 1 - 2
        + ram.length + 1 - 4
        + String(battery).length + 1 - 4
        + (charging ? 1 : 0)

    readonly property int hotRight: Math.round(baseRight + extraChars * charWidth)
    readonly property int hotWidth: Math.round(Math.min(
        (player?.trackTitle ?? "").length + (player?.trackArtist ?? "").length
        + (playing ? 5 : 6), 40) * charWidth)

    Process {
        id: stats
        command: ["sh", "-c",
            'LC_ALL=C top -bn1 | awk \'/Cpu\\(s\\)/ {for (i=1;i<=NF;i++) if ($i=="id,") {printf "%d\\n", 100-$(i-1); exit}}\'; '
            + 'awk \'/^MemTotal/ {t=$2} /^MemAvailable/ {a=$2} END {printf "%.1f\\n", (t-a)/1048576}\' /proc/meminfo; '
            + 'cat /sys/class/power_supply/BAT*/capacity | head -n1; '
            + 'cat /sys/class/power_supply/BAT*/status | head -n1']
        stdout: StdioCollector {
            onStreamFinished: {
                const v = text.trim().split("\n");
                if (v.length < 4) return;
                root.cpu = parseInt(v[0]);
                root.ram = v[1];
                root.battery = parseInt(v[2]);
                root.charging = v[3] === "Charging" || v[3] === "Not charging";
            }
        }
    }
    Timer {
        interval: 4000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: stats.running = true
    }

    readonly property int barHeight: 28
    readonly property bool debug: Quickshell.env("MUSIC_DEBUG") === "1"

    readonly property var player: {
        const list = Mpris.players.values;
        // same player as Waybar (playerctld), otherwise whatever is playing
        return list.find(p => p.dbusName.endsWith("playerctld") && p.trackTitle)
            ?? list.find(p => p.isPlaying) ?? list[0] ?? null;
    }
    readonly property bool playing: player?.isPlaying ?? false

    property bool shown: false
    property bool overHotspot: false
    property bool overCard: false
    function updateHover() {
        if (overHotspot || overCard) {
            closeTimer.stop();
            shown = true;
        } else {
            closeTimer.restart();
        }
    }
    onOverHotspotChanged: updateHover()
    onOverCardChanged: updateHover()
    Timer { id: closeTimer; interval: 50; onTriggered: root.shown = false }

    // Wallust colors, with fallbacks
    property var pal: ({
        background: "#1f1d2e", foreground: "#e0def4",
        accent: "#ea9a97", muted: "#c4a7e7"
    })
    FileView {
        path: Quickshell.env("HOME") + "/.cache/wallust/music-widget.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try { root.pal = JSON.parse(text()); }
            catch (e) { console.warn("Bad palette file:", e); }
        }
    }

    component Control: Text {
        property int code
        signal activated()
        text: String.fromCodePoint(code)
        color: area.containsMouse ? root.pal.accent : root.pal.foreground
        opacity: enabled ? 1 : 0.35
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 26
        MouseArea {
            id: area
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            onClicked: parent.activated()
        }
    }

    // Hover area on top of the mpris module
    PanelWindow {
        visible: root.player !== null
        anchors { top: true; right: true }
        margins.right: root.hotRight
        implicitWidth: root.hotWidth
        implicitHeight: root.barHeight
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        color: root.debug ? "#66ff0000" : "transparent"

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onContainsMouseChanged: root.overHotspot = containsMouse
            // this area sits above Waybar, so clicks are handled here
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onClicked: mouse => {
                const p = root.player;
                if (!p) return;
                if (mouse.button === Qt.LeftButton && p.canTogglePlaying) p.togglePlaying();
                else if (mouse.button === Qt.MiddleButton && p.canGoPrevious) p.previous();
                else if (mouse.button === Qt.RightButton && p.canGoNext) p.next();
            }
        }
    }

    // The popup
    PanelWindow {
        visible: root.shown && root.player !== null
        onVisibleChanged: if (!visible) root.overCard = false
        anchors { top: true; right: true }
        margins.top: root.barHeight
        margins.right: Math.max(8, root.hotRight + root.hotWidth / 2 - implicitWidth / 2)
        implicitWidth: 360
        implicitHeight: 148
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 0
            color: root.pal.background
            border.width: 1
            border.color: root.pal.muted

            HoverHandler { onHoveredChanged: root.overCard = hovered }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 22

                // Record with cover art
                Item {
                    implicitWidth: 120
                    implicitHeight: 120

                    Rectangle {
                        id: disc
                        anchors.fill: parent
                        radius: width / 2
                        color: "#111014"

                        Repeater {
                            model: [110, 98, 86]
                            Rectangle {
                                required property int modelData
                                anchors.centerIn: parent
                                width: modelData; height: modelData
                                radius: width / 2
                                color: "transparent"
                                border.color: "#2b2930"
                            }
                        }

                        ClippingRectangle {
                            anchors.centerIn: parent
                            width: 76; height: 76
                            radius: width / 2
                            color: root.pal.muted
                            Image {
                                anchors.fill: parent
                                source: root.player?.trackArtUrl ?? ""
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                        }

                        Rectangle {
                            anchors.centerIn: parent
                            width: 8; height: 8; radius: 4
                            color: root.pal.background
                        }

                        FrameAnimation {
                            running: root.shown && root.playing
                            onTriggered: disc.rotation = (disc.rotation + frameTime * 40) % 360
                        }
                    }

                    // Tonearm: swings onto the record while playing
                    Rectangle {
                        x: 112; y: 6
                        width: 4; height: 66; radius: 2
                        color: root.pal.foreground
                        transformOrigin: Item.Top
                        rotation: root.playing ? 24 : -4
                        Behavior on rotation { NumberAnimation { duration: 350 } }
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            width: 10; height: 16; radius: 3
                            color: root.pal.accent
                        }
                        Rectangle {
                            x: -5; y: -5
                            width: 14; height: 14; radius: 7
                            color: root.pal.muted
                        }
                    }
                }

                // Title, artist, controls
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        Layout.fillWidth: true
                        text: root.player?.trackTitle || "Unknown title"
                        color: root.pal.foreground
                        font.pixelSize: 17
                        font.bold: true
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.player?.trackArtist ?? ""
                        color: root.pal.muted
                        font.pixelSize: 13
                        elide: Text.ElideRight
                    }
                    RowLayout {
                        Layout.topMargin: 8
                        spacing: 24
                        Control {
                            code: 0xF04AE
                            enabled: root.player?.canGoPrevious ?? false
                            onActivated: root.player.previous()
                        }
                        Control {
                            code: root.playing ? 0xF03E4 : 0xF040A
                            enabled: root.player?.canTogglePlaying ?? false
                            onActivated: root.player.togglePlaying()
                        }
                        Control {
                            code: 0xF04AD
                            enabled: root.player?.canGoNext ?? false
                            onActivated: root.player.next()
                        }
                    }
                }
            }
        }
    }
}
