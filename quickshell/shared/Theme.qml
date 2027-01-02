import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    property color barBase: "#111019"
    property color barText: "#EDA3FF"
    property color barMuted: "#9B54CE"
    property color barAccent: "#7C44C5"
    property color barSurface: "#211b28"
    property color barGreen: "#205D36"
    property color barRed: "#7A817D"
    property color musicBorder: "#7C44C5"

    property var musicPal: ({
        background: "#1f1d2e", foreground: "#e0def4",
        accent: "#ea9a97", muted: "#c4a7e7"
    })

    function updateTheme(css) {
        function color(name, fallback) {
            const match = css.match(new RegExp("@define-color\\s+" + name + "\\s+(#[0-9A-Fa-f]{6})\\s*;"));
            return match ? match[1] : fallback;
        }

        barBase = color("base", barBase);
        barText = color("text", barText);
        barMuted = color("overlay0", barMuted);
        barAccent = color("blue", barAccent);
        barGreen = color("green", barGreen);
        barRed = color("red", barRed);
        barSurface = Qt.rgba(
            barBase.r * 0.9 + barText.r * 0.1,
            barBase.g * 0.9 + barText.g * 0.1,
            barBase.b * 0.9 + barText.b * 0.1,
            1
        );

        const border = css.match(/@define-color\s+blue\s+(#[0-9A-Fa-f]{6})/);
        if (border)
            musicBorder = border[1];
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.config/waybar/wallust/colors-waybar.css`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.updateTheme(text())
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.cache/wallust/music-widget.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try { root.musicPal = JSON.parse(text()); }
            catch (e) { console.warn("Bad palette file:", e); }
        }
    }
}
