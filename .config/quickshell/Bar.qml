import Quickshell
import Quickshell.Hyprland
import QtQuick
import "."

PanelWindow {

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: 30

    color: "#88909090"

    Rectangle {
        id: workspacePill
        
        anchors{
            left: parent.left
            leftMargin: 12
            verticalCenter: parent.verticalCenter
        }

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
                }
            }
        }
    }   

    Text {
        id: clock

        anchors.centerIn: parent
        
        //text: "󰣇"
        font.family: clock 
        font.pixelSize: Fonts.clockSize
        color: "#FFFFFF"

        text: Qt.formatTime(new Date(), "HH:mm")

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: clock.text = Qt.formatTime(new Date(), "HH:mm")
        }
    }
}
