import QtQuick
import Quickshell.Hyprland
import Quickshell.Io
import "."
import ".."


// Workspace indicator left
Rectangle {
    id: workspacePill

    width: workspaceRow.implicitWidth + 16
    implicitHeight: 20

    radius: height / 2

    color: "#99909090"

    Row {
        id: workspaceRow

        anchors.centerIn: parent
        spacing: 8

        Repeater {
            model: Math.max(2, Hyprland.workspaces.values.length)

            Rectangle {
                required property int index

                width: 6
                height: 6
                radius: width / 2

                property var workspace: Hyprland.workspaces.values[index]

                color: workspace && workspace.id === Hyprland.focusedWorkspace?.id
                    ? "#FFFFFFFF"
                    : "#AAFFFFFF"

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    enabled: parent.workspace !== undefined

                    onClicked: {
                        workspaceSwitcher.command = [
                            "hyprctl",
                            "dispatch",
                            "hl.dsp.focus({ workspace = \"" + String(parent.parent.workspace.id) + "\"})"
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
