pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications

// ─────────────────────────────────────────────────────────────────
// NotificationPopups — Fase 2 (Central de Notificações, parte 2/3).
// Desenha os toasts em NotificationService.popups. Cada card tem seu
// próprio Timer de expiração — não precisa de lógica externa.
// ─────────────────────────────────────────────────────────────────

PanelWindow {
    id: root

    anchors { top: true; right: true }
    margins { top: 8; right: 8 }
    implicitWidth: 340
    implicitHeight: list.implicitHeight
    color: "transparent"
    focusable: false
    aboveWindows: true
    visible: NotificationService.popups.length > 0

    ColumnLayout {
        id: list
        width: parent.width
        spacing: Theme.spacingSm

        Repeater {
            model: NotificationService.popups

            delegate: Rectangle {
                id: toast
                required property var modelData

                Layout.fillWidth: true
                implicitHeight: toastColumn.implicitHeight + Theme.spacingMd * 2
                radius: Theme.radiusMd
                color: Theme.surface
                border.width: 1
                border.color: toast.modelData.urgency === NotificationUrgency.Critical ? Theme.danger : Theme.outline

                Timer {
                    interval: toast.modelData.timeoutMs
                    running: true
                    onTriggered: NotificationService.dismissPopup(toast.modelData.id)
                }

                ColumnLayout {
                    id: toastColumn
                    anchors.fill: parent
                    anchors.margins: Theme.spacingMd
                    spacing: Theme.spacingXs

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingSm

                        Text {
                            text: toast.modelData.appName
                            color: Theme.subtext
                            font.pixelSize: 11
                            Layout.fillWidth: true
                        }
                        Text {
                            text: "✕"
                            color: Theme.subtext
                            font.pixelSize: 12
                            MouseArea { anchors.fill: parent; onClicked: NotificationService.dismiss(toast.modelData.id) }
                        }
                    }

                    Text {
                        text: toast.modelData.summary
                        color: Theme.text
                        font.pixelSize: 13
                        font.bold: true
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }

                    Text {
                        visible: toast.modelData.body.length > 0
                        text: toast.modelData.body
                        textFormat: Text.PlainText
                        color: Theme.subtext
                        font.pixelSize: 12
                        wrapMode: Text.Wrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    RowLayout {
                        visible: toast.modelData.actions.length > 0
                        Layout.fillWidth: true
                        spacing: Theme.spacingXs

                        Repeater {
                            model: toast.modelData.actions

                            delegate: Rectangle {
                                id: actionTile
                                required property var modelData

                                implicitHeight: 26
                                implicitWidth: actionLabel.implicitWidth + Theme.spacingMd
                                radius: Theme.radiusSm
                                color: Theme.surfaceVariant

                                Text {
                                    id: actionLabel
                                    anchors.centerIn: parent
                                    text: actionTile.modelData.text
                                    color: Theme.text
                                    font.pixelSize: 11
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: NotificationService.invokeAction(toast.modelData.id, actionTile.modelData.identifier)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
