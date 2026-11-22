pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string homeDir: Quickshell.env("HOME")
    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME")
    readonly property string folderName: "nixi"
    readonly property string folderPath: `${configHome}/${folderName}`

    readonly property string settingsPath: `${folderPath}/settings.json`

    property alias settings: userAdapter.settings
    property alias sizing: userAdapter.sizing

    function screenKey(screen: var): string {
        return screen?.name || "default";
    }

    function launcherPositionFor(screen: var): var {
        const key = screenKey(screen);
        const positions = sizing.launcherPositions ?? {};
        const screenPosition = positions[key];

        if (screenPosition && screenPosition.centerX !== undefined && screenPosition.y !== undefined)
            return screenPosition;

        if (Object.keys(positions).length === 0)
            return sizing.launcherPosition;

        return {
            centerX: -1,
            y: -1
        };
    }

    function setLauncherPosition(screen: var, centerX: real, y: real): void {
        const key = screenKey(screen);
        let positions = Object.assign({}, sizing.launcherPositions ?? {});

        positions[key] = {
            centerX: centerX,
            y: y
        };

        sizing.launcherPositions = positions;
    }

    property QtObject colors: QtObject {
        property SystemPalette active: SystemPalette {
            colorGroup: SystemPalette.Active
        }

        property SystemPalette inactive: SystemPalette {
            colorGroup: SystemPalette.Inactive
        }

        property QtObject extra: QtObject {
            property color open: Qt.color("#4ade80")
            property color close: Qt.color("#FF474D")
        }
    }

    property QtObject tokens: QtObject {
        readonly property int radiusSurface: 12
        readonly property int radiusControl: 8

        readonly property int padPopup: 4
        readonly property int padPanel: 12
        readonly property int padRow: 6
        readonly property int gapRow: 2

        readonly property int rowHeader: 44
        readonly property int rowList: 38
        readonly property int rowNav: 32

        readonly property int popupNarrow: 300
        readonly property int popupWide: 525

        readonly property int iconHeader: 16
        readonly property int iconRow: 16
        readonly property int iconSmall: 16
        readonly property int iconSlot: rowList - (2 * padRow)

        readonly property int fontTitle: 13
        readonly property int fontBody: 12
        readonly property int fontLabel: 11
        readonly property int fontBar: Math.round(root.sizing.barHeight * 8 / 15)

        readonly property color textSecondary: root.colors.active.placeholderText
        readonly property color hover: Qt.alpha(root.colors.active.windowText, 0.08)
        readonly property color selected: root.colors.active.alternateBase
        readonly property color dangerTint: Qt.alpha(root.colors.extra.close, 0.14)
    }

    FileView {
        id: userFile
        path: root.settingsPath
        blockLoading: true
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: userAdapter

            property JsonObject settings: JsonObject {
                property string wallpaperUrl: ""
                property string wallpapersPath: `${root.homeDir}/.wallpapers`

                property bool barEnabled: true
                property bool bluetoothEnabled: false
                property bool compassEnabled: true
                property bool searchEnabled: false
                property bool controlCenterEnabled: true
                property bool debugEnabled: false
                property bool gsrEnabled: false
                property bool calendarEnabled: true
                property bool cpuGaugeEnabled: false
                property bool memoryGaugeEnabled: false

                property list<string> pinnedTray: ["power", "volume", "wifi", "bluetooth"]
            }

            property JsonObject sizing: JsonObject {
                property int barHeight: 22

                property JsonObject launcherPosition: JsonObject {
                    property real centerX: -1
                    property real y: -1
                }
                property var launcherPositions: ({})
            }
        }
    }
}
