import QtQuick
import QtQuick.Templates as T

T.AbstractButton {
    id: button

    property color accent: Colors.gold
    implicitWidth: label.implicitWidth + 2 * Theme.padding
    implicitHeight: 24
    hoverEnabled: true

    HoverHandler { cursorShape: Qt.PointingHandCursor }

    background: Rectangle {
        color: button.down ? Colors.grey2 : button.hovered || button.visualFocus ? Colors.grey1 : Colors.grey
        radius: Theme.radius
    }

    contentItem: Text {
        id: label
        text: button.text
        textFormat: Text.PlainText
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        color: button.accent
    }
}
