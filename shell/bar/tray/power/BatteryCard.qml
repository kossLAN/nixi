import QtQuick
import Quickshell.Services.UPower

import qs.widgets

ListRow {
    id: root

    required property UPowerDevice device
    property string fallbackIcon

    icon: {
        switch (root.device?.type) {
        case UPowerDeviceType.Mouse:
            return "input-mouse";
        case UPowerDeviceType.Keyboard:
            return "input-keyboard";
        case UPowerDeviceType.Headset:
        case UPowerDeviceType.Headphones:
            return "audio-headphones";
        case UPowerDeviceType.GamingInput:
            return "input-gaming";
        case UPowerDeviceType.Phone:
            return "phone";
        case UPowerDeviceType.Tablet:
            return "tablet-symbolic";
        case UPowerDeviceType.Pen:
            return "draw-freehand";
        case UPowerDeviceType.Speakers:
            return "audio-speakers";
        default:
            return root.fallbackIcon;
        }
    }

    title: {
        if (!root.device)
            return "Unknown Device";

        const model = root.device.model;
        return model !== "" ? model : root.getDeviceTypeName();
    }

    subtitle: root.getDeviceTypeName()

    function getDeviceTypeName() {
        if (!root.device)
            return "Device";

        const typeName = UPowerDeviceType.toString(root.device.type);
        if (typeName && typeName !== "")
            return typeName;

        return "Device";
    }

    StyledText {
        text: root.device ? `${Math.round(root.device.percentage * 100)}%` : "?"
    }
}
