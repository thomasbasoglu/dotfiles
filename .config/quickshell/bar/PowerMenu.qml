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
        anchors.fill: parent
        radius: 8
        color: powerMouse.containsMouse ? "#35404F" : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: 150
                easing.type: Easing.OutCubic
            }
        }

        Text {
            anchors.centerIn: parent
            text: "⏻"
            color: powerMouse.containsMouse ? "#7DE2D1" : "#FFFFFF"
            font.family: Theme.main
            font.pixelSize: 23
            scale: powerMouse.containsMouse ? 1.12 : 1.0

            Behavior on scale {
                NumberAnimation {
                    duration: 140
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on color {
                ColorAnimation { duration: 150 }
            }
        }

        MouseArea {
            id: powerMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: {
                powerMenu.visible = !powerMenu.visible
                confirmation.visible = false
                root.confirmAction = false
            }
        }
    }

    PopupWindow {
        id: powerMenu

        anchor.window: root.QsWindow.window
        anchor.rect: {
            const pos = root.mapToItem(
                root.QsWindow.window.contentItem, 0, 0
            )
            return Qt.rect(
                pos.x + root.width - root.menuWidth + 303030 ,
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
            color: "#E6151A22"
            border.color: "#35404F"
            border.width: 1

            Column {
                id: menuColumn
                anchors.fill: parent
                anchors.margins: 8
                spacing: 3

                Repeater {
                    model: [
                        { label: "Lock", icon: "󰌾" },
                        { label: "Sleep", icon: "󰒲" },
                        { label: "Hibernate", icon: "󰤄" },
                        { label: "Restart", icon: "󰜉" },
                        { label: "Shut down", icon: "󰐥" }
                    ]

                    delegate: Rectangle {
                        required property var modelData

                        width: menuColumn.width
                        height: 34
                        radius: 7
                        color: actionMouse.containsMouse
                            ? "#35404F" : "transparent"

                        Behavior on color {
                            ColorAnimation { duration: 120 }
                        }

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 10

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.icon
                                color: "#7DE2D1"
                                font.family: Theme.main
                                font.pixelSize: 16
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.label
                                color: "#F0F3F7"
                                font.family: Theme.main
                                font.pixelSize: 12
                            }
                        }

                        MouseArea {
                            id: actionMouse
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
            const pos = root.mapToItem(
                root.QsWindow.window.contentItem, 0, 0
            )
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
            color: "#E6151A22"
            border.color: "#35404F"
            border.width: 1

            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                Text {
                    text: "Confirm " + root.pendingAction.toLowerCase() + "?"
                    color: "#F0F3F7"
                    font.family: Theme.main
                    font.pixelSize: 12
                }

                Row {
                    width: parent.width
                    spacing: 8

                    Rectangle {
                        width: (parent.width - 8) / 2
                        height: 30
                        radius: 6
                        color: cancelMouse.containsMouse
                            ? "#35404F" : "#222A35"

                        Text {
                            anchors.centerIn: parent
                            text: "Cancel"
                            color: "#F0F3F7"
                            font.family: Theme.main
                            font.pixelSize: 11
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
                        radius: 6
                        color: confirmMouse.containsMouse
                            ? "#C94F5B" : "#A83B48"

                        Text {
                            anchors.centerIn: parent
                            text: "Confirm"
                            color: "#FFFFFF"
                            font.family: Theme.main
                            font.pixelSize: 11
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
