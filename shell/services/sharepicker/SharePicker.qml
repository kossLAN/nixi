pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services.popup

Singleton {
    id: root

    property Socket client: null
    property var request: null

    SocketServer {
        active: true
        path: `${Quickshell.env("XDG_RUNTIME_DIR")}/nixi-share-picker.sock`

        handler: Socket {
            id: connection

            onConnectedChanged: {
                if (!connection.connected && root.client === connection) {
                    root.client = null;
                    root.request = null;
                }
            }

            parser: SplitParser {
                onRead: data => {
                    if (root.client !== null) {
                        console.warn("Share picker is already open, dropping request");
                        connection.connected = false;
                        return;
                    }

                    let request;
                    try {
                        request = JSON.parse(data);
                    } catch (error) {
                        console.warn("Invalid share picker request:", error);
                        connection.connected = false;
                        return;
                    }

                    root.client = connection;
                    root.request = request;
                }
            }
        }
    }

    PopupBacker {
        id: sharePopup

        popupKey: "sharepicker"
        title: "Share Screen"
        show: (dialogLoader.item as SharePickerDialog)?.ready ?? false
        maximumWidth: ShellSettings.tokens.popupWide

        Loader {
            id: dialogLoader
            active: root.request !== null
            anchors.fill: parent

            sourceComponent: Component {
                SharePickerDialog {
                    request: root.request

                    onAccepted: (selection, allowToken) => root.share(selection, allowToken)
                    onRejected: sharePopup.close()
                }
            }
        }
    }

    Connections {
        target: Popup

        function onClosed(closedKey) {
            if (closedKey === "sharepicker" && root.client !== null) {
                root.finish();
            }
        }
    }

    function share(selection: var, allowToken: bool): void {
        const reply = {
            type: selection.type,
            target: selection.target,
            allowToken: allowToken
        };

        root.client.write(`${JSON.stringify(reply)}\n`);
        root.client.flush();
        root.finish();
    }

    function finish(): void {
        const client = root.client;
        root.client = null;
        root.request = null;
        client.connected = false;
    }

    function init(): void {
    }
}
