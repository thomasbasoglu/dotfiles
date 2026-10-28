import QtQuick
import Quickshell
import Quickshell.Io
import ".."

Item {
    id: root

    implicitWidth: 28
    implicitHeight: 28

    property string pendingAction: ""
    property bool confirmAction: false

    readonly property int menuWidth: 180
    readonly property int menuGap: 12

    Process {
        id: powerProcess
    }

    function runAction(command) {
        powerProcess.command = command
        powerProcess.running = true
    }

    function requestAction(action) {
        powerMenu.visible = false

        if (action === "Restart" || action === "Shut down") {
            root.pendingAction = action
            root.confirmAction = true
        } else if (action === "Lock") {
            runAction(["loginctl", "lock-session"])
        } else if (action === "Sleep") {
            runAction(["systemctl", "suspend"])
        } else if (action === "Hibernate") {
            runAction(["systemctl", "hibernate"])
        }
    }

    Rectangle {
        id: powerButton
        
        anchors.centerIn: parent 
        anchors.fill: parent
        radius: 8
       
        color: buttonMouse.containsMouse
            ? "#33404d"
            : "#222831"

        Text {
            anchors.centerIn: parent
            text: "⏻"
            color: "#e2e8f0"
            font.pixelSize: 16
        }

        MouseArea {
            id: buttonMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: {
                powerMenu.visible = !powerMenu.visible
                root.confirmAction = false
            }
        }
    }

    PopupWindow {
        id: powerMenu

        anchor.window: root.QsWindow.window

        anchor.rect: {
            const win = root.QsWindow.window

            if (!win || !win.contentItem)
                return Qt.rect(0, 0, 0, 0)

            const pos = root.mapToItem(win.contentItem, 0, 0)

            return Qt.rect(
                pos.x + root.width - root.menuWidth,
                pos.y + root.height + root.menuGap - 4,
                root.width,
                root.height
            )
        }

        implicitWidth: root.menuWidth
        implicitHeight: menuColumn.implicitHeight + 16

        visible: false
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 12
            color: "#e6111820"
            border.width: 1
            border.color: "#554b6275"

            Column {
                id: menuColumn

                anchors.fill: parent
                anchors.margins: 8
                spacing: 4

                Repeater {
                    model: [
                        { label: "Lock", icon: "󰌾" },
                        { label: "Sleep", icon: "󰤄" },
                        { label: "Hibernate", icon: "󰒲" },
                        { label: "Restart", icon: "󰜉" },
                        { label: "Shut down", icon: "󰐥" }
                    ]

                    delegate: Rectangle {
                        required property var modelData

                        width: menuColumn.width
                        height: 30
                        radius: 7
                        color: itemMouse.containsMouse
                            ? "#354453"
                            : "transparent"

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            spacing: 10

                            Text {
                                width: 20
                                height: parent.height
                                text: modelData.icon
                                color: "#8bd5ff"
                                font.pixelSize: 16
                                verticalAlignment: Text.AlignVCenter
                            }

                            Text {
                                height: parent.height
                                text: modelData.label
                                color: "#e2e8f0"
                                font.pixelSize: 12
                                verticalAlignment: Text.AlignVCenter
                            }
                        }

                        MouseArea {
                            id: itemMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.requestAction(modelData.label)
                        }
                    }
                }
            }
        }
    }

    PopupWindow {
        id: confirmation

        anchor.window: root.QsWindow.window

        anchor.rect: {
            const win = root.QsWindow.window

            if (!win || !win.contentItem)
                return Qt.rect(0, 0, 0, 0)

            const pos = root.mapToItem(win.contentItem, 0, 0)

            return Qt.rect(
                pos.x + root.width - 220,
                pos.y + root.height + root.menuGap,
                root.width,
                root.height
            )
        }

        implicitWidth: 220
        implicitHeight: 112

        visible: root.confirmAction
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 12
            color: "#e6111820"
            border.width: 1
            border.color: "#554b6275"

            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                Text {
                    width: parent.width
                    text: "Confirm " + root.pendingAction.toLowerCase() + "?"
                    color: "#e2e8f0"
                    font.pixelSize: 12
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                }

                Row {
                    width: parent.width
                    spacing: 8

                    Rectangle {
                        width: (parent.width - 8) / 2
                        height: 30
                        radius: 7
                        color: cancelMouse.containsMouse
                            ? "#354453"
                            : "#222831"

                        Text {
                            anchors.centerIn: parent
                            text: "Cancel"
                            color: "#e2e8f0"
                            font.pixelSize: 12
                        }

                        MouseArea {
                            id: cancelMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                root.confirmAction = false
                                root.pendingAction = ""
                            }
                        }
                    }

                    Rectangle {
                        width: (parent.width - 8) / 2
                        height: 30
                        radius: 7
                        color: confirmMouse.containsMouse
                            ? "#c34f61"
                            : "#963b4b"

                        Text {
                            anchors.centerIn: parent
                            text: "Confirm"
                            color: "#ffffff"
                            font.pixelSize: 12
                        }

                        MouseArea {
                            id: confirmMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                const action = root.pendingAction

                                root.confirmAction = false
                                root.pendingAction = ""

                                if (action === "Restart")
                                    root.runAction(["systemctl", "reboot"])
                                else if (action === "Shut down")
                                    root.runAction(["systemctl", "poweroff"])
                            }
                        }
                    }
                }
            }
        }
    }
}
