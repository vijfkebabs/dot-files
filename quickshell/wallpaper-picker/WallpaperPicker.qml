import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick.Controls

Scope {
    id: root

    required property color backgroundColor
    required property color textColor
    required property color mutedColor
    required property color accentColor
    required property color surfaceColor

    readonly property string wallpaperDirectory: `${Quickshell.env("HOME")}/Documents/wallpapers`
    property bool visible: false
    property bool applying: false
    property string searchText: ""
    property string errorMessage: ""
    property string currentWallpaper: ""
    property string pendingWallpaper: ""
    property var wallpapers: []
    readonly property var filteredWallpapers: {
        const query = searchText.trim().toLowerCase();
        return query ? wallpapers.filter(path => path.toLowerCase().includes(query)) : wallpapers;
    }

    Component.onCompleted: wallpaperList.running = true

    function open() {
        visible = true;
        errorMessage = "";
        searchText = "";
        searchInput.forceActiveFocus();
        if (!wallpaperList.running)
            wallpaperList.running = true;
        if (!currentWallpaperProcess.running)
            currentWallpaperProcess.running = true;
    }

    function close() {
        visible = false;
    }

    function chooseRandom() {
        if (wallpapers.length === 0) {
            if (!wallpaperList.running)
                wallpaperList.running = true;
            return;
        }
        applyWallpaper(wallpapers[Math.floor(Math.random() * wallpapers.length)]);
    }

    function applyWallpaper(path) {
        if (applying || !path)
            return;
        pendingWallpaper = path;
        errorMessage = "";
        applying = true;
        applyProcess.command = [
            "bash", "-c",
            "set -e\nwall=\"$1\"\nawww img \"$wall\" --transition-type grow\nln -sfn -- \"$wall\" \"$HOME/.config/qutebrowser/startpage/current-wallpaper\"\nfish -c 'set -Ux WALLPAPER \"$argv[1]\"' -- \"$wall\"",
            "quickshell-wallpaper-picker", path
        ];
        applyProcess.running = true;
    }

    function loadWallpapers(output) {
        try {
            const paths = JSON.parse(output);
            if (!Array.isArray(paths))
                throw new Error("Wallpaper listing is not an array");
            wallpapers = paths;
        } catch (error) {
            errorMessage = `Could not load wallpapers: ${error}`;
        }
    }

    IpcHandler {
        target: "wallpaper"

        function toggle(): void {
            if (root.visible)
                root.close();
            else
                root.open();
        }

        function random(): void {
            root.chooseRandom();
        }
    }

    Process {
        id: wallpaperList
        command: [
            "python3", "-c",
            "import json,pathlib,sys; p=pathlib.Path(sys.argv[1]); e={'.png','.jpg','.jpeg','.webp','.gif','.bmp','.avif'}; print(json.dumps(sorted((str(f) for f in p.iterdir() if f.is_file() and not f.name.startswith('.') and f.suffix.lower() in e), key=str.casefold)))",
            root.wallpaperDirectory
        ]
        stdout: StdioCollector {
            onStreamFinished: root.loadWallpapers(text)
        }
        stderr: StdioCollector { }
        onExited: (exitCode) => {
            if (exitCode !== 0)
                root.errorMessage = "Could not read the wallpaper folder.";
        }
    }

    Process {
        id: currentWallpaperProcess
        command: ["readlink", "-f", `${Quickshell.env("HOME")}/.config/qutebrowser/startpage/current-wallpaper`]
        stdout: StdioCollector {
            onStreamFinished: root.currentWallpaper = text.trim()
        }
    }

    Process {
        id: applyProcess
        running: false
        stdout: StdioCollector { }
        stderr: StdioCollector {
            id: applyError
        }
        onExited: (exitCode) => {
            root.applying = false;
            if (exitCode === 0) {
                root.currentWallpaper = root.pendingWallpaper;
                root.visible = false;
                refreshProcess.running = true;
            } else {
                root.errorMessage = applyError.text.trim() || `Wallpaper update failed (exit ${exitCode}).`;
            }
        }
    }

    Process {
        id: refreshProcess
        command: [
            "bash", "-c",
            "set -e\nwall=\"$1\"\nwallust run \"$wall\"\nif [ -n \"$MANGO_INSTANCE_SIGNATURE\" ]; then mmsg dispatch reload_config; elif [ -n \"$HYPRLAND_INSTANCE_SIGNATURE\" ]; then hyprctl reload; fi\nswaync-client -R\nswaync-client -rs\npkill -SIGUSR2 waybar\nif pgrep -f '(^|/)qutebrowser([[:space:]]|$)' | grep -qv \"^$$ \"; then qutebrowser --target tab-silent ':config-source ~/.config/qutebrowser/config.py ;; reload -f'; fi\npywalfox update\nif pgrep -x code >/dev/null; then code -r --command wallust-theme.updateTheme; fi",
            "quickshell-wallpaper-refresh", root.pendingWallpaper
        ]
        running: false
        stderr: StdioCollector { id: refreshError }
        onExited: (exitCode) => {
            if (exitCode !== 0)
                notifyProcess.running = true;
        }
    }

    Process {
        id: notifyProcess
        command: ["notify-send", "Wallpaper changed", refreshError.text.trim() || "Some theme updates failed."]
        running: false
    }

    PanelWindow {
        id: pickerWindow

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

            Rectangle {
                anchors.fill: parent
                color: "#b8000000"

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.close()
                }
            }

            Rectangle {
                id: pickerCard
                anchors.centerIn: parent
                width: Math.min(parent.width - 64, 1320)
                height: Math.min(parent.height - 64, 900)
                radius: 16
                color: root.backgroundColor
                border.color: root.accentColor
                border.width: 1

                Keys.onEscapePressed: root.close()
                focus: root.visible

                Column {
                    anchors.fill: parent
                    anchors.margins: 22
                    spacing: 14

                    Row {
                        width: parent.width
                        height: 40
                        spacing: 12

                        Text {
                            text: "Wallpapers"
                            color: root.textColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 20
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: `${root.filteredWallpapers.length} images`
                            color: root.mutedColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Item { width: Math.max(0, parent.width - 400); height: 1 }

                        Rectangle {
                            width: 110
                            height: 34
                            radius: 7
                            color: randomMouse.containsMouse ? root.surfaceColor : "transparent"
                            border.color: root.accentColor
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                anchors.centerIn: parent
                                text: "Shuffle"
                                color: root.textColor
                                font.family: "GohuFont 14 Nerd Font Mono"
                                font.pixelSize: 11
                            }
                            MouseArea {
                                id: randomMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.chooseRandom()
                            }
                        }

                        Text {
                            text: "×"
                            color: root.mutedColor
                            font.pixelSize: 24
                            width: 30
                            horizontalAlignment: Text.AlignHCenter
                            anchors.verticalCenter: parent.verticalCenter
                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.close()
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 40
                        radius: 7
                        color: root.surfaceColor

                        TextInput {
                            id: searchInput
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            verticalAlignment: TextInput.AlignVCenter
                            color: root.textColor
                            selectionColor: root.accentColor
                            selectedTextColor: root.backgroundColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 12
                            onTextChanged: root.searchText = text
                            Keys.onEscapePressed: root.close()
                        }

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            visible: searchInput.text.length === 0
                            text: "Search wallpapers..."
                            color: root.mutedColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 12
                        }
                    }

                    Text {
                        visible: root.errorMessage !== ""
                        text: root.errorMessage
                        color: root.textColor
                        font.family: "GohuFont 14 Nerd Font Mono"
                        font.pixelSize: 11
                        wrapMode: Text.Wrap
                        width: parent.width
                    }

                    GridView {
                        id: wallpaperGrid
                        width: parent.width
                        height: parent.height - 40 - 40 - 28 - 42
                        clip: true
                        cellWidth: width / 3
                        cellHeight: 205
                        model: root.filteredWallpapers
                        boundsBehavior: Flickable.StopAtBounds

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                        }

                        delegate: Item {
                            required property string modelData
                            width: wallpaperGrid.cellWidth
                            height: wallpaperGrid.cellHeight

                            Rectangle {
                                id: tile
                                anchors.fill: parent
                                anchors.margins: 6
                                radius: 9
                                color: tileMouse.containsMouse ? root.surfaceColor : "transparent"
                                border.color: root.currentWallpaper === modelData ? root.accentColor : root.surfaceColor
                                border.width: root.currentWallpaper === modelData ? 2 : 1
                                clip: true

                                Column {
                                    anchors.fill: parent
                                    spacing: 4

                                    Image {
                                        width: parent.width
                                        height: parent.height - 30
                                        source: `file://${modelData}`
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        cache: true
                                        sourceSize.width: 500
                                        sourceSize.height: 300
                                    }

                                    Text {
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.leftMargin: 8
                                        anchors.rightMargin: 8
                                        height: 22
                                        text: modelData.substring(modelData.lastIndexOf("/") + 1)
                                        color: root.textColor
                                        font.family: "GohuFont 14 Nerd Font Mono"
                                        font.pixelSize: 10
                                        elide: Text.ElideMiddle
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }

                                MouseArea {
                                    id: tileMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: !root.applying
                                    onClicked: root.applyWallpaper(modelData)
                                }
                            }
                        }
                    }

                    Text {
                        visible: root.applying
                        text: `Applying ${root.pendingWallpaper.substring(root.pendingWallpaper.lastIndexOf("/") + 1)}…`
                        color: root.mutedColor
                        font.family: "GohuFont 14 Nerd Font Mono"
                        font.pixelSize: 11
                        width: parent.width
                    }
                }
            }
        }
    }
}
