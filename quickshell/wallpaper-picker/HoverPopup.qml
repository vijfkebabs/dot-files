import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    id: hover

    required property var menu
    property int hotRight
    property int hotWidth
    property int popupWidth
    property int popupHeight
    property bool hold: false    // keep open and take the keyboard (password entry)
    property alias content: card.data

    property bool pinned: false
    property bool overHot: false
    property bool overCard: false

    function update() {
        if (overHot || overCard) {
            closeTimer.stop();
            if (overHot && !menu.visible)
                menu.toggle();
        } else {
            closeTimer.restart();
        }
    }
    onOverHotChanged: update()
    onOverCardChanged: update()

    Timer {
        id: closeTimer
        interval: 50
        onTriggered: if (!hover.pinned && !hover.hold && !hover.overHot && !hover.overCard)
            hover.menu.visible = false
    }

    Connections {
        target: hover.menu
        function onVisibleChanged() {
            if (!hover.menu.visible) {
                hover.pinned = false;
                hover.overCard = false;
            }
        }
    }

    // Invisible hover area on top of the Waybar icon
    PanelWindow {
        anchors { top: true; right: true }
        margins.right: hover.hotRight
        implicitWidth: hover.hotWidth
        implicitHeight: 28
        color: Quickshell.env("HOVER_DEBUG") === "1" ? "#6600ffff" : "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onContainsMouseChanged: hover.overHot = containsMouse
            onClicked: {
                if (hover.pinned) {
                    hover.menu.visible = false;
                } else {
                    hover.pinned = true;
                    if (!hover.menu.visible)
                        hover.menu.toggle();
                }
            }
        }
    }

    PanelWindow {
        visible: hover.menu.visible
        anchors { top: true; right: true }
        margins.top: 28
        margins.right: 4
        implicitWidth: hover.popupWidth
        implicitHeight: hover.popupHeight
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: hover.hold ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Rectangle {
            id: card
            anchors.fill: parent
            color: hover.menu.backgroundColor
            border.color: hover.menu.accentColor
            border.width: 1
            Keys.onEscapePressed: hover.menu.visible = false
            HoverHandler { onHoveredChanged: hover.overCard = hovered }
        }
    }
}
