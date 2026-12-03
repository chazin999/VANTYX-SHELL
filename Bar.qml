import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

PanelWindow {
    id: bar
    signal launcherRequested()
    signal settingsRequested()
    signal controlCenterRequested()
    signal notificationsRequested()
    property string compositor: ""
    property string layout: "Órbita"
    anchors { top: true; left: true; right: true }
    implicitHeight: 48
    exclusiveZone: 48
    color: "transparent"

    Rectangle {
        anchors { fill: parent; leftMargin: bar.layout === "Órbita" ? 10 : 0; rightMargin: bar.layout === "Órbita" ? 10 : 0; topMargin: bar.layout === "Órbita" ? 6 : 0 }
        radius: bar.layout === "Órbita" ? 16 : 0
        color: bar.layout === "Waffle" ? "#eb181a22" : "#e6111218"
        border.color: "#30333d"
        border.width: 1
    }

    Row {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        spacing: 10

        Button {
            text: "⊞"
            width: 34; height: 34
            anchors.verticalCenter: parent.verticalCenter
            onClicked: bar.launcherRequested()
            ToolTip.visible: hovered
            ToolTip.text: "Abrir aplicativos · Super+Espaço"
        }
        Button {
            text: "Visão geral"
            anchors.verticalCenter: parent.verticalCenter
            onClicked: {
                if (bar.compositor === "Niri")
                    Quickshell.execDetached(["niri", "msg", "action", "toggle-overview"])
                else
                    Quickshell.execDetached(["umbriel", "msg", "overview-toggle"])
            }
        }
        Label {
            text: Qt.formatDateTime(clock.date, "ddd, d MMM")
            anchors.verticalCenter: parent.verticalCenter
            color: "#c8cad3"
        }
        Item { width: Math.max(0, bar.width - 610); height: 1 }
        Label {
            text: Qt.formatDateTime(clock.date, "HH:mm")
            anchors.verticalCenter: parent.verticalCenter
            color: "#f2f1f5"
            font.bold: true
        }
        Button {
            text: "🔔"
            width: 34; height: 34
            anchors.verticalCenter: parent.verticalCenter
            onClicked: bar.notificationsRequested()
            ToolTip.visible: hovered
            ToolTip.text: "Notificações · Super+M"
        }
        Button {
            text: "◧"
            width: 34; height: 34
            anchors.verticalCenter: parent.verticalCenter
            onClicked: bar.controlCenterRequested()
            ToolTip.visible: hovered
            ToolTip.text: "Central de controle · Super+N"
        }
        Button {
            text: "⚙"
            width: 36; height: 34
            anchors.verticalCenter: parent.verticalCenter
            onClicked: bar.settingsRequested()
            ToolTip.visible: hovered
            ToolTip.text: "Configurações · Super+vírgula"
        }
    }
    SystemClock { id: clock; precision: SystemClock.Minutes }
}
