import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications

Rectangle {
    id: card

    required property var notification
    required property color backgroundColor
    required property color textColor
    required property color mutedColor
    required property color accentColor
    required property color greenColor
    required property color dangerColor
    required property string fontName
    property string timeText: ""
    property bool large: false

    readonly property int padding: large ? 14 : 10
    readonly property int iconSize: large ? 34 : 26
    readonly property int iconGlyphSize: large ? 20 : 15
    readonly property int contentSpacing: large ? 8 : 6
    readonly property int rowSpacing: large ? 10 : 8
    readonly property int titleSize: large ? 15 : 12
    readonly property int appNameSize: large ? 11 : 9
    readonly property int bodySize: large ? 13 : 11
    readonly property int metaSize: large ? 10 : 9
    readonly property int closeSize: large ? 24 : 20
    readonly property int closeGlyphSize: large ? 20 : 16
    readonly property int actionHeight: large ? 28 : 24
    readonly property int actionTextSize: large ? 11 : 10
    readonly property int actionPadding: large ? 20 : 16

    readonly property bool critical: notification.urgency === NotificationUrgency.Critical
    readonly property bool low: notification.urgency === NotificationUrgency.Low
    readonly property string iconSource: {
        const icon = notification.appIcon || "";
        if (icon.startsWith("file:"))
            return icon;
        if (icon.startsWith("/"))
            return "file://" + icon;
        if (icon.length > 0) {
            const resolved = Quickshell.iconPath(icon, true);
            if (resolved.length > 0)
                return resolved;
        }
        if (notification.image)
            return notification.image;
        return "";
    }

    width: parent ? parent.width : 0
    height: content.implicitHeight + padding * 2
    radius: 0
    color: cardHover.hovered ? Qt.lighter(backgroundColor, 1.45) : Qt.darker(backgroundColor, 1.25)
    border.width: 1
    border.color: critical ? dangerColor : (low ? greenColor : accentColor)

    HoverHandler { id: cardHover }

    Column {
        id: content
        x: card.padding
        y: card.padding
        width: parent.width - card.padding * 2
        spacing: card.contentSpacing

        Row {
            width: parent.width
            spacing: card.rowSpacing

            Item {
                width: card.iconSize
                height: card.iconSize
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    visible: card.iconSource === "" || iconImage.status !== Image.Ready
                    text: "\uf0f3"
                    color: card.accentColor
                    font.family: card.fontName
                    font.pixelSize: card.iconGlyphSize
                }

                IconImage {
                    id: iconImage
                    anchors.fill: parent
                    source: card.iconSource
                    asynchronous: true
                    visible: card.iconSource !== "" && status === Image.Ready
                }
            }

            Column {
                width: parent.width - card.iconSize - timeText.implicitWidth - closeButton.width - parent.spacing * 3
                anchors.verticalCenter: parent.verticalCenter
                spacing: card.large ? 3 : 2

                Text {
                    width: parent.width
                    text: card.notification.summary || card.notification.appName || "Notification"
                    color: card.textColor
                    font.family: card.fontName
                    font.pixelSize: card.titleSize
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    visible: card.notification.appName !== "" && card.notification.appName !== card.notification.summary
                    text: card.notification.appName
                    color: card.mutedColor
                    font.family: card.fontName
                    font.pixelSize: card.appNameSize
                    elide: Text.ElideRight
                }
            }

            Text {
                id: timeText
                text: card.timeText
                color: card.mutedColor
                font.family: card.fontName
                font.pixelSize: card.metaSize
                anchors.verticalCenter: parent.verticalCenter
            }

            Rectangle {
                id: closeButton
                width: card.closeSize
                height: card.closeSize
                radius: 0
                color: closeMouse.containsMouse ? card.mutedColor : "transparent"
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    text: "×"
                    color: closeMouse.containsMouse ? card.textColor : card.mutedColor
                    font.family: card.fontName
                    font.pixelSize: card.closeGlyphSize
                }

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: card.notification.dismiss()
                }
            }
        }

        Text {
            width: parent.width
            visible: card.notification.body !== ""
            text: card.notification.body
            color: card.textColor
            font.family: card.fontName
            font.pixelSize: card.bodySize
            wrapMode: Text.Wrap
        }

        Flow {
            width: parent.width
            visible: card.notification.actions.length > 0
            spacing: card.large ? 8 : 6

            Repeater {
                model: card.notification.actions
                delegate: Rectangle {
                    required property var modelData
                    width: actionLabel.implicitWidth + card.actionPadding
                    height: card.actionHeight
                    radius: 0
                    color: actionMouse.containsMouse ? card.mutedColor : "transparent"
                    border.width: 1
                    border.color: card.accentColor

                    Text {
                        id: actionLabel
                        anchors.centerIn: parent
                        text: modelData.text
                        color: card.textColor
                        font.family: card.fontName
                        font.pixelSize: card.actionTextSize
                    }

                    MouseArea {
                        id: actionMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: modelData.invoke()
                    }
                }
            }
        }
    }
}
