import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root

    property color clockText: "#EDA3FF"
    property color clockMuted: "#9B54CE"
    property color clockAccent: "#7C44C5"

    function updateTheme(css) {
        function color(name, fallback) {
            const match = css.match(new RegExp("@define-color\\s+" + name + "\\s+(#[0-9A-Fa-f]{6})\\s*;"));
            return match ? match[1] : fallback;
        }

        clockText = color("text", clockText);
        clockMuted = color("overlay0", clockMuted);
        clockAccent = color("blue", clockAccent);
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.config/waybar/wallust/colors-waybar.css`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.updateTheme(text())
    }

    DesktopClock {
        textColor: root.clockText
        mutedColor: root.clockMuted
        accentColor: root.clockAccent
    }
}
