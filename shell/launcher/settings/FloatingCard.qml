import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import qs
import qs.widgets

Item {
    id: root

    default property alias contentData: body.data
    property real padding: 12

    implicitHeight: body.implicitHeight + (2 * root.padding)

    RectangularShadow {
        anchors.fill: surface
        radius: surface.radius
        blur: 16
        spread: 2
        color: Qt.rgba(0, 0, 0, 0.5)
    }

    StyledRectangle {
        id: surface
        color: ShellSettings.colors.active.base
        anchors.fill: parent
    }

    ColumnLayout {
        id: body
        spacing: 6

        anchors {
            fill: parent
            margins: root.padding
        }
    }
}
