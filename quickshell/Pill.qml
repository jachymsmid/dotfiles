import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property alias lable: root.label
    property color iconColor: Colors.white
    property color textColor: Colors.white
    property color bgColor: Colors.black
    property string textFont: Theme.fontFamily
    property string iconFont: Theme.fontFamily
    property int fontSize: Theme.fontSize
    property int maxLableWidth: 200
    property bool highlighted: false

    implicitWidth: row.implicitWidth + 2 * Theme.padding
    implicitHeight: Theme.controlHeight
    radius: Theme.radius
    color: bgColor
    border.width: Theme.borderWidth
    border.color: highlighted ? Theme.activeBorder : Theme.inactiveBorder

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: Theme.outerGap

        Text {
            visible: root.icon !== ""
            text: root.icon
            color: root.iconColor
            font.family: root.iconFont
            font.pixelSize: root.fontSize
        }

        Text {
            visible: root.label !== ""
            text: root.label
            color: root.textColor
            font.family: root.textFont
            font.pixelSize: root.fontSize
            elide: Text.ElideRight
            Layout.maximumWidth: root.maxLableWidth
        }
    }
}
