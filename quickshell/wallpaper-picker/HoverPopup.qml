import QtQuick
import Quickshell
import Quickshell.Wayland
import "Theme.js" as Cfg

Scope {
    id: hover

    required property var menu
    property int hotRight
    property int hotWidth
    property int popupWidth
    property real popupHeight
    property bool hold: false    // keep open and take the keyboard (password entry)
    property bool centered: false // hot area and popup centered horizontally (bar clock)
    property bool hotOverlay: true // false when hover is tracked externally so clicks pass through
    property alias content: card.data

    // Optional behaviour, defaults match the original hover popup.
    property bool alignToHotspot: false   // popup centered under hot area, clamped to 8px
    property bool useToggleOnHover: true  // hover opens via menu.toggle()
    property bool defaultHotClick: true   // click toggles pinned state
    property bool cardClickEnabled: false // content/background click emits cardClicked
    property bool handleClose: false      // close timer emits closeRequested instead of hiding
    property bool externalPinned: false   // menu owns the pinned flag
    property bool keepOpen: false         // extra reason not to auto-close (e.g. dragging)
    property string debugEnv: "HOVER_DEBUG"
    property color debugColor: "#6600ffff"
    property int hotButtons: Qt.LeftButton
    property bool popupEnabled: true

    property bool pinned: false
    property bool overHot: false
    property bool overCard: false
    readonly property bool isPinned: pinned || externalPinned

    signal hotClicked(var mouse)
    signal hotWheel(var wheel)
    signal cardClicked(var mouse)
    signal hoverOpened()
    signal closeRequested()

    function update() {
        if (overHot || overCard || hover.keepOpen) {
            closeTimer.stop();
            if (overHot && !menu.visible) {
                if (hover.useToggleOnHover) {
                    menu.toggle();
                } else {
                    menu.visible = true;
                    hover.hoverOpened();
                }
            }
        } else if (!isPinned) {
            closeTimer.restart();
        }
    }
    onOverHotChanged: update()
    onOverCardChanged: update()
    onKeepOpenChanged: update()
    onExternalPinnedChanged: update()
    onPopupEnabledChanged: {
        if (!popupEnabled)
            overCard = false;
        update();
    }

    Timer {
        id: closeTimer
        interval: Cfg.closeDelay
        onTriggered: {
            if (!hover.isPinned && !hover.hold && !hover.overHot && !hover.overCard && !hover.keepOpen) {
                if (hover.handleClose)
                    hover.closeRequested();
                else
                    hover.menu.visible = false;
            }
        }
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
        visible: hover.hotOverlay
        anchors {
            top: true
            left: hover.centered
            right: !hover.centered
        }
        margins.left: hover.centered ? Math.max(0, Math.round(((screen ? screen.width : 0) - hover.hotWidth) / 2)) : 0
        margins.right: hover.centered ? 0 : hover.hotRight
        implicitWidth: hover.hotWidth
        implicitHeight: Cfg.barHeight
        color: Quickshell.env(hover.debugEnv) === "1" ? hover.debugColor : "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: hover.hotButtons
            onContainsMouseChanged: hover.overHot = containsMouse
            onClicked: mouse => {
                if (hover.defaultHotClick) {
                    if (hover.pinned) {
                        hover.menu.visible = false;
                    } else {
                        hover.pinned = true;
                        if (!hover.menu.visible)
                            hover.menu.toggle();
                    }
                }
                hover.hotClicked(mouse);
            }
            onWheel: wheel => hover.hotWheel(wheel)
        }
    }

    PanelWindow {
        visible: hover.menu.visible && hover.popupEnabled
        anchors {
            top: true
            left: hover.centered
            right: !hover.centered
        }
        margins.top: Cfg.barHeight
        margins.left: hover.centered ? Math.max(0, Math.round(((screen ? screen.width : 0) - hover.popupWidth) / 2)) : 0
        margins.right: hover.centered ? 0 : (hover.alignToHotspot
            ? Math.max(8, hover.hotRight + hover.hotWidth / 2 - hover.popupWidth / 2)
            : 4)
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
            MouseArea {
                anchors.fill: parent
                z: -1
                enabled: hover.cardClickEnabled
                acceptedButtons: Qt.LeftButton
                onClicked: mouse => hover.cardClicked(mouse)
            }
        }
    }
}
