import QtQuick

// ─────────────────────────────────────────────────────────────────
// QuickToggle — tile de alternância reutilizável (Fase 2).
// Usado pela Central de Controle, mas serve pra qualquer grade de
// toggles futura (ex: painel rápido dentro do Launcher).
// ─────────────────────────────────────────────────────────────────

Item {
    id: root

    property string label: ""
    property string icon: ""
    property bool active: false

    signal clicked()
    signal longPressed()

    implicitWidth: 80
    implicitHeight: 76

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: Theme.radiusMd
        color: root.active ? Theme.primary : Theme.surfaceVariant
        border.width: root.active ? 0 : 1
        border.color: Theme.outline
        opacity: root.enabled ? 1.0 : 0.45
        scale: mouse.pressed ? 0.96 : 1.0

        Behavior on color { ColorAnimation { duration: Theme.animNormal } }
        Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }

        Column {
            anchors.centerIn: parent
            spacing: Theme.spacingXs

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.icon
                font.pixelSize: 20
                color: root.active ? Theme.foregroundOnPrimary : Theme.text
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.label
                font.pixelSize: 11
                color: root.active ? Theme.foregroundOnPrimary : Theme.subtext
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            enabled: root.enabled
            onClicked: root.clicked()
            onPressAndHold: root.longPressed()
        }
    }
}
