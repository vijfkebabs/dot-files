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

    readonly property string wallpaperDirectory: `${Quickshell.env("HOME")}/Pictures/wallpapers`
    property bool visible: false
    property bool applying: false
    property string searchText: ""
    property string errorMessage: ""
    property string currentWallpaper: ""
    property string pendingWallpaper: ""
    property string renameTarget: ""
    property string renameText: ""
    property var wallpapers: []
    property var wallpaperMetadata: ({})
    property string sortMode: "Name (A-Z)"
    readonly property var sortedWallpapers: {
        const paths = wallpapers.slice();
        paths.sort((left, right) => {
            const leftInfo = wallpaperMetadata[left] || {};
            const rightInfo = wallpaperMetadata[right] || {};
            const byName = left.localeCompare(right, undefined, { sensitivity: "base" });
            switch (sortMode) {
            case "Name (Z-A)":
                return -byName;
            case "Date added (newest)":
                return (rightInfo.dateAdded || 0) - (leftInfo.dateAdded || 0) || byName;
            case "Date added (oldest)":
                return (leftInfo.dateAdded || 0) - (rightInfo.dateAdded || 0) || byName;
            case "File type":
                return (leftInfo.fileType || "").localeCompare(rightInfo.fileType || "")
                    || byName;
            case "Largest":
                return (rightInfo.size || 0) - (leftInfo.size || 0) || byName;
            default:
                return byName;
            }
        });
        return paths;
    }
    readonly property var filteredWallpapers: {
        const query = searchText.trim().toLowerCase();
        const paths = sortedWallpapers;
        return query ? paths.filter(path => path.toLowerCase().includes(query)) : paths;
    }

    Component.onCompleted: wallpaperList.running = true

    function open() {
        visible = true;
        errorMessage = "";
        searchText = "";
        wallpaperGrid.currentIndex = Math.max(0, filteredWallpapers.indexOf(currentWallpaper));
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
            "set -e\nwall=\"$1\"\nawww img \"$wall\" --transition-type none\nln -sfn -- \"$wall\" \"$HOME/.config/qutebrowser/startpage/current-wallpaper\"\nfish -c 'set -Ux WALLPAPER \"$argv[1]\"' -- \"$wall\"",
            "quickshell-wallpaper-picker", path
        ];
        visible = false;
        transition.play(path);
    }

    function loadWallpapers(output) {
        try {
            const entries = JSON.parse(output);
            if (!Array.isArray(entries))
                throw new Error("Wallpaper listing is not an array");
            const metadata = {};
            wallpapers = entries.map(entry => {
                if (!entry.path || !Number.isFinite(entry.dateAdded) || !entry.fileType)
                    throw new Error("Wallpaper listing contains invalid metadata");
                metadata[entry.path] = entry;
                return entry.path;
            });
            wallpaperMetadata = metadata;
            wallpaperGrid.currentIndex = Math.max(0, filteredWallpapers.indexOf(currentWallpaper));
        } catch (error) {
            errorMessage = `Could not load wallpapers: ${error}`;
        }
    }

    function applySelectedWallpaper() {
        const path = filteredWallpapers[wallpaperGrid.currentIndex];
        if (path)
            applyWallpaper(path);
    }

    function renameSelectedWallpaper() {
        const path = filteredWallpapers[wallpaperGrid.currentIndex];
        if (path && !applying)
            beginRename(path);
    }

    function beginRename(path) {
        if (renameProcess.running)
            return;
        renameTarget = path;
        const filename = path.substring(path.lastIndexOf("/") + 1);
        const extensionIndex = filename.lastIndexOf(".");
        renameText = extensionIndex > 0 ? filename.substring(0, extensionIndex) : filename;
        errorMessage = "";
        renameInput.forceActiveFocus();
        renameInput.selectAll();
    }

    function cancelRename() {
        if (!renameProcess.running) {
            renameTarget = "";
            errorMessage = "";
            wallpaperGrid.forceActiveFocus();
        }
    }

    function submitRename() {
        if (renameProcess.running || !renameTarget)
            return;
        errorMessage = "";
        renameProcess.command = [
            "python3",
            `${Quickshell.env("HOME")}/Documents/dot-files/scripts/rename-wallpaper`,
            renameTarget,
            renameText
        ];
        renameProcess.running = true;
    }

    function finishRename(output) {
        try {
            const result = JSON.parse(output);
            if (!result.unchanged) {
                wallpapers = wallpapers
                    .map(path => path === result.old ? result.new : path);
                const metadata = Object.assign({}, wallpaperMetadata);
                if (metadata[result.old]) {
                    metadata[result.new] = metadata[result.old];
                    delete metadata[result.old];
                }
                wallpaperMetadata = metadata;
                if (currentWallpaper === result.old)
                    currentWallpaper = result.new;
                searchInput.text = "";
                searchText = "";
            }
            renameTarget = "";
            errorMessage = "";
            wallpaperGrid.currentIndex = Math.max(0, wallpapers.indexOf(result.new));
            wallpaperGrid.forceActiveFocus();
        } catch (error) {
            errorMessage = `Could not read rename result: ${error}`;
        }
    }

    WallpaperTransition {
        id: transition
        lineColor: root.accentColor
        onCovered: applyProcess.running = true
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
            "python3",
            `${Quickshell.env("HOME")}/Documents/dot-files/scripts/list-wallpapers`,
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
            transition.clear();
            if (exitCode === 0) {
                root.currentWallpaper = root.pendingWallpaper;
                refreshProcess.running = true;
            } else {
                root.visible = true;
                root.errorMessage = applyError.text.trim() || `Wallpaper update failed (exit ${exitCode}).`;
            }
        }
    }

    Process {
        id: renameProcess
        command: []
        running: false
        stdout: StdioCollector {
            onStreamFinished: root.finishRename(text)
        }
        stderr: StdioCollector {
            id: renameError
        }
        onExited: (exitCode) => {
            if (exitCode !== 0)
                root.errorMessage = renameError.text.trim() || `Wallpaper rename failed (exit ${exitCode}).`;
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
        WlrLayershell.namespace: "wallpaper-picker"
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
                radius: 0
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

                        Item { width: Math.max(0, parent.width - 560); height: 1 }

                        ComboBox {
                            id: sortSelector
                            width: 172
                            height: 34
                            anchors.verticalCenter: parent.verticalCenter
                            model: [
                                "Name (A-Z)",
                                "Name (Z-A)",
                                "Date added (newest)",
                                "Date added (oldest)",
                                "File type",
                                "Largest"
                            ]
                            currentIndex: model.indexOf(root.sortMode)
                            onActivated: root.sortMode = currentText
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 10

                            contentItem: Text {
                                leftPadding: 9
                                rightPadding: sortSelector.indicator.width + 5
                                text: sortSelector.displayText
                                color: root.textColor
                                font: sortSelector.font
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                            }
                            background: Rectangle {
                                radius: 0
                                color: root.surfaceColor
                                border.color: sortSelector.activeFocus ? root.textColor : root.mutedColor
                            }
                            popup.background: Rectangle {
                                color: root.backgroundColor
                                border.color: root.accentColor
                                radius: 0
                            }
                            delegate: ItemDelegate {
                                width: sortSelector.width
                                contentItem: Text {
                                    text: modelData
                                    color: root.textColor
                                    font: sortSelector.font
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    color: highlighted ? root.surfaceColor : "transparent"
                                }
                            }
                        }

                        Rectangle {
                            width: 110
                            height: 34
                            radius: 0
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
                        radius: 0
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
                            onTextChanged: {
                                root.searchText = text;
                                wallpaperGrid.currentIndex = 0;
                            }
                            Keys.onEscapePressed: root.close()
                            Keys.onDownPressed: {
                                if (root.filteredWallpapers.length > 0) {
                                    if (wallpaperGrid.currentIndex < 0)
                                        wallpaperGrid.currentIndex = 0;
                                    wallpaperGrid.forceActiveFocus();
                                }
                            }
                            Keys.onReturnPressed: root.applySelectedWallpaper()
                            Keys.onEnterPressed: root.applySelectedWallpaper()
                            Keys.onPressed: (event) => {
                                if (event.key === Qt.Key_F2) {
                                    root.renameSelectedWallpaper();
                                    event.accepted = true;
                                }
                            }
                            activeFocusOnTab: true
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
                        keyNavigationEnabled: true
                        keyNavigationWraps: false
                        activeFocusOnTab: true

                        Keys.onEscapePressed: root.close()
                        Keys.onReturnPressed: root.applySelectedWallpaper()
                        Keys.onEnterPressed: root.applySelectedWallpaper()
                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_F2) {
                                root.renameSelectedWallpaper();
                                event.accepted = true;
                            }
                        }

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                        }

                        delegate: Item {
                            required property string modelData
                            required property int index
                            width: wallpaperGrid.cellWidth
                            height: wallpaperGrid.cellHeight

                            Rectangle {
                                id: tile
                                anchors.fill: parent
                                anchors.margins: 6
                                radius: 0
                                color: tileMouse.containsMouse || (wallpaperGrid.activeFocus && wallpaperGrid.currentIndex === index) ? root.surfaceColor : "transparent"
                                border.color: wallpaperGrid.activeFocus && wallpaperGrid.currentIndex === index ? root.textColor : (root.currentWallpaper === modelData ? root.accentColor : root.surfaceColor)
                                border.width: (wallpaperGrid.activeFocus && wallpaperGrid.currentIndex === index) || root.currentWallpaper === modelData ? 2 : 1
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

                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 10
                                    width: 30
                                    height: 30
                                    radius: 0
                                    visible: tileMouse.containsMouse || (wallpaperGrid.activeFocus && wallpaperGrid.currentIndex === index)
                                    color: renameMouse.containsMouse ? root.accentColor : root.backgroundColor
                                    border.color: root.mutedColor
                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰏫"
                                        color: root.textColor
                                        font.family: "GohuFont 14 Nerd Font Mono"
                                        font.pixelSize: 16
                                    }
                                    MouseArea {
                                        id: renameMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: !root.applying && !renameProcess.running
                                        onClicked: root.beginRename(modelData)
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        text: root.errorMessage
                            ? root.errorMessage
                            : (root.applying
                                ? `Applying ${root.pendingWallpaper.substring(root.pendingWallpaper.lastIndexOf("/") + 1)}…`
                                : "Arrows: navigate · Enter: apply · F2: rename · Esc: close")
                        color: root.errorMessage ? "#ff6b6b" : root.mutedColor
                        font.family: "GohuFont 14 Nerd Font Mono"
                        font.pixelSize: 11
                        width: parent.width
                        elide: Text.ElideRight
                    }
                }

                Item {
                    anchors.fill: parent
                    z: 10
                    visible: root.renameTarget !== ""
                    focus: visible
                    Keys.onEscapePressed: root.cancelRename()

                    Rectangle {
                        anchors.fill: parent
                        color: "#b8000000"
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.cancelRename()
                        }
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.min(parent.width - 40, 440)
                        height: 188
                        radius: 0
                        color: root.backgroundColor
                        border.color: root.accentColor
                        border.width: 1

                        Column {
                            anchors.fill: parent
                            anchors.margins: 18
                            spacing: 12

                            Text {
                                text: "Rename wallpaper"
                                color: root.textColor
                                font.family: "GohuFont 14 Nerd Font Mono"
                                font.pixelSize: 17
                                font.bold: true
                            }

                            Rectangle {
                                width: parent.width
                                height: 38
                                radius: 0
                                color: root.surfaceColor

                                TextInput {
                                    id: renameInput
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10
                                    verticalAlignment: TextInput.AlignVCenter
                                    color: root.textColor
                                    selectionColor: root.accentColor
                                    selectedTextColor: root.backgroundColor
                                    font.family: "GohuFont 14 Nerd Font Mono"
                                    font.pixelSize: 12
                                    text: root.renameText
                                    onTextChanged: root.renameText = text
                                    Keys.onEscapePressed: root.cancelRename()
                                    Keys.onReturnPressed: root.submitRename()
                                    Keys.onEnterPressed: root.submitRename()
                                    activeFocusOnTab: true
                                }
                            }

                            Text {
                                width: parent.width
                                text: root.errorMessage || `Extension is kept: ${root.renameTarget.substring(root.renameTarget.lastIndexOf(".") + 1)}`
                                color: root.errorMessage ? "#ff6b6b" : root.mutedColor
                                font.family: "GohuFont 14 Nerd Font Mono"
                                font.pixelSize: 10
                                elide: Text.ElideRight
                            }

                            Row {
                                anchors.right: parent.right
                                spacing: 8

                                Rectangle {
                                    width: 84
                                    height: 32
                                    radius: 0
                                    color: cancelMouse.containsMouse ? root.surfaceColor : "transparent"
                                    border.color: root.mutedColor
                                    Text {
                                        anchors.centerIn: parent
                                        text: "Cancel"
                                        color: root.textColor
                                        font.family: "GohuFont 14 Nerd Font Mono"
                                        font.pixelSize: 11
                                    }
                                    MouseArea {
                                        id: cancelMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: root.cancelRename()
                                    }
                                }

                                Rectangle {
                                    width: 84
                                    height: 32
                                    radius: 0
                                    color: renameSubmitMouse.containsMouse ? root.surfaceColor : root.accentColor
                                    Text {
                                        anchors.centerIn: parent
                                        text: "Rename"
                                        color: root.textColor
                                        font.family: "GohuFont 14 Nerd Font Mono"
                                        font.pixelSize: 11
                                    }
                                    MouseArea {
                                        id: renameSubmitMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: !renameProcess.running
                                        onClicked: root.submitRename()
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
