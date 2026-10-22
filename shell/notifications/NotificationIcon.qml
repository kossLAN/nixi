pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets

import qs
import qs.widgets

Item {
    id: root

    property string imageSource: ""
    property string appIconSource: ""
    property string glyph: ""

    readonly property bool hasImage: imageSource !== ""
    readonly property bool hasAppIcon: appIconSource !== ""

    visible: hasImage || hasAppIcon || glyph !== ""
    implicitWidth: 36
    implicitHeight: 36

    ClippingRectangle {
        visible: root.hasImage || !root.hasAppIcon
        anchors.fill: parent
        radius: width / 2
        color: root.hasImage ? "transparent" : ShellSettings.colors.active.light

        Image {
            visible: root.hasImage
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            source: root.imageSource
            sourceSize.width: width
            sourceSize.height: height
        }

        StyledIcon {
            visible: !root.hasImage
            icon: root.glyph
            anchors.centerIn: parent
        }
    }

    IconImage {
        visible: !root.hasImage && root.hasAppIcon
        anchors.fill: parent
        source: root.appIconSource
    }

    IconImage {
        visible: root.hasImage && root.hasAppIcon
        implicitSize: 18
        source: root.appIconSource

        anchors {
            right: parent.right
            bottom: parent.bottom
            rightMargin: -4
            bottomMargin: -4
        }
    }
}
