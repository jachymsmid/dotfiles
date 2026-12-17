import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

BarPopup {
    id: root
    implicitWidth: 168

    ActionButton {
        text: "Suspend"
        symbol: "☾"
        accent: Colors.gold
        onClicked: root.runAction("suspend")
    }

    ActionButton {
        text: "Restart"
        symbol: "↻"
        accent: Colors.light_blue
        onClicked: root.runAction("reboot")
    }

    ActionButton {
        text: "Shutdown"
        symbol: "⏻"
        accent: Colors.light_red
        onClicked: root.runAction("poweroff")
    }

    function runAction(action: string): void {
        root.visible = false
        Quickshell.execDetached(["systemctl", action])
    }

    component ActionButton: T.AbstractButton {
        id: button

        required property string symbol
        required property color accent

        Layout.fillWidth: true
        implicitHeight: Theme.controlHeight
        leftPadding: Theme.padding
        rightPadding: Theme.padding
        hoverEnabled: true

        HoverHandler { cursorShape: Qt.PointingHandCursor }

        background: Rectangle {
            radius: Theme.radius
            color: button.down ? Colors.grey2 : button.hovered ? Colors.grey1 : Colors.dark_grey
            border.width: button.visualFocus ? Theme.borderWidth : 0
            border.color: Theme.activeBorder
        }

        contentItem: RowLayout {
            spacing: Theme.padding

            Text {
                Layout.preferredWidth: 18
                horizontalAlignment: Text.AlignHCenter
                text: button.symbol
                color: button.accent
                font.family: Theme.fontFamily
                font.pixelSize: 16
            }

            Text {
                Layout.fillWidth: true
                text: button.text
                color: Colors.white
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }
        }
    }
}
