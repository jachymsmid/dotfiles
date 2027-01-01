import QtQuick
import Quickshell
import Quickshell.Services.UPower

Scope {
    id: root

    readonly property var warnings: [
        { level: 10, title: "Critically low battery", urgency: "critical", timeout: 0 },
        { level: 15, title: "Very low battery", urgency: "normal", timeout: 12000 },
        { level: 25, title: "Low battery", urgency: "normal", timeout: 6000 }
    ]
    readonly property bool onBattery: UPower.onBattery
    readonly property bool discharging: UPower.displayDevice.state === UPowerDeviceState.Discharging
    readonly property int percent: {
        const battery = UPower.displayDevice
        if (!battery?.ready || !battery.isPresent || !Number.isFinite(battery.percentage)
                || battery.percentage < 0 || battery.percentage > 1) return -1
        return Math.round(battery.percentage * 100)
    }

    PersistentProperties {
        id: alerts
        property int lastThreshold: 100
    }

    function checkBattery(): void {
        if (!onBattery) {
            alerts.lastThreshold = 100
            return
        }
        if (!discharging || percent < 0) return

        // After sleep or a sudden drop, send only the most urgent warning.
        const warning = warnings.find(w => percent <= w.level)
        if (!warning || warning.level >= alerts.lastThreshold) return
        alerts.lastThreshold = warning.level

        Quickshell.execDetached([
            "notify-send", "-a", "Battery", "-u", warning.urgency, "-t", String(warning.timeout),
            warning.title, percent + "% remaining. Connect your charger."
        ])
    }

    // Let UPower finish updating charge and power-source properties together.
    Component.onCompleted: Qt.callLater(root.checkBattery)
    onPercentChanged: Qt.callLater(root.checkBattery)
    onOnBatteryChanged: Qt.callLater(root.checkBattery)
    onDischargingChanged: Qt.callLater(root.checkBattery)
}
