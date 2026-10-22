pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets

StyledRectangle {
    id: root

    property string title: ""
    property string text: ""

    implicitWidth: content.implicitWidth + 24
    implicitHeight: content.implicitHeight + 24

    ColumnLayout {
        id: content
        spacing: 8

        anchors {
            fill: parent
            margins: 12
        }

        StyledText {
            id: titleText

            visible: root.title !== ""
            text: root.title
            font.bold: true
            font.pixelSize: ShellSettings.tokens.fontTitle

            Layout.fillWidth: true
            Layout.preferredHeight: titleText.visible ? titleText.contentHeight : 0
        }

        StyledText {
            text: root.text
            wrapMode: Text.Wrap

            Layout.fillWidth: true
        }
    }
}
