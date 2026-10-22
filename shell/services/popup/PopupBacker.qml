import QtQuick

Item {
    id: root

    visible: false
    width: resolvedWidth
    height: resolvedHeight
    implicitWidth: contentItem.implicitWidth
    implicitHeight: contentItem.implicitHeight

    readonly property int resolvedWidth: {
        const naturalWidth = root.implicitWidth || 1;
        const maximum = Math.max(root.minimumWidth, root.maximumWidth);
        return Math.min(maximum, Math.max(root.minimumWidth, naturalWidth));
    }

    readonly property int resolvedHeight: {
        const naturalHeight = root.implicitHeight || 1;
        const minimum = root.minimumHeight || 1;
        const maximum = root.maximumHeight || Math.max(minimum, naturalHeight);
        return Math.min(maximum, Math.max(minimum, naturalHeight));
    }

    readonly property alias contentItem: contentItem
    default property alias data: contentItem.data

    Item {
        id: contentItem

        anchors.fill: parent
        implicitWidth: children[0]?.implicitWidth ?? 100
        implicitHeight: children[0]?.implicitHeight ?? 100
    }

    property string popupKey: ""
    property string title: popupKey
    property bool show: false
    property int minimumWidth: 0
    property int maximumWidth: 480
    property int minimumHeight: 0
    property int maximumHeight: 0
    property int popupRadius: 12
    property bool movable: true

    signal close
    signal closed

    onShowChanged: {
        if (show) {
            Popup.addPopup(root);
        } else {
            Popup.removePopup(root);
        }
    }

    Component.onCompleted: {
        if (root.show) {
            Popup.addPopup(root);
        }
    }

    Component.onDestruction: Popup.removePopup(root)
}
