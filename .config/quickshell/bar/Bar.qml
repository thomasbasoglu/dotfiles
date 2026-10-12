import Quickshell
import QtQuick
import "."

PanelWindow {

    anchors {
        top: true
        left: true
        right: true
    }

    margins{
        top: 6
    }

    implicitHeight: 30

    // Semi transparent bar background
    color: "#00909090"

    // Workspace indicator
    Workspaces {
        anchors{
            left: parent.left
            leftMargin: 12
            verticalCenter: parent.verticalCenter
        }
    }


    // clock
    Clock {
        anchors.centerIn: parent
    }

    // system status in the bar
    SystemStatus {
        anchors{
            right: parent.right
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
    }
}
