import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications

Scope {
    id: root

    required property color backgroundColor
    required property color textColor
    required property color mutedColor
    required property color accentColor
    required property color surfaceColor
    required property color greenColor
    required property color dangerColor

    readonly property string fontName: "GohuFont 14 Nerd Font Mono"
    readonly property int barHeight: 28
    readonly property int menuPadding: 14
    readonly property int maxMenuHeight: 420
    readonly property int maxListHeight: 314
    readonly property bool debug: Quickshell.env("NOTIFICATIONS_DEBUG") === "1"

    property bool visible: false
    property bool dnd: false
    property var popups: []
    property var timestamps: ({})
    property int nowTick: 0
    property real menuContentHeight: 0
    property int menuHeight: Math.min(maxMenuHeight, Math.ceil(menuContentHeight + menuPadding * 2))

    function toggle() {
        visible = !visible;
    }

    function togglePinned() {
        if (hoverPopup.menu.visible) {
            hoverPopup.pinned = false;
            hoverPopup.menu.visible = false;
        } else {
            hoverPopup.pinned = true;
            hoverPopup.menu.visible = true;
        }
    }

    function formatTime(timestamp) {
        void nowTick;
        if (!timestamp)
            return "";
        const seconds = Math.max(0, Math.floor((Date.now() - timestamp) / 1000));
        if (seconds < 60)
            return "now";
        if (seconds < 3600)
            return Math.floor(seconds / 60) + "m";
        if (seconds < 86400)
            return Math.floor(seconds / 3600) + "h";
        return Math.floor(seconds / 86400) + "d";
    }

    function popupTimeout(notification) {
        if (notification.urgency === NotificationUrgency.Critical)
            return 0;
        if (notification.expireTimeout > 0)
            return Math.round(notification.expireTimeout);
        return notification.urgency === NotificationUrgency.Low ? 5000 : 10000;
    }

    function addPopup(notification) {
        if (popups.some(p => p.id === notification.id))
            return;
        popups = popups.concat([notification]);
    }

    function removePopup(notification) {
        if (!notification)
            return;
        const id = notification.id;
        popups = popups.filter(p => p.id !== id);
    }

    function handleNotification(notification) {
        notification.tracked = true;

        const nextTimes = Object.assign({}, timestamps);
        nextTimes[notification.id] = Date.now();
        timestamps = nextTimes;

        if (notification.lastGeneration)
            return;

        if (!dnd || notification.urgency === NotificationUrgency.Critical)
            addPopup(notification);
    }

    function clearAll() {
        const list = server.trackedNotifications.values;
        for (let i = 0; i < list.length; ++i) {
            if (list[i])
                list[i].dismiss();
        }
        popups = [];
        timestamps = {};
    }

    onDndChanged: {
        if (dnd)
            popups = popups.filter(p => p.urgency === NotificationUrgency.Critical);
    }

    IpcHandler {
        target: "notifications"
        function toggle(): void { root.togglePinned(); }
        function clear(): void { root.clearAll(); }
        function dnd(): void { root.dnd = !root.dnd; }
    }

    Timer {
        interval: 30000
        repeat: true
        running: true
        onTriggered: root.nowTick += 1
    }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        actionIconsSupported: false
        imageSupported: true
        onNotification: notification => root.handleNotification(notification)
    }

    HoverPopup {
        id: hoverPopup
        menu: root
        hotRight: 22
        hotWidth: 20
        popupWidth: 340
        popupHeight: root.menuHeight
        hold: false

        content: Column {
            id: menuContent
            x: root.menuPadding
            y: root.menuPadding
            width: parent.width - root.menuPadding * 2
            spacing: 12

            onImplicitHeightChanged: root.menuContentHeight = implicitHeight
            Component.onCompleted: root.menuContentHeight = implicitHeight

            Row {
                width: parent.width
                height: 30
                spacing: 8

                Text {
                    id: title
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Notifications"
                    color: root.textColor
                    font.family: root.fontName
                    font.pixelSize: 18
                    font.bold: true
                }

                Item {
                    width: Math.max(0, parent.width - title.implicitWidth - clearAll.width - parent.spacing * 2)
                    height: 1
                }

                Rectangle {
                    id: clearAll
                    anchors.verticalCenter: parent.verticalCenter
                    width: 78
                    height: 26
                    radius: 0
                    color: clearMouse.containsMouse ? Qt.lighter(root.greenColor, 1.15) : root.greenColor

                    Text {
                        anchors.centerIn: parent
                        text: "Clear All"
                        color: root.backgroundColor
                        font.family: root.fontName
                        font.pixelSize: 10
                    }

                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.clearAll()
                    }
                }
            }

            Row {
                width: parent.width
                height: 24
                spacing: 8

                Text {
                    id: dndLabel
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Do Not Disturb"
                    color: root.textColor
                    font.family: root.fontName
                    font.pixelSize: 12
                }

                Item {
                    width: Math.max(0, parent.width - dndLabel.implicitWidth - dndSwitch.width - parent.spacing * 2)
                    height: 1
                }

                Rectangle {
                    id: dndSwitch
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40
                    height: 20
                    radius: 0
                    color: root.dnd ? root.accentColor : "transparent"
                    border.width: 1
                    border.color: root.dnd ? root.accentColor : root.mutedColor

                    Rectangle {
                        width: 16
                        height: 16
                        y: 1
                        x: root.dnd ? parent.width - width - 2 : 2
                        radius: 0
                        color: root.dnd ? root.backgroundColor : root.mutedColor

                        Behavior on x { NumberAnimation { duration: 80 } }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.dnd = !root.dnd
                    }
                }
            }

            Flickable {
                id: listScroll
                visible: listColumn.implicitHeight > 0
                width: parent.width
                height: Math.min(listColumn.implicitHeight, root.maxListHeight)
                contentWidth: width
                contentHeight: listColumn.implicitHeight
                clip: true
                interactive: contentHeight > height
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: listColumn
                    width: listScroll.width - 6
                    spacing: 8

                    Repeater {
                        model: server.trackedNotifications

                        delegate: Item {
                            id: listDelegate
                            required property var modelData
                            width: listColumn.width
                            height: listCard.height

                            NotificationCard {
                                id: listCard
                                width: parent.width
                                notification: listDelegate.modelData
                                timeText: root.formatTime(root.timestamps[listDelegate.modelData.id])
                                backgroundColor: root.backgroundColor
                                textColor: root.textColor
                                mutedColor: root.mutedColor
                                accentColor: root.accentColor
                                greenColor: root.greenColor
                                dangerColor: root.dangerColor
                                fontName: root.fontName
                            }
                        }
                    }
                }

                Rectangle {
                    visible: listScroll.contentHeight > listScroll.height
                    width: 3
                    height: Math.max(24, listScroll.height * listScroll.height / Math.max(1, listScroll.contentHeight))
                    radius: 0
                    color: root.mutedColor
                    opacity: 0.7
                    x: listScroll.width - 4
                    y: listScroll.contentY / Math.max(1, listScroll.contentHeight - listScroll.height)
                       * Math.max(0, listScroll.height - height)
                }
            }

            Text {
                visible: server.trackedNotifications.values.length === 0
                width: parent.width
                text: "No Notifications"
                color: root.mutedColor
                font.family: root.fontName
                font.pixelSize: 11
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    PanelWindow {
        visible: root.popups.length > 0
        anchors { top: true; right: true }
        margins.top: root.barHeight
        margins.right: 4
        implicitWidth: 420
        implicitHeight: popupColumn.implicitHeight
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        Column {
            id: popupColumn
            width: parent.width
            spacing: 8

            Repeater {
                model: root.popups

                delegate: Item {
                    id: popupDelegate
                    required property var modelData
                    width: popupColumn.width
                    height: popupCard.height

                    NotificationCard {
                        id: popupCard
                        width: parent.width
                        large: true
                        notification: popupDelegate.modelData
                        timeText: root.formatTime(root.timestamps[popupDelegate.modelData.id])
                        backgroundColor: root.backgroundColor
                        textColor: root.textColor
                        mutedColor: root.mutedColor
                        accentColor: root.accentColor
                        greenColor: root.greenColor
                        dangerColor: root.dangerColor
                        fontName: root.fontName
                    }

                    Timer {
                        interval: root.popupTimeout(popupDelegate.modelData)
                        running: popupDelegate.modelData.urgency !== NotificationUrgency.Critical && interval > 0
                        onTriggered: root.removePopup(popupDelegate.modelData)
                    }

                    Connections {
                        target: popupDelegate.modelData
                        function onClosed(reason) {
                            root.removePopup(popupDelegate.modelData);
                        }
                    }
                }
            }
        }
    }
}
