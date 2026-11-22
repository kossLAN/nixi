pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string socketPath: Quickshell.env("COMPASS_SOCKET") ?? ""
    readonly property bool supported: socketPath !== ""

    property var status: null
    property bool reachable: false
    property string lastError: ""
    property var pendingRunning: null
    property int watchers: 0

    readonly property bool running: pendingRunning ?? reachable
    readonly property bool changing: pendingRunning !== null

    readonly property string phase: status?.phase?.phase ?? ""
    readonly property string phaseDetail: status?.phase?.detail ?? ""
    readonly property var exitNode: status?.exit_node ?? null
    readonly property var meshes: (status?.lighthouses ?? []).filter(lighthouse => lighthouse.mesh).map(lighthouse => lighthouse.mesh)

    readonly property var nodes: status?.nodes ?? []
    readonly property var nodeNames: nodes.map(node => node.fqdn)
    readonly property var nodesByName: byName(nodes)

    readonly property var peers: [...(status?.peers ?? [])].sort((a, b) => (b.online - a.online) || a.hostname.localeCompare(b.hostname))
    readonly property var peerNames: peers.map(peer => peer.fqdn)
    readonly property var peersByName: byName(peers)

    readonly property string health: {
        if (!reachable)
            return "offline";

        if (phase === "failed" || (exitNode && !exitNode.active))
            return "error";

        if (phase === "running")
            return "running";

        return "connecting";
    }

    property var queue: []
    property var inflight: null

    function byName(entries: var): var {
        const map = {};

        for (const entry of entries)
            map[entry.fqdn] = entry;

        return map;
    }

    function requestWatch(): void {
        root.watchers += 1;
        root.lastError = "";
        root.refresh();
    }

    function releaseWatch(): void {
        root.watchers = Math.max(0, root.watchers - 1);
    }

    function refresh(): void {
        if (root.inflight === null && root.queue.length === 0)
            root.call({
                command: "status"
            }, null);
    }

    function setExitNode(peer: string): void {
        root.lastError = "";

        if (peer === "") {
            root.call({
                command: "set_exit_node",
                choice: "off"
            }, null);
        } else {
            root.call({
                command: "set_exit_node",
                choice: "peer",
                peer: peer
            }, null);
        }
    }

    function setRunning(running: bool): void {
        if (serviceProcess.running || running === root.running)
            return;

        root.lastError = "";
        root.pendingRunning = running;
        serviceProcess.command = ["systemctl", running ? "start" : "stop", "compassd.service"];
        serviceProcess.running = true;
    }

    function call(request: var, done: var): void {
        if (!root.supported)
            return;

        root.queue.push({
            request: request,
            done: done,
            sent: false
        });
        root.next();
    }

    function next(): void {
        if (root.inflight !== null || root.queue.length === 0)
            return;

        root.inflight = root.queue.shift();
        timeout.restart();
        socket.connected = true;
    }

    function settle(response: var): void {
        const current = root.inflight;

        root.inflight = null;
        timeout.stop();
        socket.connected = false;
        root.apply(response);

        if (current?.done)
            current.done();

        Qt.callLater(root.next);
    }

    function apply(response: var): void {
        if (response === null) {
            root.reachable = false;
            root.status = null;
            return;
        }

        if (response.result === "status")
            root.status = response;
        else if (response.result === "failed")
            root.lastError = response.message;

        root.reachable = true;
    }

    Socket {
        id: socket
        path: root.socketPath

        onConnectedChanged: {
            const current = root.inflight;

            if (connected && current && !current.sent) {
                current.sent = true;
                write(`${JSON.stringify(current.request)}\n`);
                flush();
            } else if (!connected && current?.sent) {
                root.settle(null);
            }
        }

        onError: {
            if (!connected && root.inflight && !root.inflight.sent)
                root.settle(null);
        }

        parser: SplitParser {
            onRead: data => {
                let response;

                try {
                    response = JSON.parse(data);
                } catch (error) {
                    response = {
                        result: "failed",
                        message: `invalid response from compassd: ${error}`
                    };
                }

                root.settle(response);
            }
        }
    }

    Timer {
        id: timeout
        interval: 5000
        onTriggered: root.settle(null)
    }

    Timer {
        running: root.supported
        repeat: true
        triggeredOnStart: true
        interval: root.watchers > 0 ? 2000 : root.reachable ? 15000 : 60000
        onTriggered: root.refresh()
    }

    Process {
        id: serviceProcess

        onExited: root.call({
            command: "status"
        }, () => root.pendingRunning = null)
    }
}
