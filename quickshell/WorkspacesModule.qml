import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

RowLayout {
    spacing: Theme.innerGap

    Repeater {
        model: Hyprland.workspaces

        Pill {
            id: workspace
            required property HyprlandWorkspace modelData

            label: modelData.name
            highlighted: modelData.focused
            textColor: highlighted ? Colors.gold : Colors.white

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: workspace.modelData.activate()
            }
        }
    }
}
