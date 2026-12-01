import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

PanelWindow {
    id: settings
    signal closed()
    signal layoutSelected(string value)
    signal keyboardSelected(int value)
    signal languageSelected(int value)
    signal terminalSelected(int value)
    property string layout: "Órbita"
    property int keyboardIndex: 0
    property int languageIndex: 0
    property int terminalIndex: 0
    property string compositor: "Wayland"
    visible: false
    focusable: true
    anchors { top: true; bottom: true; left: true; right: true }
    color: "#99090a0e"

    Rectangle {
        width: Math.min(760, parent.width - 32)
        height: Math.min(680, parent.height - 32)
        anchors.centerIn: parent
        radius: 22
        color: "#17191f"
        border.color: "#343741"
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 16
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Configurações VANTYX"; font.pixelSize: 23; font.bold: true; color: "#f3f2f6"; Layout.fillWidth: true }
                Button { text: "Fechar"; onClicked: settings.closed() }
            }
            Label { text: "FAMÍLIA DE PAINÉIS"; color: "#d5ff70"; font.pixelSize: 11 }
            RowLayout {
                Layout.fillWidth: true
                Repeater {
                    model: ["Órbita", "Material", "Waffle"]
                    Button { required property string modelData; text: modelData + (settings.layout === modelData ? " ✓" : ""); Layout.fillWidth: true; onClicked: settings.layoutSelected(modelData) }
                }
            }
            Label { text: "ENTRADA E IDIOMA"; color: "#d5ff70"; font.pixelSize: 11 }
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Teclado padrão"; color: "#d9dae0"; Layout.fillWidth: true }
                ComboBox { model: ["Português (Brasil) · ABNT2", "English (US)", "English (UK)", "Español", "Deutsch", "Français"]; currentIndex: settings.keyboardIndex; onActivated: settings.keyboardSelected(currentIndex) }
            }
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Idioma da interface"; color: "#d9dae0"; Layout.fillWidth: true }
                ComboBox { model: ["Automático · sistema", "Português (Brasil)", "English", "Español", "Français", "Deutsch"]; currentIndex: settings.languageIndex; onActivated: settings.languageSelected(currentIndex) }
            }
            Label { text: "TERMINAL E IRIS"; color: "#d5ff70"; font.pixelSize: 11 }
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Terminal"; color: "#d9dae0"; Layout.fillWidth: true }
                ComboBox { model: ["foot", "kitty", "alacritty", "wezterm"]; currentIndex: settings.terminalIndex; onActivated: settings.terminalSelected(currentIndex) }
                Button { text: "Abrir config do IRIS"; onClicked: Quickshell.execDetached(["xdg-open", Quickshell.env("HOME") + "/.config/iris"]) }
            }
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Tema Fastfetch / Neofetch"; color: "#d9dae0"; Layout.fillWidth: true }
                Button { text: "Editar arquivo de configuração"; onClicked: Quickshell.execDetached(["xdg-open", Quickshell.env("HOME") + "/.config/fastfetch"]) }
            }
            Label { text: "Compositor Wayland: " + settings.compositor; color: "#9295a2" }
            Item { Layout.fillHeight: true }
            Label { text: "Preferências em ~/.config/vantyx/config.json"; color: "#777b88"; font.pixelSize: 11 }
        }
    }
    Keys.onEscapePressed: settings.closed()
}
