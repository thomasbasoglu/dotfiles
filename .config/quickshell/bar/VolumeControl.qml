
import QtQuick
import QtQuick.Controls
import Quickshell.Services.Pipewire

Item {
    id: root

    width: 28
    height: 25
    implicitWidth: 28
    implicitHeight: 28

    property bool iconHovered: false
    property bool popupHovered: false

    property PwNode sink: Pipewire.defaultAudioSink

    readonly property bool sinkReady: root.sink !== null
        && root.sink !== undefined
        && root.sink.audio !== null
        && root.sink.audio !== undefined

    readonly property bool muted: sink && sink.audio
        ? sink.audio.muted : false

    readonly property real volume: sink && sink.audio
        ? sink.audio.volume : 0

    Connections {
        target: Pipewire

        function onDefaultAudioSinkChanged() {
            root.sink = Pipewire.defaultAudioSink
            console.log("VOLUME: sink updated =", root.sink)
        }
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }



    Connections {
        target: Pipewire

        function onDefaultAudioSinkChanged() {
            root.sink = Pipewire.defaultAudioSink
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        z: 10

        onEntered: {
            console.log("VOLUME: entered")
            root.iconHovered = true
            closeTimer.stop()
            volumePopup.visible = true
        }

        onExited: {
            console.log("VOLUME: exited")
            root.iconHovered = false
            closeTimer.restart()
        }

        onClicked: {
            if (root.sinkReady)
                root.sink.audio.muted = !root.sink.audio.muted
        }

        onWheel: event => {
            if (!root.sinkReady) {
                return
            }

            const direction = event.angleDelta.y > 0 ? 1 : -1
            root.sink.audio.volume = Math.max(
                0,
                Math.min(1, root.volume + direction * 0.05)
            )
            event.accepted = true

        }
    }

    // Close the popup after the pointer leaves both elements.
    Timer {
        id: closeTimer
        interval: 180

        onTriggered: {
            if (!root.iconHovered && !root.popupHovered)
                volumePopup.visible = false
        }
    }

    // Speaker icon: click to mute, scroll to adjust volume.
    Text {
        id: speakerIcon
        anchors.centerIn: parent
        text: root.muted ? "󰝟" : "󰕾"
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 18
        color: root.muted ? "#F07178" : "#F0F3F7"

        HoverHandler {
            onHoveredChanged: {
                root.iconHovered = hovered

                if (hovered) {
                    closeTimer.stop()
                    volumePopup.visible = true
                } else {
                    closeTimer.restart()
                }
            }
        }

        TapHandler {
            onTapped: {
                if (root.sinkReady)
                    root.sink.audio.muted = !root.sink.audio.muted
            }
        }

        // Each wheel step changes volume by 5%.
        WheelHandler {
            onWheel: event => {
                if (!root.sinkReady)
                    return

                root.sink.audio.volume = Math.max(
                    0,
                    Math.min(1, root.volume +
                        (event.angleDelta.y > 0 ? 0.05 : -0.05))
                )

                root.sink.audio.muted = false
                event.accepted = true
            }
        }
    }

    // Floating volume slider shown beneath the speaker.
    Rectangle {
        id: volumePopup
        visible: false
        z: 100

        x: root.width - width
        y: root.height + 7

        width: 176
        height: 48
        radius: 8
        color: "#F0151A22"
        border.color: "#35404F"
        border.width: 1

        // Keep the popup open while hovering over it.
        HoverHandler {
            onHoveredChanged: {
                root.popupHovered = hovered

                if (hovered)
                    closeTimer.stop()
                else
                    closeTimer.restart()
            }
        }

        Row {
            anchors.fill: parent
            anchors.leftMargin: 11
            anchors.rightMargin: 10
            spacing: 9

            // Display the current volume percentage.
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(root.volume * 100) + "%"
                color: "#F0F3F7"
                font.family: "JetBrains Mono"
                font.pixelSize: 11
            }

            // Update PipeWire volume as the slider moves.
            Slider {
                width: 100
                anchors.verticalCenter: parent.verticalCenter
                from: 0
                to: 1
                value: root.volume

                onMoved: {
                    if (root.sinkReady) {
                        root.sink.audio.volume = value
                        root.sink.audio.muted = false
                    }
                }
            }
        }
    }
}
