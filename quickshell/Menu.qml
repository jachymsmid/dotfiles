import QtQuick
import QtQuick.Layouts

BarPopup {
    id: root
    implicitWidth: 252

    Loader {
        id: stats
        active: root.visible
        visible: false
        sourceComponent: SystemStats {}
    }

    StatRow {
        label: "Battery"
        value: stats.item?.battery ?? ""
        visible: value !== ""
        accent: Colors.light_green
    }
    StatRow {
        label: "Brightness"
        value: stats.item?.brightness ?? ""
        visible: value !== ""
        accent: Colors.gold
    }
    StatRow {
        label: "Volume"
        value: stats.item?.volume ?? "…"
        accent: Colors.pink
    }
    StatRow {
        label: "Network"
        value: stats.item?.network ?? "…"
        accent: Colors.light_blue
    }
    StatRow {
        label: "CPU"
        value: stats.item?.cpu ?? "…"
        accent: Colors.orange
    }
    StatRow {
        label: "GPU"
        value: stats.item?.gpu ?? "…"
        accent: Colors.light_green
    }
    StatRow {
        label: "RAM"
        value: stats.item?.ram ?? "…"
        accent: Colors.yellow
    }

    component StatRow: Rectangle {
        id: row
        required property string label
        required property string value
        required property color accent

        Layout.fillWidth: true
        implicitHeight: Theme.controlHeight
        radius: Theme.radius
        color: Colors.dark_grey

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Theme.padding
            anchors.rightMargin: Theme.padding
            spacing: Theme.padding

            Text {
                text: row.label
                color: Colors.white
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }

            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                text: row.value
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: row.accent
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }
        }
    }
}
