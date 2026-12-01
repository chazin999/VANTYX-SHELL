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
    property bool aboutOpen: false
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
                Label { text: settings.aboutOpen ? "Sobre o VANTYX" : "Configurações VANTYX"; font.pixelSize: 23; font.bold: true; color: "#f3f2f6"; Layout.fillWidth: true }
                Button { text: settings.aboutOpen ? "Configurações" : "Sobre"; onClicked: settings.aboutOpen = !settings.aboutOpen }
                Button { text: "Fechar"; onClicked: settings.closed() }
            }
            ColumnLayout {
                visible: !settings.aboutOpen
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 16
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
            ColumnLayout {
                visible: settings.aboutOpen
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 18
                Item { Layout.fillHeight: true }
                Image {
                    source: Qt.resolvedUrl("assets/vantyx-logo.svg")
                    sourceSize.width: 192
                    sourceSize.height: 192
                    Layout.preferredWidth: 192
                    Layout.preferredHeight: 192
                    Layout.alignment: Qt.AlignHCenter
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }
                Label {
                    text: "VANTYX"
                    color: "#f3f2f6"
                    font.pixelSize: 30
                    font.bold: true
                    Layout.alignment: Qt.AlignHCenter
                }
                Label {
                    text: "Shell Wayland em QML e Quickshell, feita para Umbriel e Niri."
                    color: "#c8cbd4"
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                    Layout.fillWidth: true
                }
                Label {
                    text: "A família inclui o IRIS e continua evoluindo."
                    color: "#9295a2"
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                    Layout.fillWidth: true
                }
                Item { Layout.fillHeight: true }
            }
        }
    }
    Keys.onEscapePressed: settings.closed()
}
