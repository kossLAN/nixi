import QtQuick
import qs

QtObject {
    id: root

    property list<color> swatches

    readonly property bool hasArt: swatches.length >= 4
    readonly property color fallback: ShellSettings.colors.active.window

    readonly property color topLeft: hasArt ? swatches[0] : fallback
    readonly property color topRight: hasArt ? swatches[1] : fallback
    readonly property color bottomLeft: hasArt ? swatches[2] : fallback
    readonly property color bottomRight: hasArt ? swatches[3] : fallback

    readonly property bool isLight: {
        const corners = [topLeft, topRight, bottomLeft, bottomRight];
        return corners.reduce((sum, c) => sum + luminance(c), 0) / corners.length > 0.179;
    }

    readonly property color vibrant: {
        if (!hasArt)
            return ShellSettings.colors.active.accent;

        const colorfulness = c => c.hsvSaturation * c.hsvValue;
        return Array.from(swatches).reduce((best, c) => colorfulness(c) > colorfulness(best) ? c : best);
    }

    readonly property color accent: {
        const lightness = isLight ? Math.min(vibrant.hslLightness, 0.35) : Math.max(vibrant.hslLightness, 0.65);
        return Qt.hsla(Math.max(vibrant.hslHue, 0), vibrant.hslSaturation, lightness, 1);
    }

    readonly property color text: isLight ? Qt.rgba(0, 0, 0, 0.87) : Qt.rgba(1, 1, 1, 0.93)
    readonly property color subtext: Qt.alpha(text, 0.65)
    readonly property color rail: Qt.alpha(text, 0.3)
    readonly property color hover: Qt.alpha(text, 0.12)

    function luminance(c: color): real {
        const linear = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b);
    }
}
