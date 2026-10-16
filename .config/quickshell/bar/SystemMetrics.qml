import QtQuick
import Quickshell
import Quickshell.Io
import ".."

Item {
    id: root

    implicitWidth: metricsRow.implicitWidth
    implicitHeight: metricsRow.implicitHeight

    property real cpuPercent: 0
    property real ramPercent: 0
    property real swapPercent: 0

    property string ramUsed: "--"
    property string ramTotal: "--"
    property string swapUsed: "--"
    property string swapTotal: "--"

    property string selectedMetric: "CPU"
    property bool metricsHovered: false

    property var previousCpu: null

    function usageColor(value) {
        if (value >= 80)
            return "#FF646E"

        if (value >= 50)
            return "#F2C94C"

        return "#35D07F"
    }

    function selectedPercent() {
        if (selectedMetric === "CPU")
            return cpuPercent

        if (selectedMetric === "RAM")
            return ramPercent

        return swapPercent
    }

    FileView {
        id: cpuFile
        path: "/proc/stat"

        onLoaded: {
            const fields = text()
                .split("\n")[0]
                .trim()
                .split(/\s+/)
                .slice(1)
                .map(Number)

            if (fields.length < 4)
                return

            const idle = fields[3] + (fields[4] || 0)
            const total = fields.reduce(
                (sum, value) => sum + value, 0
            )

            if (root.previousCpu !== null) {
                const deltaTotal =
                    total - root.previousCpu.total
                const deltaIdle =
                    idle - root.previousCpu.idle

                if (deltaTotal > 0) {
                    root.cpuPercent = Math.round(
                        100 * (deltaTotal - deltaIdle)
                        / deltaTotal
                    )
                }
            }

            root.previousCpu = {
                total: total,
                idle: idle
            }
        }
    }

    FileView {
        id: memoryFile
        path: "/proc/meminfo"

        onLoaded: {
            const values = {}
            const lines = text().split("\n")

            for (let i = 0; i < lines.length; i++) {
                const match = lines[i].match(
                    /^(\w+):\s+(\d+)\s+kB/
                )

                if (match)
                    values[match[1]] = Number(match[2])
            }

            // RAM
            const mt = values["MemTotal"] || 0
            const ma = values["MemAvailable"] || 0
            const mu = Math.max(0, mt - ma)

            root.ramPercent = mt > 0
                ? Math.round(100 * mu / mt)
                : 0

            root.ramUsed = (mu / 1048576).toFixed(1)
            root.ramTotal = (mt / 1048576).toFixed(1)

            // Swap
            const st = values["SwapTotal"] || 0
            const sf = values["SwapFree"] || 0
            const su = Math.max(0, st - sf)

            root.swapPercent = st > 0
                ? Math.round(100 * su / st)
                : 0

            root.swapUsed = (su / 1048576).toFixed(1)
            root.swapTotal = (st / 1048576).toFixed(1)
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: {
            if (!cpuFile.loading)
                cpuFile.reload()

            if (!memoryFile.loading)
                memoryFile.reload()
        }
    }

    Component.onCompleted: {
        cpuFile.reload()
        memoryFile.reload()
    }

    Row {
        id: metricsRow
        spacing: 9

        HoverHandler {
            onHoveredChanged: {
                root.metricsHovered = hovered
            }
        }

        Repeater {
            model: [
                {
                    name: "CPU",
                    icon: "󰻠",
                    value: root.cpuPercent
                },
                {
                    name: "RAM",
                    icon: "󰍛",
                    value: root.ramPercent
                },
                {
                    name: "SWAP",
                    icon: "󰓅",
                    value: root.swapPercent
                }
            ]

            delegate: Item {
                id: metric

                required property var modelData

                implicitWidth: metricRow.implicitWidth
                implicitHeight: metricRow.implicitHeight

                HoverHandler {
                    onHoveredChanged: {
                        if (hovered)
                            root.selectedMetric = metric.modelData.name
                    }
                }

                Row {
                    id: metricRow
                    spacing: 4

                    Text {
                        text: metric.modelData.icon
                        color: "#FFFFFF"
                        font.family: Theme.main
                        font.pixelSize: 20
                    }

                    Rectangle {
                        width: 30
                        height: 4
                        radius: 2
                        color: "#35404F"

                        anchors.verticalCenter: parent.verticalCenter

                        Rectangle {
                            width: parent.width
                                * Math.max(
                                    0,
                                    Math.min(
                                        100,
                                        metric.modelData.value
                                    )
                                ) / 100

                            height: parent.height
                            radius: 2

                            color: root.usageColor(
                                metric.modelData.value
                            )

                            Behavior on width {
                                NumberAnimation {
                                    duration: 180
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    PopupWindow {
        id: metricsTooltip

        anchor.item: metricsRow
        anchor.rect.x: 0
        anchor.rect.y: metricsRow.height + 8

        visible: root.metricsHovered

        implicitWidth: tooltipColumn.implicitWidth + 24
        implicitHeight: tooltipColumn.implicitHeight + 24
        color: "transparent"

        Rectangle {
            anchors.fill: parent

            radius: 8
            color: "#F0151A22"
            border.color: "#465363"
            border.width: 1

            Column {
                id: tooltipColumn

                anchors.fill: parent
                anchors.margins: 12
                spacing: 5

                Text {
                    text: root.selectedMetric
                        + " · " + root.selectedPercent() + "%"

                    color: root.usageColor(
                        root.selectedPercent()
                    )

                    font.family: Theme.main
                    font.pixelSize: 16
                    font.bold: true
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: "#465363"
                }

                Text {
                    text: "CPU usage "
                        + root.cpuPercent + "%"

                    color: "#F0F3F7"
                    font.family: Theme.main
                    font.pixelSize: 13
                }

                Text {
                    text: "RAM usage "
                        + root.ramPercent + "% ("
                        + root.ramUsed + " / "
                        + root.ramTotal + " GiB)"

                    color: "#F0F3F7"
                    font.family: Theme.main
                    font.pixelSize: 13
                }

                Text {
                    text: "Swap usage "
                        + root.swapPercent + "% ("
                        + root.swapUsed + " / "
                        + root.swapTotal + " GiB)"

                    color: "#F0F3F7"
                    font.family: Theme.main
                    font.pixelSize: 13
                }
            }
        }
    }
}
