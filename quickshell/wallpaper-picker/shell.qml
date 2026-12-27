import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root

    property color barBase: "#111019"
    property color barText: "#EDA3FF"
    property color barMuted: "#9B54CE"
    property color barAccent: "#7C44C5"
    property color barSurface: "#211b28"

    function updateTheme(css) {
        function color(name, fallback) {
            const match = css.match(new RegExp("@define-color\\s+" + name + "\\s+(#[0-9A-Fa-f]{6})\\s*;"));
            return match ? match[1] : fallback;
        }

        barBase = color("base", barBase);
        barText = color("text", barText);
        barMuted = color("overlay0", barMuted);
        barAccent = color("blue", barAccent);
        barSurface = Qt.rgba(
            barBase.r * 0.9 + barText.r * 0.1,
            barBase.g * 0.9 + barText.g * 0.1,
            barBase.b * 0.9 + barText.b * 0.1,
            1
        );
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.config/waybar/wallust/colors-waybar.css`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.updateTheme(text())
    }

    WallpaperPicker {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }

    PowerMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }

    BluetoothMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }

    WifiMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }

    AudioMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }
    BatteryMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }
    StatsMenu {
        backgroundColor: root.barBase
        textColor: root.barText
        mutedColor: root.barMuted
        accentColor: root.barAccent
        surfaceColor: root.barSurface
    }
}
