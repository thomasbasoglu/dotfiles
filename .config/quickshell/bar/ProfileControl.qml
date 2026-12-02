import QtQuick
import Quickshell
import Quickshell.Io
import ".."

Item {
    id: root
    
    //    anchors.fill: parent
    implicitWidth: profileLabel.implicitWidth + 5
    implicitHeight: profileLabel.implicitHeight
    
    property string activeProfile: "Loading"

    Process {
        id: profileQuery

        command: ["asusctl", "profile", "get"]

        stdout: StdioCollector {
            onStreamFinished: {
                const match = this.text.match(/Active profile:\s*(\w+)/)

                if (match)
                    root.activeProfile = match[1]
                else
                    root.activeProfile = "Unknown"
            }
        }

        running: true
    }

    Process {
        id: profileToggle

        command: [
            "/usr/bin/python3",
            "-c",
            "import os; os.execv('/usr/bin/python3', ['python3', os.path.expanduser('~/.config/hypr/scripts/toggle_profile.py')])"
        ]
    }

    Timer {
        interval: 5000
        repeat: true
        running: true

        onTriggered: {
            if (!profileQuery.running)
                profileQuery.running = true
        }
    }

    Text {
        id: profileLabel

        anchors.centerIn: parent

        text: {
            switch (root.activeProfile) {
            case "Quiet": return "󰾆 "
            case "Balanced": return "󰾅 "
            case "Performance": return "󰓅 "
            default: return "󰾅 " + root.activeProfile
            }
        }

        color: "#F0F3F7"
        font.family: Theme.main
        font.pixelSize: 16
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            if (!profileToggle.running)
                profileToggle.running = true
        }
    }

    Connections {
        target: profileToggle

        function onRunningChanged() {
            if (!profileToggle.running && !profileQuery.running)
                profileQuery.running = true
        }
    }
}
