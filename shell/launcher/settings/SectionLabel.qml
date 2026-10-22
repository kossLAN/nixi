import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets

RowLayout {
    id: root

    property string title
    property string detail

    spacing: 6

    Layout.fillWidth: true
    Layout.leftMargin: 4
    Layout.rightMargin: 4

    StyledText {
        text: root.title
        color: ShellSettings.tokens.textSecondary
        font.pixelSize: ShellSettings.tokens.fontLabel
        font.weight: Font.Medium
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 0.44

        Layout.fillWidth: true
    }

    StyledText {
        text: root.detail
        color: ShellSettings.tokens.textSecondary
        font.pixelSize: ShellSettings.tokens.fontLabel
        visible: root.detail !== ""
    }
}
