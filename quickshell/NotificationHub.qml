pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: hub

    property bool centerOpen: false
    property var entries: []
    readonly property var history: entries.filter(e => !e.notice.transient)
    readonly property int unread: history.filter(e => e.unread).length
    readonly property var banners: entries.filter(e => e.showBanner).slice(0, 3)

    onCenterOpenChanged: {
        if (centerOpen) {
            for (const entry of entries.slice()) {
                entry.unread = false
                entry.showBanner = false
                if (entry.notice.transient)
                    entry.notice.expire()
            }
        }
    }

    function clearAll(): void {
        for (const entry of history.slice())
            entry.notice.dismiss()
    }

    NotificationServer {
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: notice => {
            notice.tracked = true
            const entry = entryFactory.createObject(hub, { notice })
            entry.refresh(notice.lastGeneration)
            if (hub.entries.length > 50)
                hub.entries[hub.entries.length - 1].notice.expire()
        }
    }

    // Keep actions live after the banner disappears. Transient messages skip history.
    Component {
        id: entryFactory

        Scope {
            id: entry
            required property Notification notice
            property string timestamp
            property bool unread
            property bool showBanner
            property bool hovered: false

            function refresh(restored: bool): void {
                if (!notice?.tracked) return
                timestamp = Qt.formatTime(new Date(), "hh:mm")
                unread = !hub.centerOpen && !restored
                showBanner = unread
                hub.entries = [entry, ...hub.entries.filter(e => e !== entry)]
                if (notice.transient && !showBanner)
                    notice.expire()
            }

            function update(): void {
                // A replacement may change several fields in the same event loop.
                Qt.callLater(entry.refresh, false)
                showBanner = false
            }

            Connections {
                target: entry.notice
                function onSummaryChanged() { entry.update() }
                function onBodyChanged() { entry.update() }
                function onImageChanged() { entry.update() }
                function onClosed() {
                    hub.entries = hub.entries.filter(e => e !== entry)
                    entry.destroy()
                }
            }

            Timer {
                readonly property int requested: entry.notice?.expireTimeout ?? -1
                interval: requested > 0 ? requested : 6000
                running: entry.showBanner && !entry.hovered && requested !== 0
                    && (requested > 0 || entry.notice?.urgency !== NotificationUrgency.Critical)
                onTriggered: {
                    entry.showBanner = false
                    if (entry.notice.transient)
                        entry.notice.expire()
                }
            }
        }
    }
}
