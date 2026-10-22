import QtQuick
import QtQuick.Layouts
import qs

Item {
    id: root

    default property alias content: column.data
    property alias spacing: column.spacing
    property real padding: ShellSettings.tokens.padPopup

    implicitWidth: ShellSettings.tokens.popupNarrow
    implicitHeight: column.implicitHeight + (2 * root.padding)

    ColumnLayout {
        id: column
        spacing: ShellSettings.tokens.gapRow

        anchors {
            fill: parent
            margins: root.padding
        }
    }
}
