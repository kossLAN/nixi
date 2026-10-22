pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import NixiUtils

import "CalDav.js" as CalDav
import "ICal.js" as ICal

Scope {
    id: root

    required property string accountId
    property string name: ""
    property string url: ""
    property string username: ""
    property string password: ""
    property bool enabled: true
    property int refreshMinutes: 15

    property string status: "idle"
    property string error: ""
    property string message: ""
    property var lastSync: null
    property var calendars: []
    property var events: []

    property bool ready: false
    property bool dirty: false
    property bool testing: false
    property int redirects: 0
    property string buffer: ""
    property string lastNetError: ""
    property var pending: null
    property var callback: null

    readonly property bool busy: http.running

    function request(method, target, depth, body, cb) {
        pending = {
            method: method,
            url: target,
            depth: depth,
            body: body
        };

        callback = cb;
        redirects = 0;
        send();
    }

    function send() {
        buffer = "";
        lastNetError = "";

        http.send(pending.method, pending.url, {
            "Authorization": DavUtils.basicAuth(username, password),
            "Content-Type": "application/xml; charset=utf-8",
            "Depth": pending.depth
        }, pending.body);
    }

    function completeRequest(code) {
        const location = http.responseHeaders["location"];
        const isRedirect = code === 301 || code === 302 || code === 307 || code === 308;

        if (isRedirect && location && redirects < 5) {
            redirects++;
            pending.url = CalDav.resolve(pending.url, location);
            send();
            return;
        }

        const cb = callback;
        callback = null;

        if (cb)
            cb(code, buffer);
    }

    function sync() {
        if (!enabled || url.trim() === "")
            return;

        if (http.running) {
            dirty = true;
            return;
        }

        testing = false;
        start();
    }

    function test() {
        if (http.running)
            return;

        testing = true;
        start();
    }

    function start() {
        status = "syncing";
        error = "";
        message = "";

        const base = url.trim().replace(/\/+$/, "");
        const hasPath = /^https?:\/\/[^\/]+\/./.test(base);

        if (hasPath)
            discover(base, false);
        else
            discover(`${base}/.well-known/caldav`, true);
    }

    function discover(target, isWellKnown) {
        request("PROPFIND", target, "0", CalDav.principalBody(), (code, body) => {
            if (code === 401) {
                fail("Unauthorized, check username and password");
                return;
            }

            if ((code === 404 || code === 405) && !isWellKnown) {
                discover(`${CalDav.origin(target)}/.well-known/caldav`, true);
                return;
            }

            if (code !== 207) {
                fail(`HTTP ${code} during discovery`);
                return;
            }

            const props = DavUtils.parseMultistatus(body)[0]?.props ?? {};
            const resourceType = props["resourcetype"] ?? [];

            if (resourceType.includes("calendar")) {
                calendars = [
                    {
                        href: target,
                        url: target,
                        name: props["displayname"] || CalDav.basename(target),
                        color: colorOf(props)
                    }
                ];

                fetchEvents();
                return;
            }

            if (props["calendar-home-set"]) {
                listCalendars(CalDav.resolve(target, props["calendar-home-set"]));
                return;
            }

            if (!props["current-user-principal"]) {
                fail("No principal found");
                return;
            }

            const principal = CalDav.resolve(target, props["current-user-principal"]);

            request("PROPFIND", principal, "0", CalDav.homeSetBody(), (homeCode, homeBody) => {
                const home = DavUtils.parseMultistatus(homeBody)[0]?.props?.["calendar-home-set"];

                if (homeCode !== 207 || !home) {
                    fail(`HTTP ${homeCode} finding calendar home`);
                    return;
                }

                listCalendars(CalDav.resolve(principal, home));
            });
        });
    }

    function listCalendars(home) {
        request("PROPFIND", home, "1", CalDav.calendarsBody(), (code, body) => {
            if (code !== 207) {
                fail(`HTTP ${code} listing calendars`);
                return;
            }

            const found = [];

            for (const response of DavUtils.parseMultistatus(body)) {
                const props = response.props;
                const resourceType = props["resourcetype"] ?? [];
                const components = props["supported-calendar-component-set"] ?? [];

                if (!resourceType.includes("calendar"))
                    continue;

                if (components.length > 0 && !components.includes("VEVENT"))
                    continue;

                found.push({
                    href: response.href,
                    url: CalDav.resolve(home, response.href),
                    name: props["displayname"] || CalDav.basename(response.href),
                    color: colorOf(props)
                });
            }

            calendars = found;
            fetchEvents();
        });
    }

    function colorOf(props) {
        const value = props["calendar-color"] ?? "";

        if (!value.startsWith("#"))
            return "";

        return value.slice(0, 7);
    }

    function fetchEvents() {
        if (testing) {
            message = `Found ${calendars.length} calendar${calendars.length === 1 ? "" : "s"}`;
            finish();
            return;
        }

        const targets = calendars.filter(calendar => Calendar.calendarEnabled(accountId, calendar.href));
        const now = new Date();
        const start = new Date(now.getFullYear(), now.getMonth() - 1, 1);
        const end = new Date(now.getFullYear(), now.getMonth() + 4, 1);
        const seen = {};
        const collected = [];

        const fetchNext = index => {
            if (index === targets.length) {
                events = collected;
                lastSync = new Date();
                finish();
                return;
            }

            const calendar = targets[index];

            const run = expand => {
                request("REPORT", calendar.url, "1", CalDav.eventsBody(start, end, expand), (code, body) => {
                    if (expand && (code === 400 || code === 403 || code === 501)) {
                        run(false);
                        return;
                    }

                    if (code !== 207) {
                        fail(`HTTP ${code} fetching ${calendar.name}`);
                        return;
                    }

                    for (const response of DavUtils.parseMultistatus(body)) {
                        const data = response.props["calendar-data"] ?? "";

                        for (const event of ICal.parseEvents(data)) {
                            const key = `${event.uid}|${event.recurrenceId}|${event.start.getTime()}`;

                            if (seen[key])
                                continue;

                            seen[key] = true;
                            event.accountId = accountId;
                            event.calendarHref = calendar.href;
                            event.color = calendar.color;
                            collected.push(event);
                        }
                    }

                    fetchNext(index + 1);
                });
            };

            run(true);
        };

        fetchNext(0);
    }

    function fail(reason) {
        status = "error";
        error = lastNetError !== "" ? `${reason} (${lastNetError})` : reason;
        finish();
    }

    function finish() {
        if (status !== "error")
            status = "ok";

        testing = false;
        Calendar.rebuild();

        if (dirty) {
            dirty = false;
            Qt.callLater(root.sync);
        }
    }

    onUrlChanged: {
        if (ready)
            resyncTimer.restart();
    }

    onUsernameChanged: {
        if (ready)
            resyncTimer.restart();
    }

    onPasswordChanged: {
        if (ready)
            resyncTimer.restart();
    }

    onEnabledChanged: {
        if (!ready)
            return;

        if (enabled) {
            resyncTimer.restart();
            return;
        }

        http.abort();
        events = [];
        status = "idle";
        error = "";
        Calendar.rebuild();
    }

    Component.onCompleted: {
        ready = true;
        sync();
    }

    HttpRequest {
        id: http

        onDataReceived: chunk => root.buffer += chunk
        onErrorOccurred: msg => root.lastNetError = msg
        onFinished: code => root.completeRequest(code)
    }

    Timer {
        id: resyncTimer
        interval: 500
        onTriggered: root.sync()
    }

    Timer {
        interval: Math.max(1, root.refreshMinutes) * 60000
        repeat: true
        running: root.enabled && root.refreshMinutes > 0
        onTriggered: root.sync()
    }
}
