import QtQuick
import QtQuick.Controls

// ─────────────────────────────────────────────────────────────────
// ThemedSlider — Slider padrão do QtQuick.Controls restilizado com
// os tokens do Theme (trilho, preenchimento e alça). Evita repetir
// o mesmo background/handle em cada barra de volume/brilho.
// ─────────────────────────────────────────────────────────────────

Slider {
    id: control

    background: Rectangle {
        x: control.leftPadding
        y: control.topPadding + control.availableHeight / 2 - height / 2
        width: control.availableWidth
        height: 4
        radius: 2
        color: Theme.outline

        Rectangle {
            width: control.visualPosition * parent.width
            height: parent.height
            radius: 2
            color: Theme.primary
        }
    }

    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + control.availableHeight / 2 - height / 2
        width: 16
        height: 16
        radius: 8
        color: Theme.primary
        border.width: 2
        border.color: Theme.foregroundOnPrimary

        Behavior on x { enabled: !control.pressed; NumberAnimation { duration: Theme.animFast } }
    }
}
