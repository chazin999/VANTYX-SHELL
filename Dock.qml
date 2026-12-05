pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// ─────────────────────────────────────────────────────────────────
// Dock — Fase 2.
//
// Mostra apps fixados + janelas abertas via o protocolo
// zwlr-foreign-toplevel-management-v1 (ToplevelManager do Quickshell).
// Conceito inspirado nos docks do iNiR/Noctalia; implementação
// própria sobre a API pública do Quickshell.
//
// Observação: depende do compositor implementar esse protocolo. O
// Niri implementa; se o dock aparecer vazio com janelas abertas,
// confira a versão do compositor.
// ─────────────────────────────────────────────────────────────────

PanelWindow {
    id: root

    anchors { bottom: true }
    margins { bottom: 8 }
    implicitHeight: 64
    implicitWidth: Math.max(160, row.implicitWidth + Theme.spacingLg * 2)
    color: "transparent"
    focusable: false
    aboveWindows: true

    visible: ToplevelManager.toplevels.count > 0 || pinnedApps.length > 0

    // Apps fixados (favoritos) — edite à vontade; puxar de um
    // ~/.config/vantyx/dock.json fica pra Fase 3.
    property var pinnedApps: [
        { name: "Terminal", icon: "🖥️", exec: ["foot"] },
        { name: "Navegador", icon: "🌐", exec: ["firefox"] },
        { name: "Arquivos", icon: "📁", exec: ["nautilus"] }
    ]

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusLg
        color: Theme.surface
        border.width: 1
        border.color: Theme.outline

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: Theme.spacingSm

            Repeater {
                model: root.pinnedApps
                delegate: Rectangle {
                    id: pin
                    required property var modelData
                    implicitWidth: 44
                    implicitHeight: 44
                    radius: Theme.radiusMd
                    color: "transparent"

                    Text { anchors.centerIn: parent; text: pin.modelData.icon; font.pixelSize: 22 }
                    MouseArea { anchors.fill: parent; onClicked: Quickshell.execDetached(pin.modelData.exec) }
                }
            }

            Rectangle {
                visible: root.pinnedApps.length > 0 && ToplevelManager.toplevels.count > 0
                implicitWidth: 1
                implicitHeight: 32
                color: Theme.outline
            }

            Repeater {
                model: ToplevelManager.toplevels

                delegate: Rectangle {
                    id: win
                    required property Toplevel modelData
                    implicitWidth: 44
                    implicitHeight: 44
                    radius: Theme.radiusMd
                    color: win.modelData.activated ? Theme.primary : "transparent"

                    Text {
                        anchors.centerIn: parent
                        font.pixelSize: 18
                        color: win.modelData.activated ? Theme.foregroundOnPrimary : Theme.text
                        text: (win.modelData.appId || win.modelData.title || "?").substring(0, 1).toUpperCase()
                    }

                    Rectangle {
                        visible: !win.modelData.activated
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 4; height: 4; radius: 2
                        color: Theme.accent
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.MiddleButton) win.modelData.close()
                            else win.modelData.activate()
                        }
                    }
                }
            }
        }
    }
}
