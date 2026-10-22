pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import qs

Singleton {
    id: root

    readonly property string configPath: `${ShellSettings.folderPath}/calendar.json`

    property alias config: adapter.config
    property var accounts: []
    property var events: []
    property var eventsByDay: ({})
    readonly property string todayKey: dayKey(clock.date)

    function dayKey(date) {
        return Qt.formatDate(date, "yyyy-MM-dd");
    }

    function eventsOn(key) {
        return eventsByDay[key] ?? [];
    }

    function accountFor(id) {
        return accounts.find(a => a.accountId === id) ?? null;
    }

    function calendarEnabled(accountId, href) {
        return (config.calendars ?? {})[`${accountId}|${href}`]?.enabled ?? true;
    }

    function setCalendarEnabled(accountId, href, enabled) {
        const calendars = Object.assign({}, config.calendars ?? {});
        calendars[`${accountId}|${href}`] = {
            enabled: enabled
        };
        config.calendars = calendars;
        accountFor(accountId)?.sync();
    }

    function addAccount() {
        const id = Math.random().toString(16).slice(2, 10);
        config.accounts = [
            ...(config.accounts ?? []),
            {
                id: id,
                name: "",
                url: "",
                username: "",
                password: "",
                enabled: true,
                refreshMinutes: 15
            }
        ];
        return id;
    }

    function updateAccount(id, patch) {
        config.accounts = (config.accounts ?? []).map(a => a.id === id ? Object.assign({}, a, patch) : a);
    }

    function removeAccount(id) {
        const calendars = {};
        for (const key of Object.keys(config.calendars ?? {})) {
            if (!key.startsWith(`${id}|`))
                calendars[key] = config.calendars[key];
        }

        config.accounts = (config.accounts ?? []).filter(a => a.id !== id);
        config.calendars = calendars;
    }

    function syncAll() {
        for (const account of accounts)
            account.sync();
    }

    function reconcile() {
        const existing = accounts.slice();
        const next = [];

        for (const entry of config.accounts ?? []) {
            const values = {
                name: entry.name ?? "",
                url: entry.url ?? "",
                username: entry.username ?? "",
                password: entry.password ?? "",
                enabled: entry.enabled ?? true,
                refreshMinutes: entry.refreshMinutes ?? 15
            };

            let account = existing.find(a => a.accountId === entry.id);
            if (account) {
                for (const key of Object.keys(values))
                    account[key] = values[key];
            } else {
                values.accountId = entry.id;
                account = accountComponent.createObject(root, values);
            }

            next.push(account);
        }

        for (const account of existing) {
            if (!next.includes(account))
                account.destroy();
        }

        accounts = next;
        rebuild();
    }

    function rebuild() {
        const all = [];

        for (const account of accounts) {
            if (!account.enabled)
                continue;

            for (const event of account.events) {
                if (calendarEnabled(account.accountId, event.calendarHref))
                    all.push(event);
            }
        }

        all.sort((a, b) => (b.allDay - a.allDay) || (a.start - b.start));

        const byDay = {};
        for (const event of all) {
            let cursor = new Date(event.start.getFullYear(), event.start.getMonth(), event.start.getDate());
            const endMs = event.end.getTime();

            for (let i = 0; i < 62; i++) {
                const key = dayKey(cursor);
                if (!byDay[key])
                    byDay[key] = [];
                byDay[key].push(event);

                cursor = new Date(cursor.getFullYear(), cursor.getMonth(), cursor.getDate() + 1);
                if (cursor.getTime() >= endMs)
                    break;
            }
        }

        events = all;
        eventsByDay = byDay;
    }

    function init() {
    }

    onTodayKeyChanged: {
        rebuild();
        syncAll();
    }

    Component.onCompleted: reconcile()

    Connections {
        target: root.config

        function onAccountsChanged() {
            root.reconcile();
        }

        function onCalendarsChanged() {
            root.rebuild();
        }
    }

    Component {
        id: accountComponent

        CalendarAccount {}
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    FileView {
        id: configFile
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

            property CalendarConfig config: CalendarConfig {}
        }
    }

    IpcHandler {
        target: "calendar"

        function sync(): void {
            root.syncAll();
        }

        function status(): string {
            return JSON.stringify(root.accounts.map(a => ({
                id: a.accountId,
                name: a.name,
                status: a.status,
                error: a.error,
                lastSync: a.lastSync ? a.lastSync.toISOString() : null,
                calendars: a.calendars.length,
                events: a.events.length
            })));
        }
    }
}
