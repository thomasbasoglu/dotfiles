import QtQuick
import ".."

// clock capsule
Rectangle {
    id: clockPill

    width: clockContent.implicitWidth + 20
    height: 30
    radius: 7

    color: "#CC151A22"
    border.color: "#35404F"
    border.width: 1

    Row {

        id: clockContent
        anchors.centerIn: parent
        spacing: 9

        // Live time
        Text {
            id: clock

            text: Qt.formatTime(new Date(), "HH:mm")
            font.family: Theme.clock
            font.pixelSize: 16
            font.weight: Font.Medium
            color: "#F0F3F7"

            anchors.verticalCenter: parent.verticalCenter

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: clock.text = Qt.formatTime(new Date(), "HH:mm")
            }
        }

    // Divider
    Rectangle {
        width: 1
        height: 16
        color: "#465363"
        anchors.verticalCenter: parent.verticalCenter
    }

    // Date
    Text {
        id: clockDate

        text: Qt.formatDate(new Date(), "dd MMM").toUpperCase()
        font.family: Theme.main
        font.pixelSize: 11
        color: "#A1ADBD"

        anchors.verticalCenter: parent.verticalCenter

        Timer {
            interval: 60000
            running: true
            repeat: true
            onTriggered: clockDate.text =
                Qt.formatDate(new Date(), "dd MMM").toUpperCase()
        }
    }
}
}
