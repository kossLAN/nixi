import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets

ColumnLayout {
    id: root

    default property alias contentData: body.data
    property string title: ""
    property real contentSpacing: 0
    property real contentMargin: 4

    spacing: 6

    Layout.fillWidth: true
    Layout.preferredHeight: root.implicitHeight

    StyledText {
        id: titleLabel

        text: root.title
        color: ShellSettings.tokens.textSecondary
        font.pixelSize: ShellSettings.tokens.fontLabel
        font.weight: Font.Medium
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 0.44
        visible: titleLabel.text !== ""

        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        Layout.preferredHeight: titleLabel.visible ? titleLabel.contentHeight : 0
    }

    StyledRectangle {
        id: content

        color: ShellSettings.colors.active.base
        clip: true
        implicitHeight: body.implicitHeight + root.contentMargin * 2

        Layout.fillWidth: true
        Layout.preferredHeight: content.implicitHeight

        ColumnLayout {
            id: body
            spacing: root.contentSpacing

            anchors {
                fill: parent
                margins: root.contentMargin
            }
        }
    }
}
