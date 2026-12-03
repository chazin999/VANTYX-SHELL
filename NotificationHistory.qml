pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// ─────────────────────────────────────────────────────────────────
// NotificationHistory — Fase 2 (Central de Notificações, parte 3/3).
// Painel com o histórico completo. Controle via IPC:
//   qs ipc call notifications toggle
// ─────────────────────────────────────────────────────────────────

PanelWindow {
    id: root

    property bool panelVisible: false
    function toggle() { panelVisible = !panelVisible }
    function show()   { panelVisible = true }
    function hide()   { panelVisible = false }

    visible: panelVisible
    color: "transparent"
    focusable: true
    aboveWindows: true

    // Por padrão, ao lado da Central de Controle (que tem 400px + 8px
    // de margem). Ajuste conforme o layout final da sua barra.
    anchors { top: true; right: true }
    margins { top: 8; right: 416 }
    implicitWidth: 360
    implicitHeight: 520

    IpcHandler {
        target: "notifications"
        function toggle(): void { root.toggle() }
        function show(): void   { root.show() }
        function hide(): void   { root.hide() }
    }

    Keys.onEscapePressed: root.hide()

    Rectangle {
        id: content
        anchors.fill: parent
        radius: Theme.radiusLg
        color: Theme.surface
        border.width: 1
        border.color: Theme.outline

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.spacingLg
            spacing: Theme.spacingSm

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Notificações"; color: Theme.text; font.pixelSize: 14; font.bold: true; Layout.fillWidth: true }
                Text {
                    text: "Limpar tudo"
                    color: Theme.subtext
                    font.pixelSize: 11
                    visible: NotificationService.history.length > 0
                    MouseArea { anchors.fill: parent; onClicked: NotificationService.clearHistory() }
                }
            }

            Text {
                visible: NotificationService.history.length === 0
                text: "Nenhuma notificação por aqui."
                color: Theme.subtext
                font.pixelSize: 12
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Theme.spacingLg
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: Theme.spacingSm
                model: NotificationService.history

                delegate: Rectangle {
                    id: item
                    required property var modelData

                    width: ListView.view ? ListView.view.width : 0
                    implicitHeight: col.implicitHeight + Theme.spacingMd * 2
                    radius: Theme.radiusMd
                    color: Theme.surfaceVariant

                    ColumnLayout {
                        id: col
                        anchors.fill: parent
                        anchors.margins: Theme.spacingMd
                        spacing: Theme.spacingXs

                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: item.modelData.appName; color: Theme.subtext; font.pixelSize: 11; Layout.fillWidth: true }
                            Text {
                                text: "✕"
                                color: Theme.subtext
                                font.pixelSize: 11
                                MouseArea { anchors.fill: parent; onClicked: NotificationService.removeFromHistory(item.modelData.id) }
                            }
                        }
                        Text {
                            text: item.modelData.summary
                            color: Theme.text
                            font.pixelSize: 13
                            font.bold: true
                            wrapMode: Text.Wrap
                            Layout.fillWidth: true
                        }
                        Text {
                            visible: item.modelData.body.length > 0
                            text: item.modelData.body
                            textFormat: Text.PlainText
                            color: Theme.subtext
                            font.pixelSize: 12
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                }
            }
        }
    }
}
