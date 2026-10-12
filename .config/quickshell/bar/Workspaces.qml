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

        Repeater{
            model: Hyprland.workspaces

            Rectangle{
                width: 6
                height: 6
                radius: width / 2

                color: modelData.id == Hyprland.focusedWorkspace?.id
                    ? "#FFFFFFFF"
                    : "#AAFFFFFF"

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        workspaceSwitcher.command = ["hyprctl", "dispatch",
                        "hl.dsp.focus({ workspace = \"" + String(modelData.id) + "\"})"]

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
