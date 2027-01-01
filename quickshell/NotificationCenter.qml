import QtQuick
import QtQuick.Layouts

BarPopup {
    id: center

    implicitWidth: 376
    onVisibleChanged: NotificationHub.centerOpen = visible

    RowLayout {
        Layout.fillWidth: true
        Layout.bottomMargin: Theme.outerGap
        Layout.leftMargin: Theme.outerGap
        Layout.preferredHeight: Theme.controlHeight

        Text {
            Layout.fillWidth: true
            text: "Notifications"
            color: Colors.white
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize + 2
            font.bold: true
        }

        NotificationButton {
            visible: NotificationHub.history.length > 0
            text: "Clear all"
            onClicked: NotificationHub.clearAll()
        }
    }

    Text {
        Layout.fillWidth: true
        Layout.preferredHeight: 72
        visible: NotificationHub.history.length === 0
        text: "No notifications"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        color: Colors.grey6
    }

    Flickable {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 480)
        visible: NotificationHub.history.length > 0
        contentWidth: width
        contentHeight: cards.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: cards
            width: center.implicitWidth - 2 * Theme.padding
            spacing: Theme.outerGap

            Repeater {
                model: center.visible ? NotificationHub.history : []

                NotificationCard {
                    required property var modelData
                    entry: modelData
                    width: cards.width
                }
            }
        }
    }
}
