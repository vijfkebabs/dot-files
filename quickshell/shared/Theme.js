.pragma library

var fontName = "GohuFont 14 Nerd Font Mono"
var musicFontName = "JetBrainsMono Nerd Font"
var barHeight = 28
var charWidth = 7.05
var closeDelay = 50

// Bar layout offsets (pixels to the right of each hover box at baseline text).
var gap = 6
var ramBaseRight = 136
var batteryBaseRight = 86
var audioBaseRight = 269
var musicBaseRight = 315

function batteryChars(battery, charging) {
    return String(battery).length - 3 + (charging ? 1 : 0);
}

function ramHotRight(battery, charging) {
    return Math.round(ramBaseRight + charWidth * batteryChars(battery, charging));
}

function ramHotWidth(ramText) {
    return Math.round(charWidth * (String(ramText).length + 3)) + 6;
}

function cpuHotWidth(cpu, temp, gpuStr, gpuTemp) {
    const cpuRowLen = String(cpu).length + String(temp).length + 3;
    const gpuRowLen = String(gpuStr).length + String(gpuTemp).length + 2;
    return Math.round(charWidth * Math.max(cpuRowLen, gpuRowLen)) + 6;
}

function audioHotRight(cpu, ramText, battery, charging) {
    return Math.round(audioBaseRight + charWidth * (
        String(cpu).length - 1
        + String(ramText).length - 3
        + batteryChars(battery, charging)));
}

function audioHotWidth(muted, volume) {
    return Math.round(12 + charWidth * (2 + (muted ? 5 : String(volume).length + 1)));
}

function musicExtraChars(muted, volume, cpu, ramText, battery, charging) {
    return (muted ? 5 : String(volume).length + 1) - 3
        + String(cpu).length + 1 - 2
        + String(ramText).length + 1 - 4
        + String(battery).length + 1 - 4
        + (charging ? 1 : 0);
}

function musicHotRight(muted, volume, cpu, ramText, battery, charging) {
    return Math.round(musicBaseRight + musicExtraChars(muted, volume, cpu, ramText, battery, charging) * charWidth);
}

function musicHotWidth(title, artist, playing) {
    return Math.round(Math.min(String(title).length + String(artist).length + (playing ? 5 : 6), 40) * charWidth);
}

function batteryHotWidth(percent, plugged) {
    return Math.round(50 + charWidth * (String(percent).length - 3 + (plugged ? 1 : 0)));
}
