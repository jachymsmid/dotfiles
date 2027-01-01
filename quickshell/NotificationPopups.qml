import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: popups

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    anchors { top: true; right: true }
    margins { top: Theme.padding; right: Theme.padding }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notifications"
    color: "transparent"
    implicitWidth: 360
    implicitHeight: Math.max(1, stack.implicitHeight)
    visible: !NotificationHub.centerOpen && NotificationHub.banners.length > 0

    Column {
        id: stack
        width: popups.implicitWidth
        spacing: Theme.padding

        Repeater {
            model: ScriptModel { values: NotificationHub.banners }

            NotificationCard {
                required property var modelData
                entry: modelData
                width: stack.width
                banner: true
            }
        }
    }
}
