pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// ─────────────────────────────────────────────────────────────────
// Theme — Fase 1 (Fundação)
//
// Motor de tema do VANTYX. Inspirado no CONCEITO de theming automático
// do iNiR (Material You) e da Noctalia (paletas TOML) — implementação
// 100% original em QML, sem código copiado de nenhum dos dois.
//
// Como funciona:
//   - Define uma paleta padrão (dark) direto no código.
//   - Observa ~/.config/vantyx/colors.json e recarrega ao vivo se o
//     arquivo existir/mudar (JsonAdapter + FileView).
//   - Esse colors.json pode ser gerado por uma ferramenta externa de
//     extração de cor de wallpaper (ex: matugen, wallust) — o Theme
//     só consome o resultado, não faz a extração em si.
//
// Uso em qualquer outro .qml do mesmo diretório (sem precisar de
// import, já que pragma Singleton + mesmo diretório = tipo global):
//
//   Rectangle { color: Theme.surface; radius: Theme.radiusMd }
// ─────────────────────────────────────────────────────────────────

Singleton {
    id: theme

    readonly property string configHome: {
        const x = Quickshell.env("XDG_CONFIG_HOME")
        return (x && x.length) ? x : Quickshell.env("HOME") + "/.config"
    }

    // ---- Paleta (strings hex; QML converte string -> color sozinho) ----
    property color background:     adapter.background
    property color surface:        adapter.surface
    property color surfaceVariant: adapter.surfaceVariant
    property color primary:        adapter.primary
    property color foregroundOnPrimary:      adapter.foregroundOnPrimary
    property color accent:         adapter.accent
    property color text:           adapter.text
    property color subtext:        adapter.subtext
    property color outline:        adapter.outline
    property color danger:         adapter.danger
    property color success:        adapter.success

    property bool isDark: adapter.isDark

    // ---- Tokens de forma ----
    readonly property int radiusSm: 8
    readonly property int radiusMd: 14
    readonly property int radiusLg: 22

    // ---- Tokens de espaçamento ----
    readonly property int spacingXs: 4
    readonly property int spacingSm: 8
    readonly property int spacingMd: 12
    readonly property int spacingLg: 20

    // ---- Tokens de animação (ms) ----
    readonly property int animFast: 120
    readonly property int animNormal: 200
    readonly property int animSlow: 320

    function toggleMode() {
        adapter.isDark = !adapter.isDark
    }

    FileView {
        id: file
        path: theme.configHome + "/vantyx/colors.json"
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter

            property bool isDark: true

            // Paleta padrão — roxo/menta sobre carvão escuro.
            // Troque livremente, ou deixe uma ferramenta de extração
            // de wallpaper sobrescrever este arquivo em runtime.
            property string background:     "#1b1a22"
            property string surface:        "#242230"
            property string surfaceVariant: "#2e2b3d"
            property string primary:        "#b9a2ff"
            property string foregroundOnPrimary:      "#1b1a22"
            property string accent:         "#7ee8c7"
            property string text:           "#eae6f5"
            property string subtext:        "#9c97b3"
            property string outline:        "#3c3850"
            property string danger:         "#f38ba8"
            property string success:        "#7ee8c7"
        }
    }
}
