import Quickshell
import QtQuick
import QtQuick.Layouts

PopupWindow {
    default property alias content: column.data

    implicitHeight: column.implicitHeight + 2 * Theme.padding
    color: "transparent"
    grabFocus: true

    anchor {
        edges: Edges.Bottom | Edges.Right
        gravity: Edges.Bottom | Edges.Left
        margins.bottom: -Theme.outerGap
    }

    Rectangle {
        anchors.fill: parent
        color: Colors.black
        radius: Theme.radius
        border.width: Theme.borderWidth
        border.color: Theme.activeBorder

        ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: Theme.padding
            spacing: Theme.innerGap
        }
    }
}
