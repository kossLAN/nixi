import QtQuick
import qs

Rectangle {
    id: root
    radius: ShellSettings.tokens.radiusSurface
    color: ShellSettings.colors.active.window

    border {
        width: 1
        color: ShellSettings.colors.active.light
    }
}
