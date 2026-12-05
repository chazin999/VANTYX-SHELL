pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// ─────────────────────────────────────────────────────────────────
// ControlCenter — Fase 2.
//
// Painel flutuante com toggles rápidos, volume, brilho, perfil de
// energia e ações de sessão. Conceito inspirado na central de
// controle do iNiR e da Noctalia; todo o código aqui é original,
// escrito direto contra a API pública do Quickshell (PanelWindow,
// Process, IpcHandler) — nenhuma linha vem dos repositórios deles.
//
// Dependências externas (CLI tools que o painel chama; ajuste os
// comandos abaixo se sua distro usa outra coisa):
//   - NetworkManager (nmcli)      -> Wi-Fi
//   - bluetoothctl (BlueZ)        -> Bluetooth
//   - dunst (dunstctl)            -> Não perturbe
//   - wlsunset                    -> Luz noturna
//   - wireplumber (wpctl)         -> Volume
//   - brightnessctl               -> Brilho
//   - power-profiles-daemon       -> Perfil de energia
//   - systemd / loginctl / niri   -> Ações de sessão
//
// Controle via IPC (qs ipc call controlcenter toggle), pra ligar a
// um atalho no niri-vantyx.kdl.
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

    anchors { top: true; right: true }
    margins { top: 8; right: 8 }
    implicitWidth: 400
    implicitHeight: content.implicitHeight + Theme.spacingLg * 2

    IpcHandler {
        target: "controlcenter"
        function toggle(): void { root.toggle() }
        function show(): void   { root.show() }
        function hide(): void   { root.hide() }
    }

    Keys.onEscapePressed: root.hide()

    // ---------------- estado ----------------
    property bool wifiOn: false
    property bool btOn: false
    property bool dndOn: false
    property bool nightLightOn: false
    property real volume: 0
    property bool muted: false
    property real brightnessPct: 1.0
    property string powerProfile: "balanced"

    // ---------------- polling (só enquanto o painel está visível) ----------------
    Timer {
        interval: 4000
        running: root.panelVisible
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            wifiStatus.running = true
            btStatus.running = true
            dndStatus.running = true
            volumeStatus.running = true
            brightnessStatus.running = true
        }
    }

    // ---------------- Wi-Fi ----------------
    Process {
        id: wifiStatus
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector {
            onStreamFinished: root.wifiOn = text.trim() === "enabled"
        }
    }
    function toggleWifi() {
        const next = !root.wifiOn
        Quickshell.execDetached(["nmcli", "radio", "wifi", next ? "on" : "off"])
        root.wifiOn = next
    }

    // ---------------- Bluetooth ----------------
    Process {
        id: btStatus
        command: ["bluetoothctl", "show"]
        stdout: StdioCollector {
            onStreamFinished: root.btOn = text.indexOf("Powered: yes") !== -1
        }
    }
    function toggleBluetooth() {
        const next = !root.btOn
        Quickshell.execDetached(["bluetoothctl", "power", next ? "on" : "off"])
        root.btOn = next
    }

    // ---------------- Não perturbe (dunst) ----------------
    Process {
        id: dndStatus
        command: ["dunstctl", "is-paused"]
        stdout: StdioCollector {
            onStreamFinished: root.dndOn = text.trim() === "true"
        }
    }
    function toggleDnd() {
        const next = !root.dndOn
        Quickshell.execDetached(["dunstctl", "set-paused", next ? "true" : "false"])
        root.dndOn = next
    }

    // ---------------- Luz noturna (wlsunset) ----------------
    // Mantido como processo filho do próprio painel: ligar = iniciar,
    // desligar = matar o processo.
    Process {
        id: nightLightProc
        command: ["wlsunset", "-t", "4000", "-T", "6500"]
    }
    function toggleNightLight() {
        nightLightProc.running = !nightLightProc.running
        root.nightLightOn = nightLightProc.running
    }

    // ---------------- Volume (wireplumber) ----------------
    Process {
        id: volumeStatus
        command: ["sh", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/Volume:\s*([\d.]+)/)
                if (m) root.volume = Math.round(parseFloat(m[1]) * 100)
                root.muted = text.indexOf("MUTED") !== -1
            }
        }
    }
    function setVolume(v) {
        root.volume = v
        Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", (v / 100).toFixed(2)])
    }
    function toggleMute() {
        root.muted = !root.muted
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
    }

    // ---------------- Brilho ----------------
    Process {
        id: brightnessStatus
        command: ["sh", "-c", "brightnessctl -m | cut -d, -f4 | tr -d '%'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const v = parseFloat(text.trim())
                if (!isNaN(v)) root.brightnessPct = v / 100
            }
        }
    }
    function setBrightness(v) {
        root.brightnessPct = v
        Quickshell.execDetached(["brightnessctl", "set", Math.round(v * 100) + "%"])
    }

    // ---------------- Perfil de energia ----------------
    function setPowerProfile(p) {
        root.powerProfile = p
        Quickshell.execDetached(["powerprofilesctl", "set", p])
    }

    // ---------------- Ações de sessão ----------------
    function lock()     { Quickshell.execDetached(["loginctl", "lock-session"]) }
    function suspend()  { Quickshell.execDetached(["systemctl", "suspend"]) }
    function reboot()   { Quickshell.execDetached(["systemctl", "reboot"]) }
    function shutdown() { Quickshell.execDetached(["systemctl", "poweroff"]) }

    // ---------------- UI ----------------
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
            spacing: Theme.spacingMd

            GridLayout {
                columns: 4
                rowSpacing: Theme.spacingSm
                columnSpacing: Theme.spacingSm
                Layout.fillWidth: true

                QuickToggle { label: "Wi-Fi";        icon: "📶"; active: root.wifiOn;        onClicked: root.toggleWifi() }
                QuickToggle { label: "Bluetooth";     icon: "🔵"; active: root.btOn;          onClicked: root.toggleBluetooth() }
                QuickToggle { label: "Não perturbe";  icon: "🌙"; active: root.dndOn;         onClicked: root.toggleDnd() }
                QuickToggle { label: "Luz noturna";   icon: "🔆"; active: root.nightLightOn;  onClicked: root.toggleNightLight() }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingXs

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: root.muted ? "🔇" : "🔊"
                        color: Theme.text
                        MouseArea { anchors.fill: parent; onClicked: root.toggleMute() }
                    }
                    Text { text: "Volume"; color: Theme.subtext; font.pixelSize: 12; Layout.fillWidth: true }
                    Text { text: root.volume + "%"; color: Theme.subtext; font.pixelSize: 12 }
                }
                ThemedSlider {
                    Layout.fillWidth: true
                    from: 0; to: 150
                    value: root.volume
                    onMoved: root.setVolume(value)
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingXs

                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "☀️"; color: Theme.text }
                    Text { text: "Brilho"; color: Theme.subtext; font.pixelSize: 12; Layout.fillWidth: true }
                    Text { text: Math.round(root.brightnessPct * 100) + "%"; color: Theme.subtext; font.pixelSize: 12 }
                }
                ThemedSlider {
                    Layout.fillWidth: true
                    from: 0.05; to: 1.0
                    value: root.brightnessPct
                    onMoved: root.setBrightness(value)
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingXs

                Repeater {
                    model: ["power-saver", "balanced", "performance"]
                    delegate: Rectangle {
                        required property string modelData
                        Layout.fillWidth: true
                        implicitHeight: 32
                        radius: Theme.radiusSm
                        color: root.powerProfile === modelData ? Theme.primary : Theme.surfaceVariant

                        Text {
                            anchors.centerIn: parent
                            font.pixelSize: 11
                            color: root.powerProfile === modelData ? Theme.foregroundOnPrimary : Theme.text
                            text: modelData === "power-saver" ? "Economia"
                                : modelData === "balanced" ? "Equilibrado" : "Desempenho"
                        }
                        MouseArea { anchors.fill: parent; onClicked: root.setPowerProfile(modelData) }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingSm

                Repeater {
                    model: [
                        { icon: "🔒", action: "lock" },
                        { icon: "💤", action: "suspend" },
                        { icon: "↻",  action: "reboot" },
                        { icon: "⏻",  action: "shutdown" }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 36
                        radius: Theme.radiusSm
                        color: Theme.surfaceVariant

                        Text { anchors.centerIn: parent; text: modelData.icon; font.pixelSize: 16; color: Theme.text }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                if (modelData.action === "lock") root.lock()
                                else if (modelData.action === "suspend") root.suspend()
                                else if (modelData.action === "reboot") root.reboot()
                                else if (modelData.action === "shutdown") root.shutdown()
                            }
                        }
                    }
                }
            }
        }
    }
}
