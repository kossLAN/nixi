pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets

Item {
    id: root

    property alias model: repeater.model
    property alias delegate: repeater.delegate
    property string emptyText

    readonly property bool previewsReady: {
        if (repeater.count !== root.model?.length)
            return false;

        for (let i = 0; i < repeater.count; i++) {
            if (!((repeater.itemAt(i) as SharePickerTile)?.previewReady ?? false))
                return false;
        }

        return true;
    }

    implicitHeight: Math.max(grid.implicitHeight, emptyLabel.implicitHeight)

    StyledText {
        id: emptyLabel
        visible: repeater.count === 0
        text: root.emptyText
        color: ShellSettings.tokens.textSecondary
        anchors.centerIn: parent
    }

    Flickable {
        clip: true
        contentWidth: width
        contentHeight: grid.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
        anchors.fill: parent

        GridLayout {
            id: grid
            columns: 3
            columnSpacing: 4
            rowSpacing: 4
            anchors.horizontalCenter: parent.horizontalCenter

            Repeater {
                id: repeater
            }
        }
    }
}
