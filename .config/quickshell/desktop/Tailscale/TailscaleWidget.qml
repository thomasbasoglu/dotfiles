

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: root

    // Configurable from Desktop.qml
    property int positionTop: 120
    property int positionRight: 24
    property int widgetLayer: WlrLayer.Bottom

    property bool connected: false
    property var devices: []
    property string statusError: ""

    visible: true
    color: "transparent"

    WlrLayershell.layer: root.widgetLayer

    anchors {
        top: true
        right: true
    }

    margins {
        top: root.positionTop
        right: root.positionRight
    }

    implicitWidth: 332
    implicitHeight: content.implicitHeight + content.y * 2

    function refreshStatus(jsonText) {
        try {
            const status = JSON.parse(jsonText)
            const self = status.Self

            connected =
                status.BackendState === "Running" &&
                self !== null &&
                self !== undefined &&
                self.Online === true

            if (!connected) {
                devices = []
                statusError = ""
                return
            }

            const updated = [{
                name: self.HostName || "This device",
                online: self.Online === true,
                isSelf: true
            }]

            const peers = status.Peer ?? {}

            for (const key of Object.keys(peers)) {
                const peer = peers[key]

                updated.push({
                    name: peer.DNSName
                        ? peer.DNSName.split(".")[0]
                        : (peer.HostName || "Unknown device"),
                    online: peer.Online === true,
                    isSelf: false
                })
            }

            devices = updated
            statusError = ""
        } catch (error) {
            connected = false
            devices = []
            statusError = "Unable to read Tailscale status"

            console.warn(
                "Tailscale JSON parsing failed:",
                String(error)
            )
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: "#bb15171c"
        border.width: 1
        border.color: "#303540"
    }

    Column {
        id: content

        x: 16
        y: 14
        width: 300
        spacing: 12

        Row {
            spacing: 9

            Text {
                text: "󰖂"
                color: "#80b7ff"
                font.pixelSize: 20
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: "Tailscale"
                color: "#edf0f6"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                anchors.verticalCenter: parent.verticalCenter
            }

            Rectangle {
                width: 8
                height: 8
                radius: 4
                color: root.connected ? "#45d483" : "#666b76"
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Text {
            visible: !root.connected

            text: root.statusError !== ""
                ? root.statusError
                : "You are disconnected"

            color: "#aeb4c0"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
            width: content.width
        }

        Column {
            id: deviceList

            width: content.width
            visible: root.connected
            spacing: 9

            Repeater {
                model: root.devices

                delegate: Item {
                    required property var modelData

                    width: deviceList.width

                    height: Math.max(
                        nameLabel.implicitHeight,
                        stateLabel.implicitHeight
                    )

                    Text {
                        id: stateLabel

                        text: modelData.online ? "Online" : "Offline"
                        color: modelData.online
                            ? "#45d483"
                            : "#858b98"

                        font.pixelSize: 11
                        width: 42
                        horizontalAlignment: Text.AlignRight

                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Row {
                        id: deviceInfo

                        anchors.left: parent.left
                        anchors.right: stateLabel.left
                        anchors.rightMargin: 9
                        anchors.verticalCenter: parent.verticalCenter

                        spacing: 9

                        Rectangle {
                            width: 7
                            height: 7
                            radius: 4

                            color: modelData.online
                                ? "#45d483"
                                : "#555b66"

                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            id: nameLabel

                            text: modelData.name +
                                (modelData.isSelf
                                    ? " (this device)"
                                    : "")

                            color: "#e1e5ed"
                            font.pixelSize: 12

                            width: Math.max(
                                0,
                                deviceInfo.width - 16
                            )

                            elide: Text.ElideRight

                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }
    }

    Process {
        id: statusProcess

        command: ["tailscale", "status", "--json"]

        stdout: StdioCollector {
            onStreamFinished: root.refreshStatus(text)
        }

        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "") {
                    console.warn(
                        "tailscale status:",
                        text.trim()
                    )
                }
            }
        }
    }

    Timer {
        interval: 5000
        repeat: true
        running: true

        onTriggered: {
            if (!statusProcess.running)
                statusProcess.running = true
        }
    }

    Component.onCompleted: {
        statusProcess.running = true
    }
}
