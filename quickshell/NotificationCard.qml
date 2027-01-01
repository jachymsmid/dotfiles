import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications

Rectangle {
    id: card

    required property var entry
    property bool banner: false
    readonly property Notification notice: entry?.notice ?? null
    readonly property color accent: notice?.urgency === NotificationUrgency.Critical ? Colors.light_red
        : notice?.urgency === NotificationUrgency.Low ? Colors.light_blue : Colors.gold
    readonly property var defaultAction: notice?.actions.find(a => a.identifier === "default")

    implicitHeight: content.implicitHeight + 3 * Theme.padding
    radius: Theme.radius
    color: banner ? Colors.black : Colors.dark_grey
    border.width: banner ? Theme.borderWidth : 0
    border.color: accent

    Component.onDestruction: if (banner && entry) entry.hovered = false

    HoverHandler {
        cursorShape: card.defaultAction ? Qt.PointingHandCursor : Qt.ArrowCursor
        onHoveredChanged: if (card.banner && card.entry) card.entry.hovered = hovered
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => {
            if (event.button === Qt.RightButton)
                card.notice.dismiss()
            else
                card.defaultAction?.invoke()
        }
    }

    ColumnLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.padding * 1.5
        spacing: Theme.outerGap

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.padding

            Image {
                Layout.preferredWidth: 22
                Layout.preferredHeight: 22
                fillMode: Image.PreserveAspectFit
                sourceSize: Qt.size(44, 44)
                visible: status === Image.Ready
                source: {
                    const icon = card.notice?.image || card.notice?.appIcon || ""
                    if (!icon) return ""
                    if (icon.startsWith("/")) return "file://" + icon
                    // Show embedded images and local files. Missing theme icons render as a checkerboard.
                    if (icon.startsWith("file:") || icon.startsWith("image://qsimage/")) return icon
                    return ""
                }
            }

            Label {
                Layout.fillWidth: true
                text: card.notice?.appName || "Notification"
                color: card.accent
                font.bold: true
            }

            Label {
                text: card.entry?.timestamp ?? ""
                color: Colors.grey6
            }

            NotificationButton {
                text: "×"
                Accessible.name: "Dismiss notification"
                accent: hovered ? Colors.light_red : Colors.cream
                onClicked: card.notice.dismiss()
            }
        }

        Label {
            Layout.fillWidth: true
            visible: text.length > 0
            text: card.notice?.summary ?? ""
            font.bold: true
            font.pixelSize: Theme.fontSize + 2
            wrapMode: Text.Wrap
            maximumLineCount: card.banner ? 2 : 100
        }

        Label {
            Layout.fillWidth: true
            visible: text.length > 0
            text: card.notice?.body ?? ""
            wrapMode: Text.Wrap
            maximumLineCount: card.banner ? 4 : 100
            color: Colors.cream
        }

        Flow {
            id: actions
            Layout.fillWidth: true
            Layout.topMargin: Theme.outerGap
            spacing: Theme.outerGap
            visible: buttons.count > 0

            Repeater {
                id: buttons
                model: card.notice?.actions.filter(a => a.identifier !== "default") ?? []

                NotificationButton {
                    required property NotificationAction modelData
                    text: modelData.text
                    width: Math.min(implicitWidth, actions.width)
                    onClicked: modelData.invoke()
                }
            }
        }
    }

    component Label: Text {
        textFormat: Text.PlainText
        elide: Text.ElideRight
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        color: Colors.white
    }
}
