import QtQuick
import QtQuick.Controls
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

    readonly property string controller: `${Quickshell.env("HOME")}/.config/scripts/clipboard-control`
    property bool visible: false
    property string searchText: ""
    property string errorMessage: ""
    property var entries: []
    property string confirmMode: ""
    property var confirmItem: null
    property bool closeAfterCopy: false

    readonly property var filteredEntries: {
        const query = searchText.trim().toLocaleLowerCase();
        return query
            ? entries.filter(entry => entry.preview.toLocaleLowerCase().includes(query))
            : entries;
    }

    function open() {
        visible = true;
        searchText = "";
        errorMessage = "";
        historyList.currentIndex = 0;
        searchInput.forceActiveFocus();
        refresh();
    }

    function close() {
        if (confirmMode) {
            confirmMode = "";
            confirmItem = null;
        } else {
            visible = false;
        }
    }

    function refresh() {
        if (!listProcess.running)
            listProcess.running = true;
    }

    function runAction(args, closeOnSuccess) {
        if (actionProcess.running)
            return;
        errorMessage = "";
        closeAfterCopy = closeOnSuccess || false;
        actionProcess.command = ["python3", controller, ...args];
        actionProcess.running = true;
    }

    function selectedEntry() {
        return filteredEntries[historyList.currentIndex] || null;
    }

    function copySelected() {
        const entry = selectedEntry();
        if (entry)
            runAction(["copy", entry.kind, entry.id], true);
    }

    function togglePin(entry) {
        if (!entry)
            return;
        runAction([entry.pinned ? "unpin" : "pin", entry.pinned ? entry.id : entry.sourceId], false);
    }

    function requestDelete(entry) {
        if (!entry)
            return;
        if (entry.pinned) {
            confirmItem = entry;
            confirmMode = "delete-pin";
        } else {
            runAction(["delete", entry.id], false);
        }
    }

    function confirmAction() {
        const mode = confirmMode;
        const entry = confirmItem;
        confirmMode = "";
        confirmItem = null;
        if (mode === "clear")
            runAction(["clear"], false);
        else if (mode === "delete-pin" && entry)
            runAction(["unpin", entry.id], false);
    }

    function parseEntries(output) {
        try {
            const parsed = JSON.parse(output);
            if (!Array.isArray(parsed))
                throw new Error("Clipboard list is not an array");
            entries = parsed;
            historyList.currentIndex = Math.min(historyList.currentIndex, parsed.length - 1);
        } catch (error) {
            errorMessage = `Could not read clipboard history: ${error}`;
        }
    }

    IpcHandler {
        target: "clipboard"
        function toggle(): void {
            if (root.visible)
                root.close();
            else
                root.open();
        }
    }

    Process {
        id: listProcess
        command: ["python3", root.controller, "list"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: root.parseEntries(text)
        }
        stderr: StdioCollector {
            id: listError
        }
        onExited: (exitCode) => {
            if (exitCode !== 0)
                root.errorMessage = listError.text.trim() || "Could not load clipboard history.";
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
            if (exitCode !== 0) {
                root.errorMessage = actionError.text.trim() || `Clipboard action failed (exit ${exitCode}).`;
            } else if (root.closeAfterCopy) {
                root.close();
            } else {
                root.refresh();
            }
            root.closeAfterCopy = false;
        }
    }

    Timer {
        interval: 3000
        repeat: true
        running: root.visible
        onTriggered: root.refresh()
    }

    PanelWindow {
        WlrLayershell.namespace: "clipboard-picker"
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
                id: card
                anchors.centerIn: parent
                width: Math.min(parent.width - 40, 760)
                height: Math.min(
                    parent.height - 40,
                    Math.min(700, Math.max(224, historyList.contentHeight + 160))
                )
                radius: 0
                color: root.backgroundColor
                border.color: root.accentColor
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 12

                    Row {
                        width: parent.width
                        height: 34
                        spacing: 8

                        Text {
                            id: titleText
                            text: "Clipboard history"
                            color: root.textColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 20
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            id: itemCount
                            text: `${root.filteredEntries.length} items`
                            color: root.mutedColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 11
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Item {
                            width: Math.max(
                                0,
                                parent.width
                                    - titleText.implicitWidth
                                    - itemCount.implicitWidth
                                    - clearButton.width
                                    - closeButton.width
                                    - parent.spacing * 4
                            )
                            height: 1
                        }
                        Rectangle {
                            id: clearButton
                            width: 84
                            height: 32
                            radius: 0
                            color: clearMouse.containsMouse ? root.surfaceColor : "transparent"
                            border.color: root.mutedColor
                            Text {
                                anchors.centerIn: parent
                                text: "Clear all"
                                color: root.textColor
                                font.family: "GohuFont 14 Nerd Font Mono"
                                font.pixelSize: 11
                            }
                            MouseArea {
                                id: clearMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.confirmMode = "clear"
                            }
                        }
                        Text {
                            id: closeButton
                            text: "×"
                            width: 24
                            height: 32
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            color: closeMouse.containsMouse ? root.textColor : root.mutedColor
                            font.pixelSize: 22
                            MouseArea {
                                id: closeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.close()
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 38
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
                                historyList.currentIndex = root.filteredEntries.length ? 0 : -1;
                            }
                            Keys.onEscapePressed: root.close()
                            Keys.onDownPressed: {
                                if (root.filteredEntries.length) {
                                    historyList.currentIndex = Math.max(0, historyList.currentIndex);
                                    historyList.forceActiveFocus();
                                }
                            }
                            Keys.onReturnPressed: root.copySelected()
                            Keys.onEnterPressed: root.copySelected()
                            Keys.onPressed: (event) => {
                                if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_P) {
                                    root.togglePin(root.selectedEntry());
                                    event.accepted = true;
                                } else if (event.key === Qt.Key_Delete) {
                                    root.requestDelete(root.selectedEntry());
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
                            text: "Search clipboard history..."
                            color: root.mutedColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 12
                        }
                    }

                    ListView {
                        id: historyList
                        width: parent.width
                        height: Math.min(
                            historyList.contentHeight || 64,
                            Math.max(64, parent.height - 34 - 38 - 12 - 36)
                        )
                        clip: true
                        spacing: 6
                        model: root.filteredEntries
                        currentIndex: model.length ? 0 : -1
                        keyNavigationEnabled: true
                        keyNavigationWraps: false
                        boundsBehavior: Flickable.StopAtBounds
                        activeFocusOnTab: true

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded
                            visible: historyList.contentHeight > historyList.height
                                && historyList.contentY > 0
                            contentItem: Rectangle {
                                implicitWidth: 6
                                radius: 0
                                color: root.mutedColor
                            }
                            background: Rectangle {
                                radius: 0
                                color: "transparent"
                            }
                        }

                        Keys.onEscapePressed: root.close()
                        Keys.onReturnPressed: root.copySelected()
                        Keys.onEnterPressed: root.copySelected()
                        Keys.onPressed: (event) => {
                            if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_P) {
                                root.togglePin(root.selectedEntry());
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Delete) {
                                root.requestDelete(root.selectedEntry());
                                event.accepted = true;
                            }
                        }

                        delegate: Rectangle {
                            required property var modelData
                            required property int index
                            width: historyList.width
                            height: modelData.previewImage ? 88 : 64
                            radius: 0
                            clip: true
                            color: historyList.currentIndex === index ? root.surfaceColor : Qt.darker(root.backgroundColor, 1.08)
                            border.color: historyList.activeFocus && historyList.currentIndex === index ? root.textColor : root.mutedColor
                            border.width: historyList.currentIndex === index ? 1 : 0

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    historyList.currentIndex = index;
                                    historyList.forceActiveFocus();
                                }
                                onDoubleClicked: {
                                    historyList.currentIndex = index;
                                    root.copySelected();
                                }
                            }

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 8
                                spacing: 10

                                Text {
                                    width: 24
                                    text: modelData.pinned ? "󰐃" : (modelData.mime.startsWith("image/") ? "󰋩" : "󰅍")
                                    color: modelData.pinned ? root.accentColor : root.mutedColor
                                    font.family: "GohuFont 14 Nerd Font Mono"
                                    font.pixelSize: 18
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Image {
                                    visible: Boolean(modelData.previewImage)
                                    width: visible ? 100 : 0
                                    height: 68
                                    source: visible ? `file://${modelData.previewImage}` : ""
                                    fillMode: Image.PreserveAspectFit
                                    asynchronous: true
                                    cache: true
                                    sourceSize.width: 480
                                    sourceSize.height: 240
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    width: Math.max(
                                        50,
                                        parent.width - (modelData.previewImage ? 232 : 126)
                                    )
                                    height: parent.height
                                    text: modelData.preview
                                    color: root.textColor
                                    font.family: "GohuFont 14 Nerd Font Mono"
                                    font.pixelSize: 11
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                    verticalAlignment: Text.AlignVCenter
                                }

                                Rectangle {
                                    width: 34
                                    height: 34
                                    radius: 0
                                    color: pinMouse.containsMouse ? root.surfaceColor : "transparent"
                                    anchors.verticalCenter: parent.verticalCenter
                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.pinned ? "󰌿" : "󰐃"
                                        color: modelData.pinned ? root.accentColor : root.mutedColor
                                        font.family: "GohuFont 14 Nerd Font Mono"
                                        font.pixelSize: 18
                                    }
                                    MouseArea {
                                        id: pinMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: root.togglePin(modelData)
                                    }
                                }

                                Rectangle {
                                    width: 30
                                    height: 34
                                    radius: 0
                                    color: deleteMouse.containsMouse ? root.surfaceColor : "transparent"
                                    anchors.verticalCenter: parent.verticalCenter
                                    Text {
                                        anchors.centerIn: parent
                                        text: "×"
                                        color: deleteMouse.containsMouse ? "#ff6b6b" : root.mutedColor
                                        font.pixelSize: 19
                                    }
                                    MouseArea {
                                        id: deleteMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: root.requestDelete(modelData)
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: historyList.count === 0
                            text: "No clipboard items"
                            color: root.mutedColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 12
                        }
                    }

                    Text {
                        width: parent.width
                        text: root.errorMessage
                            ? root.errorMessage
                            : "↑/↓ select · Enter copy · Delete remove · Ctrl+P pin · Esc close"
                        color: root.errorMessage ? "#ff6b6b" : root.mutedColor
                        font.family: "GohuFont 14 Nerd Font Mono"
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }
                }
            }

            Item {
                anchors.fill: parent
                z: 5
                visible: root.confirmMode !== ""
                focus: visible
                Keys.onEscapePressed: {
                    root.confirmMode = "";
                    root.confirmItem = null;
                }
                Keys.onReturnPressed: root.confirmAction()
                Keys.onEnterPressed: root.confirmAction()

                Rectangle {
                    anchors.fill: parent
                    color: "#b8000000"
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            root.confirmMode = "";
                            root.confirmItem = null;
                        }
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 40, 440)
                    height: 180
                    radius: 0
                    color: root.backgroundColor
                    border.color: root.accentColor
                    border.width: 1

                    Column {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 14
                        Text {
                            width: parent.width
                            text: root.confirmMode === "clear" ? "Clear clipboard history?" : "Delete this pinned item?"
                            color: root.textColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 17
                            font.bold: true
                        }
                        Text {
                            width: parent.width
                            text: root.confirmMode === "clear"
                                ? "This removes recent history. Your pinned items will stay saved."
                                : "This permanently removes the private saved copy."
                            color: root.mutedColor
                            font.family: "GohuFont 14 Nerd Font Mono"
                            font.pixelSize: 11
                            wrapMode: Text.Wrap
                        }
                        Row {
                            anchors.right: parent.right
                            spacing: 8
                            Rectangle {
                                width: 86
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
                                    onClicked: {
                                        root.confirmMode = "";
                                        root.confirmItem = null;
                                    }
                                }
                            }
                            Rectangle {
                                width: 86
                                height: 32
                                radius: 0
                                color: confirmMouse.containsMouse ? root.surfaceColor : root.accentColor
                                Text {
                                    anchors.centerIn: parent
                                    text: root.confirmMode === "clear" ? "Clear" : "Delete"
                                    color: root.textColor
                                    font.family: "GohuFont 14 Nerd Font Mono"
                                    font.pixelSize: 11
                                }
                                MouseArea {
                                    id: confirmMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: root.confirmAction()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
