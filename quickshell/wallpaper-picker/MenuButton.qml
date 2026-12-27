import QtQuick

Rectangle {
    id: button

    property string label
    property color textColor
    property color hoverColor
    property string fontName
    signal activated()

    width: 30
    height: 28
    color: mouse.containsMouse ? hoverColor : "transparent"

    Text {
        anchors.centerIn: parent
        text: button.label
        color: button.textColor
        font.family: button.fontName
        font.pixelSize: 14
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: button.activated()
    }
}
