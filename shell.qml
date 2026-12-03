import Quickshell
import Quickshell.Io
import QtQuick

ShellRoot {
    id: root
    property bool launcherOpen: false
    property bool settingsOpen: false
    property alias layout: savedConfig.layout
    property alias keyboardIndex: savedConfig.keyboardIndex
    property alias languageIndex: savedConfig.languageIndex
    property alias terminalIndex: savedConfig.terminalIndex
    readonly property string compositor: {
        const desktop = (Quickshell.env("XDG_CURRENT_DESKTOP") + " " + Quickshell.env("XDG_SESSION_DESKTOP")).toLowerCase()
        if (Quickshell.env("NIRI_SOCKET") || desktop.includes("niri")) return "Niri"
        if (Quickshell.env("UMBRIEL_SOCKET") || desktop.includes("umbriel")) return "Umbriel"
        return "Wayland · compositor não detectado"
    }

    FileView {
        path: Quickshell.env("HOME") + "/.config/vantyx/config.json"
        watchChanges: true
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: savedConfig
            property string layout: "Órbita"
            property int keyboardIndex: 0
            property int languageIndex: 0
            property int terminalIndex: 0
        }
    }

    Variants {
        model: Quickshell.screens
        Bar {
            required property var modelData
            screen: modelData
            compositor: root.compositor
            layout: root.layout
            onLauncherRequested: root.launcherOpen = !root.launcherOpen
            onSettingsRequested: root.settingsOpen = !root.settingsOpen
            onControlCenterRequested: controlCenter.toggle()
            onNotificationsRequested: notificationHistory.toggle()
        }
    }

    Launcher { visible: root.launcherOpen; onClosed: root.launcherOpen = false }
    SettingsPanel {
        visible: root.settingsOpen
        layout: root.layout
        keyboardIndex: root.keyboardIndex
        languageIndex: root.languageIndex
        terminalIndex: root.terminalIndex
        compositor: root.compositor
        onLayoutSelected: value => root.layout = value
        onKeyboardSelected: value => root.keyboardIndex = value
        onLanguageSelected: value => root.languageIndex = value
        onTerminalSelected: value => root.terminalIndex = value
        onClosed: root.settingsOpen = false
    }

    // ---- Fase 1-2: fundação de tema + novos painéis ----
    // (NotificationService.qml é singleton e sobe sozinho assim que
    // NotificationPopups/NotificationHistory o referenciam.)
    ControlCenter { id: controlCenter }
    NotificationPopups { }
    NotificationHistory { id: notificationHistory }
    Dock { }

    IpcHandler {
        target: "vantyx"
        function toggleLauncher(): void { root.launcherOpen = !root.launcherOpen }
        function toggleSettings(): void { root.settingsOpen = !root.settingsOpen }
    }
}
