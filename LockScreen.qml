pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import Quickshell.Io

// ─────────────────────────────────────────────────────────────────
// LockScreen — Fase 2.
//
// Bloqueio de sessão de verdade via ext-session-lock-v1 (WlSessionLock)
// + autenticação local via PAM (PamContext). Conceito inspirado nas
// telas de bloqueio do iNiR/Noctalia; implementação própria sobre a
// API pública do Quickshell — nenhuma linha vem dos repositórios deles.
//
// IMPORTANTE (leia o INTEGRATION.md): PamContext exige um arquivo em
// /etc/pam.d/ chamado igual ao valor de `config` abaixo. Sem ele, a
// autenticação nunca inicia.
//
// AVISO DE SEGURANÇA DA PRÓPRIA DOC DO QUICKSHELL: se este processo
// morrer enquanto `locked` está true, o compositor mantém a tela
// travada e pintada de uma cor sólida (sem UI nenhuma) até reiniciar
// a sessão ou usar outro locker. Isso é intencional — é o que torna
// o lock seguro — mas teste bem antes de confiar nisso no dia a dia.
// ─────────────────────────────────────────────────────────────────

WlSessionLock {
    id: lock

    property string password: ""
    property string errorMessage: ""
    property bool authenticating: false

    IpcHandler {
        target: "lock"
        function lock(): void { doLock() }
    }

    function doLock() {
        errorMessage = ""
        password = ""
        locked = true
    }

    PamContext {
        id: pam
        config: "vantyx-lock"

        onResponseRequiredChanged: {
            if (responseRequired) respond(lock.password)
        }

        onCompleted: (result) => {
            lock.authenticating = false
            if (result === PamResult.Success) {
                lock.password = ""
                lock.errorMessage = ""
                lock.locked = false
            } else {
                lock.password = ""
                lock.errorMessage = result === PamResult.MaxTries
                    ? "Muitas tentativas. Espere um pouco."
                    : "Senha incorreta"
            }
        }

        onError: (err) => {
            lock.authenticating = false
            lock.errorMessage = "Erro de autenticação (veja os logs)"
        }
    }

    function tryUnlock() {
        if (authenticating || password.length === 0) return
        authenticating = true
        errorMessage = ""
        if (!pam.start()) {
            authenticating = false
            errorMessage = "Não foi possível iniciar a autenticação"
        }
    }

    surface: Component {
        WlSessionLockSurface {
            id: surfaceRoot
            property string clockText: Qt.formatTime(new Date(), "hh:mm")

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: surfaceRoot.clockText = Qt.formatTime(new Date(), "hh:mm")
            }

            Rectangle {
                anchors.fill: parent
                color: Theme.background

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: Theme.spacingLg
                    width: Math.min(360, parent.width - Theme.spacingLg * 2)

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: surfaceRoot.clockText
                        color: Theme.text
                        font.pixelSize: 56
                        font.bold: true
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        color: Theme.subtext
                        font.pixelSize: 14
                        text: Qt.formatDate(new Date(), "dddd, d 'de' MMMM")
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 48
                        radius: Theme.radiusMd
                        color: Theme.surface
                        border.width: 1
                        border.color: lock.errorMessage.length > 0 ? Theme.danger : Theme.outline

                        TextField {
                            id: passwordField
                            anchors.fill: parent
                            anchors.margins: 4
                            echoMode: TextInput.Password
                            placeholderText: "Senha"
                            color: Theme.text
                            background: Item {}
                            enabled: !lock.authenticating
                            onTextChanged: lock.password = text
                            onAccepted: lock.tryUnlock()
                            Component.onCompleted: forceActiveFocus()
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        visible: lock.errorMessage.length > 0
                        text: lock.errorMessage
                        color: Theme.danger
                        font.pixelSize: 12
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        visible: lock.authenticating
                        text: "Verificando…"
                        color: Theme.subtext
                        font.pixelSize: 12
                    }
                }
            }
        }
    }
}
