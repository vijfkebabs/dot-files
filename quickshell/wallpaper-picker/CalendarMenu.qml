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
    readonly property int cellHeight: 19
    readonly property int cardPadding: 12
    readonly property int clockHotWidth: 150
    readonly property int clockHotHeight: Cfg.barHeight

    readonly property var weekdayShort: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    readonly property var monthShort: [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun",
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ]
    readonly property var monthLong: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]
    readonly property var weekdayHead: ["M", "T", "W", "T", "F", "S", "S"]

    property bool visible: false
    property var now: new Date()

    readonly property int year: now.getFullYear()
    readonly property int month: now.getMonth()
    readonly property int day: now.getDate()
    readonly property int weekday: now.getDay()

    readonly property string weekdayName: weekdayShort[weekday]
    readonly property string monthNameShort: monthShort[month]
    readonly property string monthNameLong: monthLong[month].toUpperCase()
    readonly property string dayText: twoDigits(day)
    readonly property var cells: buildCells()

    function twoDigits(value) {
        return value.toString().padStart(2, "0");
    }

    function buildCells() {
        const first = new Date(year, month, 1);
        const offset = (first.getDay() + 6) % 7; // Monday first
        const count = new Date(year, month + 1, 0).getDate();
        const rows = Math.ceil((offset + count) / 7);
        const out = [];
        for (let i = 0; i < rows * 7; ++i) {
            const d = i - offset + 1;
            out.push({
                day: d >= 1 && d <= count ? d : 0,
                today: d === day
            });
        }
        return out;
    }

    function toggle() {
        visible = !visible;
        if (visible)
            now = new Date();
    }

    function togglePinned() {
        if (hoverPopup.pinned) {
            hoverPopup.pinned = false;
            visible = false;
        } else {
            hoverPopup.pinned = true;
            visible = true;
        }
    }

    IpcHandler {
        target: "calendar"
        function toggle(): void { root.togglePinned(); }
    }

    onVisibleChanged: {
        if (visible)
            now = new Date();
    }

    // Cursor polling instead of an overlay surface so clock clicks still reach Waybar.
    Process {
        id: cursorHover
        command: [
            "python3", "-u",
            `${Quickshell.env("HOME")}/.config/quickshell/wallpaper-picker/clock-hover.py`,
            String(root.clockHotWidth),
            String(root.clockHotHeight)
        ]
        running: true
        stdout: SplitParser {
            onRead: data => {
                hoverPopup.overHot = data.trim() === "1";
            }
        }
    }

    // Wall-clock aligned tick keeps time and date correct after midnight and suspend.
    Timer {
        interval: Math.max(1, 1000 - new Date().getMilliseconds())
        repeat: false
        running: true
        onTriggered: {
            root.now = new Date();
            interval = Math.max(1, 1000 - root.now.getMilliseconds());
            start();
        }
    }

    HoverPopup {
        id: hoverPopup
        menu: root
        centered: true
        hotOverlay: false
        hotWidth: root.clockHotWidth
        popupWidth: 360
        popupHeight: Math.ceil(Math.max(
            leftColumn ? leftColumn.implicitHeight : 0,
            rightColumn ? rightColumn.implicitHeight : 0
        ) + root.cardPadding * 2)
        hold: false

        content: Item {
            anchors.fill: parent
            anchors.margins: root.cardPadding

            Column {
                id: leftColumn
                width: 116
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 7

                    Text {
                        text: root.weekdayName
                        color: root.accentColor
                        font.family: root.fontName
                        font.pixelSize: 20
                    }

                    Text {
                        text: root.monthNameShort
                        color: root.mutedColor
                        font.family: root.fontName
                        font.pixelSize: 20
                    }
                }

                Text {
                    width: leftColumn.width
                    horizontalAlignment: Text.AlignHCenter
                    text: root.dayText
                    color: root.textColor
                    font.family: root.fontName
                    font.pixelSize: 98
                }
            }

            Rectangle {
                id: divider
                anchors.left: leftColumn.right
                anchors.leftMargin: 12
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 1
                color: root.surfaceColor
            }

            Column {
                id: rightColumn
                anchors.left: divider.right
                anchors.leftMargin: 12
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Text {
                    width: parent.width
                    text: root.monthNameLong
                    color: root.accentColor
                    font.family: root.fontName
                    font.pixelSize: 14
                }

                Row {
                    width: parent.width

                    Repeater {
                        model: root.weekdayHead

                        Text {
                            required property string modelData
                            width: rightColumn.width / 7
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData
                            color: root.mutedColor
                            font.family: root.fontName
                            font.pixelSize: 11
                        }
                    }
                }

                Grid {
                    id: dayGrid
                    width: parent.width
                    columns: 7

                    Repeater {
                        model: root.cells

                        Item {
                            required property var modelData
                            width: dayGrid.width / 7
                            height: root.cellHeight

                            Rectangle {
                                visible: modelData.today
                                anchors.centerIn: parent
                                width: 18
                                height: 18
                                radius: 9
                                color: root.accentColor
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: modelData.day > 0
                                text: modelData.day > 0 ? String(modelData.day) : ""
                                color: modelData.today ? root.backgroundColor : root.textColor
                                font.family: root.fontName
                                font.pixelSize: 12
                            }
                        }
                    }
                }
            }
        }
    }
}
