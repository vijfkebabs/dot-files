import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import "Theme.js" as Cfg

ShellRoot {
    id: root

    Theme { id: theme }
    Stats { id: stats }

    readonly property var pal: theme.musicPal
    readonly property color backgroundColor: pal.background
    readonly property color accentColor: theme.musicBorder

    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: root.sink ? [root.sink] : [] }

    readonly property var player: {
        const list = Mpris.players.values;
        // same player as Waybar (playerctld), otherwise whatever is playing
        return list.find(p => p.dbusName.endsWith("playerctld") && p.trackTitle)
            ?? list.find(p => p.isPlaying) ?? list[0] ?? null;
    }
    readonly property bool playing: player?.isPlaying ?? false

    // Position of the invisible hover area over Waybar's mpris module.
    readonly property int hotRight: Cfg.musicHotRight(
        sink?.audio?.muted ?? false,
        Math.round((sink?.audio?.volume ?? 0) * 100),
        stats.cpu, stats.ram, stats.battery, stats.charging)
    readonly property int hotWidth: Cfg.musicHotWidth(
        player?.trackTitle ?? "", player?.trackArtist ?? "", playing)

    property bool visible: false

    function handleHotClick(mouse) {
        const p = root.player;
        if (!p) return;
        if (mouse.button === Qt.LeftButton && p.canTogglePlaying) p.togglePlaying();
        else if (mouse.button === Qt.MiddleButton && p.canGoPrevious) p.previous();
        else if (mouse.button === Qt.RightButton && p.canGoNext) p.next();
    }

    component Control: Text {
        property int code
        signal activated()
        text: String.fromCodePoint(code)
        color: area.containsMouse ? root.pal.accent : root.pal.foreground
        opacity: enabled ? 1 : 0.35
        font.family: Cfg.musicFontName
        font.pixelSize: 26
        MouseArea {
            id: area
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            onClicked: parent.activated()
        }
    }

    HoverPopup {
        menu: root
        hotRight: root.hotRight
        hotWidth: root.hotWidth
        popupWidth: 360
        popupHeight: 148
        alignToHotspot: true
        useToggleOnHover: false
        defaultHotClick: false
        hotButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        hotOverlay: root.player !== null
        popupEnabled: root.player !== null
        debugEnv: "MUSIC_DEBUG"
        debugColor: "#66ff0000"
        onHotClicked: mouse => root.handleHotClick(mouse)

        content: RowLayout {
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
                        running: root.visible && root.playing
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
