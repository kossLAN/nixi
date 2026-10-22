import QtQuick
import QtQuick.Layouts

import qs
import qs.widgets

ListRow {
    id: root

    property Component controls: Item {}

    implicitHeight: ShellSettings.tokens.rowHeader
    horizontalPadding: 8
    iconSlot: ShellSettings.tokens.iconRow

    Loader {
        active: root.controls
        sourceComponent: root.controls

        Layout.alignment: Qt.AlignVCenter
    }
}
