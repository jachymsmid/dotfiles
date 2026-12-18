import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

Scope {
    id: root

    readonly property string battery: {
        const device = UPower.displayDevice
        if (!device?.ready || !device.isPresent || !Number.isFinite(device.percentage)
                || device.percentage < 0 || device.percentage > 1) return ""
        return Math.round(device.percentage * 100) + "%"
    }
    readonly property string brightness: backlight.value
    readonly property string volume: {
        const audio = Pipewire.defaultAudioSink?.audio
        if (!audio) return "No output"
        return audio.muted ? "Muted" : Math.round(audio.volume * 100) + "%"
    }
    readonly property string network: {
        if (Networking.backend === NetworkBackendType.None) return "Unavailable"
        const devices = Networking.devices.values.filter(device => device.connected)
        const wired = devices.some(device => device.type === DeviceType.Wired)
        const wifi = devices.find(device => device.type === DeviceType.Wifi)
        if (wired && wifi) return "Ethernet + Wi-Fi"
        if (wired) return "Ethernet"
        if (!wifi) return "Disconnected"
        const ssid = wifi.networks.values.find(network => network.connected)?.name
        return ssid ? "Wi-Fi · " + ssid : "Wi-Fi"
    }
    property string cpu: "…"
    readonly property string gpu: gpuUsage.value ? gpuUsage.value.split("\n").join(" · ") : "Unavailable"
    readonly property string ram: {
        const info = memoryInfo.text()
        const total = Number(/^MemTotal:\s+(\d+)/m.exec(info)?.[1])
        const available = Number(/^MemAvailable:\s+(\d+)/m.exec(info)?.[1])
        if (!total || !Number.isFinite(available)) return "Unavailable"
        return ((total - available) / 1048576).toFixed(1) + " / "
             + (total / 1048576).toFixed(1) + " GiB"
    }

    PwObjectTracker {
        objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
    }

    Poller {
        id: gpuUsage
        interval: 2000
        command: `if command -v nvidia-smi >/dev/null; then
            nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null |
                awk '/^[[:space:]]*[0-9]+[[:space:]]*$/ { print "NVIDIA " $1 "%" }'
        fi
        for device in /sys/class/drm/card[0-9]*/device; do
            [ -r "$device/gpu_busy_percent" ] || continue
            read -r usage < "$device/gpu_busy_percent" || continue
            case "$usage" in ''|*[!0-9]*) continue ;; esac
            read -r vendor < "$device/vendor" || continue
            case "$vendor" in
                0x1002) name=AMD ;;
                0x8086) name=Intel ;;
                *) name=GPU ;;
            esac
            echo "$name $usage%"
        done`
    }

    Poller {
        id: backlight
        interval: 3000
        command: `for device in /sys/class/backlight/*; do
            [ -r "$device/max_brightness" ] || continue
            read -r maximum < "$device/max_brightness" || continue
            [ "$maximum" -gt 0 ] || continue
            read -r level < "$device/brightness" || continue
            echo "$(( (100 * level + maximum / 2) / maximum ))%"
            break
        done`
    }

    FileView {
        id: memoryInfo
        path: "/proc/meminfo"
    }

    FileView {
        id: cpuInfo
        path: "/proc/stat"
        property double previousTotal: 0
        property double previousIdle: 0

        onLoaded: {
            // Guest times are already included in the first two CPU counters.
            const ticks = text().split("\n", 1)[0].trim().split(/\s+/).slice(1, 9).map(Number)
            if (ticks.length < 5) {
                root.cpu = "Unavailable"
                return
            }
            const total = ticks.reduce((sum, tick) => sum + tick, 0)
            const idle = ticks[3] + ticks[4]
            if (previousTotal > 0 && total > previousTotal) {
                const busy = 1 - (idle - previousIdle) / (total - previousTotal)
                root.cpu = Math.round(Math.max(0, Math.min(1, busy)) * 100) + "%"
            }
            previousTotal = total
            previousIdle = idle
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            cpuInfo.reload()
            memoryInfo.reload()
        }
    }
}
