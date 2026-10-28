import QtQuick
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import ".."

Rectangle{
    id: statusPill

    property real pillPadding: Theme.systemStatusIconSize * 0.6

    implicitWidth: systemStatus.implicitWidth + pillPadding * 2
    implicitHeight: systemStatus.implicitHeight + pillPadding * 2

    radius: height * 5
    color: "#CC151A22"
    border.color: "#35404F"
    border.width: 1
    

    Row {
        id: systemStatus
        anchors.centerIn: parent
        spacing: statusPill.pillPadding * 0.65

        ProfileControl{
           anchors.verticalCenter: parent.verticalCenter 
       }

        // Divider
        Rectangle {
            width: 1
            height: 16
            color: "#465363"
            anchors.verticalCenter: parent.verticalCenter
        }


        // Speakers and sound settings
        VolumeControl {
            implicitWidth: 28
            implicitHeight: 28
            anchors.verticalCenter: parent.verticalCenter
        }

        // Divider
        Rectangle {
            width: 1
            height: 16
            color: "#465363"
            anchors.verticalCenter: parent.verticalCenter
        }


        // wifi
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: {
                if (!Networking.wifiEnabled)
                    return "󰤭"

                for (let i = 0; i < Networking.devices.values.length; i++){
                    const device = Networking.devices.values[i]
                    if (device.type === DeviceType.Wifi && device.connected)
                        return "󰤨"
                }

                return "󰤯"

            }

            color: "#FFFFFF"
            font.family: Theme.main
            font.pixelSize: 16
        }

        // Divider
        Rectangle {
            width: 1
            height: 16
            color: "#465363"
            anchors.verticalCenter: parent.verticalCenter
        }

        //bluetooth
        Text {
            anchors.verticalCenter: parent.verticalCenter
            
            property var adapter: Bluetooth.defaultAdapter

            text: {
                if (!adapter || !adapter.enabled)
                    return "󰂲"

                for (let i = 0; i < Bluetooth.devices.values.length; i++){
                    const device = Bluetooth.devices.values[i]

                    if (device.connected)
                        return "󰂱"
                }
                return "󰂯"
            }

                color: "#FFFFFF"
                font.family: Theme.main
                font.pixelSize: 16
        }

        // Divider
        Rectangle {
            width: 1
            height: 16
            color: "#465363"
            anchors.verticalCenter: parent.verticalCenter
        }

        // battery

        // Battery meter
        Row {
            id: batteryMeter
            spacing: 5
            anchors.verticalCenter: parent.verticalCenter

            property var battery: UPower.displayDevice
            property real level: battery && battery.ready && battery.isPresent
                ? Math.max(0, Math.min(1, battery.percentage)) : 0
            property bool charging: !UPower.onBattery

            // Charge segments
            Row {
                spacing: 3
                anchors.verticalCenter: parent.verticalCenter

                Repeater {
                    model: 5

                    Rectangle {
                        required property int index

                        width: 4
                        height: 9
                        radius: 2
                        color: index < Math.ceil(batteryMeter.level * 5)
                            ? (batteryMeter.charging ? "#35D07F" : "#B8C4D8")
                            : "#35404F"
                    }
                }
            }

            // Battery percentage
            Text {
                text: batteryMeter.battery
                      && batteryMeter.battery.ready
                      && batteryMeter.battery.isPresent
                    ? Math.round(batteryMeter.battery.percentage * 100) + "%"
                    : "--%"
                color: "#F0F3F7"
                font.family: Theme.main
                font.pixelSize: 11
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        // Power Menu
        PowerMenu {
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
