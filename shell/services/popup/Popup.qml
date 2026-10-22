pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

Singleton {
    id: root

    property list<PopupBacker> popups: []
    readonly property PopupBacker activePopup: popups.length > 0 ? popups[popups.length - 1] : null
    readonly property bool open: activePopup !== null
    property PopupBacker shownPopup: null

    readonly property int targetPopupWidth: activePopup ? activePopup.resolvedWidth : 1
    readonly property int targetPopupHeight: activePopup ? activePopup.resolvedHeight : 1

    readonly property int popupWidth: targetPopupWidth
    readonly property int popupHeight: targetPopupHeight

    signal closed(string key)

    function addPopup(popupBacker): void {
        if (!popupBacker)
            return;

        if (root.activePopup === popupBacker)
            return;

        for (const oldPopup of root.popups.filter(p => p.popupKey === popupBacker.popupKey && p !== popupBacker))
            root.removePopup(oldPopup);

        root.popups = [...root.popups.filter(p => p !== popupBacker), popupBacker];
    }

    function close(key): void {
        key = key ?? "";

        if (key !== "") {
            root.removePopup(root.popups.find(p => p.popupKey === key));
            return;
        }

        root.removePopup(root.activePopup);
    }

    function removePopup(popupBacker): void {
        if (!popupBacker)
            return;

        if (!root.popups.includes(popupBacker))
            return;

        const closedKey = popupBacker.popupKey;

        root.popups = root.popups.filter(p => p !== popupBacker);
        root.closed(closedKey);
        popupBacker.closed();
    }

    onActivePopupChanged: {
        if (root.shownPopup && root.shownPopup !== root.activePopup) {
            root.shownPopup.visible = false;
            root.shownPopup.parent = null;
        }

        root.shownPopup = root.activePopup;

        if (root.shownPopup) {
            root.shownPopup.parent = contentHost;
            root.shownPopup.visible = true;
        }
    }

    Instantiator {
        model: [...root.popups]

        Connections {
            required property PopupBacker modelData
            target: modelData

            function onClose() {
                root.removePopup(modelData);
            }
        }
    }

    PanelWindow {
        id: popupWindow

        visible: root.open
        color: "transparent"
        exclusiveZone: 0

        WlrLayershell.namespace: "shell:popup"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        onVisibleChanged: {
            if (!visible && root.open)
                root.close(root.activePopup.popupKey);
        }

        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: 0.5
        }

        Item {
            anchors.fill: parent
            focus: true

            Keys.onEscapePressed: root.close()
        }

        RectangularShadow {
            anchors.fill: contentHost
            radius: root.activePopup?.popupRadius ?? 12
            blur: 16
            spread: 2
            offset: Qt.vector2d(0, 4)
            color: Qt.rgba(0, 0, 0, 0.45)
        }

        Item {
            id: contentHost

            implicitWidth: root.popupWidth
            implicitHeight: root.popupHeight
            width: root.popupWidth
            height: root.popupHeight
            anchors.centerIn: parent

            Component.onCompleted: {
                if (root.shownPopup) {
                    root.shownPopup.parent = contentHost;
                    root.shownPopup.visible = true;
                }
            }
        }
    }

    function init(): void {
    }
}
