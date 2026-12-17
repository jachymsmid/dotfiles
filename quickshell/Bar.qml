import Quickshell
import QtQuick
import QtQuick.Layouts

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }
            margins {
                top: Theme.outerGap
                left: Theme.outerGap
                right: Theme.outerGap
            }

            implicitHeight: Theme.controlHeight
            color: "transparent"

            WorkspacesModule {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
            }

            Pill {
                anchors.centerIn: parent
                label: Time.time
                textColor: Colors.gold
            }

            RowLayout {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.innerGap

                Pill {
                    id: menuButton
                    icon: "󰍜"
                    highlighted: statsMenu.visible

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: statsMenu.visible = !statsMenu.visible
                    }

                    Menu {
                        id: statsMenu
                        anchor.item: menuButton
                    }
                }

                Pill {
                    id: powerButton
                    icon: "⏻"
                    iconColor: Colors.light_red
                    highlighted: powerMenu.visible

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: powerMenu.visible = !powerMenu.visible
                    }

                    PowerMenu {
                        id: powerMenu
                        anchor.item: powerButton
                    }
                }
            }
        }
    }
}
