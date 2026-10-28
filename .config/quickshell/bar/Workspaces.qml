

import QtQuick
import Quickshell.Hyprland
import Quickshell.Io

Rectangle {
    id: workspacePill

    width: workspaceRow.implicitWidth + 8
    implicitHeight: 20
    radius: height / 2
    color: "#99909090"

    // One shared hover circle that slides between dots
    

    Rectangle {
    id: hoverHighlight

        width: 20
        height: 20
        radius: 10
        color: "#22FFFFFF"

        x: workspaceRow.hoveredIndex >= 0
            ? workspaceRow.x + workspaceRow.hoveredIndex * 20
            : workspaceRow.x

        y: workspaceRow.y
        visible: workspaceRow.hoveredIndex >= 0
        z: 0

        Behavior on x {
            enabled: workspaceRow.hoveredIndex >= 0
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
    }

    Row {
        id: workspaceRow

        anchors.centerIn: parent
        spacing: 0
        z: 1

        property int hoveredIndex: -1

        Repeater {
            model: {
                const workspaces = Hyprland.workspaces.values
                let maxId = 0

                for (const ws of workspaces) {
                    if (ws.id > maxId)
                        maxId = ws.id
                }

                return Math.max(2, maxId + 1)
            }

            Rectangle {
                id: workspaceDot

                required property int index

                property int workspaceId: index + 1

                width: 20
                height: 20
                radius: 10
                color: "transparent"

                Rectangle {
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3

                    color: workspaceDot.workspaceId === Hyprland.focusedWorkspace?.id
                        ? "#FFFFFFFF"
                        : "#AAFFFFFF"
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onEntered: workspaceRow.hoveredIndex = workspaceDot.index
                    onExited: {
                        if (workspaceRow.hoveredIndex === workspaceDot.index)
                            workspaceRow.hoveredIndex = -1
                    }

                    onClicked: {
                        workspaceSwitcher.command = [
                            "hyprctl",
                            "dispatch",
                            'hl.dsp.focus({ workspace = "' + workspaceDot.workspaceId + '" })'
                        ]
                        workspaceSwitcher.running = true
                    }
                }

                Process {
                    id: workspaceSwitcher
                }
            }
        }
    }
}
