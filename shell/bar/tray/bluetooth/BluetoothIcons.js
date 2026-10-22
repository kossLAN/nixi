.pragma library

function deviceIcon(name) {
    if (!name)
        return "bluetooth-active";
    if (name.startsWith("audio-headset") || name.startsWith("audio-headphones"))
        return "audio-headphones";
    if (name.startsWith("audio"))
        return "audio-speakers";
    if (name.startsWith("camera"))
        return "camera-photo";

    switch (name) {
    case "input-mouse":
    case "input-keyboard":
    case "input-gaming":
    case "phone":
    case "computer":
    case "printer":
        return name;
    case "input-tablet":
        return "tablet-symbolic";
    case "video-display":
        return "video-display-symbolic";
    default:
        return "bluetooth-active";
    }
}
