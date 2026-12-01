import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

PanelWindow {
    id: launcher
    signal closed()
    visible: false
    focusable: true
    anchors { top: true; bottom: true; left: true; right: true }
    color: "#99090a0e"

    Rectangle {
        width: Math.min(620, parent.width - 40)
        height: Math.min(560, parent.height - 70)
        anchors.centerIn: parent
        radius: 22
        color: "#191b22"
        border.color: "#383b47"
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14
            Label { text: "VANTYX · APLICATIVOS"; color: "#d5ff70"; font.pixelSize: 11; font.letterSpacing: 1.8 }
            TextField {
                id: search
                Layout.fillWidth: true
                placeholderText: "Buscar aplicativos…"
                focus: launcher.visible
                onTextChanged: appList.currentIndex = 0
                onAccepted: {
                    if (appList.currentItem && appList.currentItem.modelData) {
                        appList.currentItem.modelData.execute()
                        launcher.closed()
                    }
                }
                Keys.onEscapePressed: launcher.closed()
                Keys.onDownPressed: appList.incrementCurrentIndex()
                Keys.onUpPressed: appList.decrementCurrentIndex()
            }
            ListView {
                id: appList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: DesktopEntries.applications
                currentIndex: 0
                delegate: ItemDelegate {
                    required property var modelData
                    width: appList.width
                    visible: !search.text || modelData.name.toLowerCase().includes(search.text.toLowerCase())
                        || modelData.genericName.toLowerCase().includes(search.text.toLowerCase())
                    height: visible ? 48 : 0
                    text: modelData.name + (modelData.genericName ? "   ·   " + modelData.genericName : "")
                    highlighted: ListView.isCurrentItem
                    onClicked: { modelData.execute(); launcher.closed() }
                }
                Keys.onReturnPressed: {
                    if (currentItem && currentItem.modelData) currentItem.modelData.execute()
                    launcher.closed()
                }
                Keys.onEscapePressed: launcher.closed()
            }
            Label { text: "Enter abre  ·  Esc fecha"; color: "#818592"; font.pixelSize: 11 }
        }
    }
    onVisibleChanged: if (visible) search.forceActiveFocus()
    Keys.onEscapePressed: launcher.closed()
}
