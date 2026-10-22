pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.bar
import qs.notifications

ListView {
    id: root
    spacing: 4

    required property PopupItem menu

    property var expandedGroups: ({})

    function setExpanded(key: string, expanded: bool) {
        if (!!root.expandedGroups[key] === expanded)
            return;

        const groups = Object.assign({}, root.expandedGroups);

        if (expanded)
            groups[key] = true;
        else
            delete groups[key];

        root.expandedGroups = groups;
    }

    function clearNotifications() {
        const keys = [...root.model.values];
        const stacks = keys.map((_, i) => root.itemAtIndex(i));
        let order = 0;

        keys.forEach((key, i) => {
            if (stacks[i])
                stacks[i].dismiss(40 * order++);
            else
                Notifications.hiddenNotifications.filter(n => n.groupKey === key).forEach(n => n.discard());
        });
    }

    model: ScriptModel {
        values: [...new Set(Notifications.hiddenNotifications.map(n => n.groupKey))]
    }

    delegate: NotificationStack {
        required property string modelData

        width: ListView.view.width
        menu: root.menu
        backers: Notifications.hiddenNotifications.filter(n => n.groupKey === modelData).sort((a, b) => b.timeTracked - a.timeTracked)
        expanded: root.expandedGroups[modelData] ?? false

        onToggleRequested: root.setExpanded(modelData, !expanded)

        onBackersChanged: {
            if (backers.length < 2)
                root.setExpanded(modelData, false);
        }
    }

    add: Transition {
        NumberAnimation {
            property: "slide"
            from: 80
            to: 0
            duration: 250
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            property: "opacity"
            from: 0
            to: 1
            duration: 250
            easing.type: Easing.OutCubic
        }
    }

    addDisplaced: Transition {
        NumberAnimation {
            property: "y"
            duration: 250
            easing.type: Easing.OutCubic
        }
    }

    removeDisplaced: Transition {
        NumberAnimation {
            property: "y"
            duration: 250
            easing.type: Easing.OutCubic
        }
    }
}
