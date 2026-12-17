pragma Singleton

import QtQuick

QtObject {
    // Match general and decoration in ~/.config/hypr/hyprland.lua.
    readonly property int radius: 5
    readonly property int borderWidth: 2
    readonly property int innerGap: 2
    readonly property int outerGap: 4
    readonly property color activeBorder: "#ccffa500"
    readonly property color inactiveBorder: "#cc4b4b4b"

    readonly property int padding: outerGap * 2
    readonly property int controlHeight: 30
    readonly property string fontFamily: "Iosevka"
    readonly property int fontSize: 13
}
