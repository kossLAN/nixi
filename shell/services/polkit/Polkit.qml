pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Polkit
import qs.services.popup

Singleton {
    id: root

    PolkitAgent {
        id: agent

        onIsRegisteredChanged: console.info("Polkit Agent Started")

        onIsActiveChanged: {
            if (isActive && isRegistered) {
                console.info("Polkit Agent Request Received");
            } else {
                Popup.close("polkit");
            }
        }
    }

    PopupBacker {
        id: polkitPopup

        popupKey: "polkit"
        title: "Polkit"
        show: agent.isActive && agent.isRegistered && agent.flow
        implicitWidth: Math.min(maximumWidth, Math.max(minimumWidth, polkitDialog.implicitWidth))
        implicitHeight: polkitDialog.implicitHeight
        minimumWidth: 320
        maximumWidth: 560

        PolkitDialog {
            id: polkitDialog

            width: parent.width
            height: implicitHeight
            flow: agent.flow
        }
    }

    Connections {
        target: Popup

        function onClosed(closedKey) {
            if (closedKey === "polkit" && agent.isActive && agent.flow) {
                agent.flow.cancelAuthenticationRequest();
            }
        }
    }

    function init(): void {
    }
}
