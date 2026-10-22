pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import qs

Singleton {
    id: root

    readonly property string configPath: Quickshell.env("QTENGINE_CONFIG") || `${ShellSettings.folderPath}/qtengine.json`
    readonly property string presetsDir: Quickshell.shellPath("resources/styles")

    property alias theme: adapter.theme
    property alias misc: adapter.misc

    function presetPath(fileName: string): string {
        return `${presetsDir}/${fileName}`;
    }

    function parseColorScheme(text: string): var {
        const groups = {};
        let current = null;

        for (const raw of text.split("\n")) {
            const line = raw.trim();

            if (line === "" || line.startsWith("#"))
                continue;

            if (line.startsWith("[")) {
                current = groups[line] = {};
                continue;
            }

            const separator = line.indexOf("=");

            if (current && separator > 0)
                current[line.slice(0, separator)] = line.slice(separator + 1);
        }

        return {
            name: groups["[General]"]?.Name ?? "",
            window: schemeColor(groups, "Window", "BackgroundNormal"),
            view: schemeColor(groups, "View", "BackgroundNormal"),
            button: schemeColor(groups, "Button", "BackgroundNormal"),
            selection: schemeColor(groups, "Selection", "BackgroundNormal"),
            text: schemeColor(groups, "Window", "ForegroundNormal"),
            link: schemeColor(groups, "View", "ForegroundLink"),
            visited: schemeColor(groups, "View", "ForegroundVisited")
        };
    }

    function schemeColor(groups: var, group: string, key: string): color {
        const parts = (groups[`[Colors:${group}]`]?.[key] ?? "0,0,0").split(",").map(part => parseInt(part) / 255);
        return Qt.rgba(parts[0], parts[1], parts[2], 1);
    }

    FileView {
        path: root.configPath
        watchChanges: true
        onAdapterUpdated: writeAdapter()
        onFileChanged: reload()

        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property JsonObject theme: JsonObject {
                property string colorScheme: root.presetPath("Nixi.colors")
                property string iconTheme: "Papirus-Colors-Dark"
                property string style: "Breeze"
                property string quickStyle: "org.kde.breeze"

                property JsonObject font: JsonObject {
                    property string family: "Geist"
                    property int size: 10
                    property int weight: -1
                }

                property JsonObject fontFixed: JsonObject {
                    property string family: "JetBrains Mono"
                    property int size: 10
                    property int weight: -1
                }
            }

            property JsonObject misc: JsonObject {
                property bool singleClickActivate: false
                property bool menusHaveIcons: true
                property bool shortcutsForContextMenus: true
                property string dialogTheme: "xdgdesktopportal"
            }
        }
    }

    function init(): void {
    }
}
