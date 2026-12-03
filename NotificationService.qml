pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// ─────────────────────────────────────────────────────────────────
// NotificationService — Fase 2 (Central de Notificações, parte 1/3).
//
// Implementa o próprio servidor de notificações (freedesktop spec)
// via Quickshell.Services.Notifications. Mantém dois arrays de dados
// simples (não as instâncias de Notification, que são destruídas):
//   - popups  -> toasts ativos (NotificationPopups.qml desenha)
//   - history -> histórico persistente em memória da sessão
//                (NotificationHistory.qml desenha)
//
// Ações (botões da notificação) continuam funcionando enquanto a
// notificação original seguir "tracked" — invokeAction() procura ela
// de volta em server.trackedNotifications.
// ─────────────────────────────────────────────────────────────────

Singleton {
    id: service

    readonly property int maxHistory: 50
    property var history: []
    property var popups: []

    property NotificationServer server: NotificationServer {
        keepOnReload: true
        actionsSupported: true
        actionIconsSupported: false
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: (notification) => {
            notification.tracked = true

            const timeoutMs = notification.expireTimeout > 0
                ? notification.expireTimeout * 1000
                : (notification.urgency === NotificationUrgency.Critical ? 8000 : 5000)

            const entry = {
                id: notification.id,
                summary: notification.summary || "",
                body: notification.body || "",
                appName: notification.appName || "Aplicativo",
                appIcon: notification.appIcon || "",
                image: notification.image || "",
                urgency: notification.urgency,
                time: Date.now(),
                timeoutMs: timeoutMs,
                actions: (notification.actions || []).map(function (a) {
                    return { identifier: a.identifier, text: a.text }
                })
            }

            service.history = [entry].concat(service.history).slice(0, service.maxHistory)
            service.popups = service.popups.concat([entry])
        }
    }

    function dismissPopup(notificationId) {
        service.popups = service.popups.filter(function (p) { return p.id !== notificationId })
    }

    function removeFromHistory(notificationId) {
        service.history = service.history.filter(function (h) { return h.id !== notificationId })
    }

    function clearHistory() {
        service.history = []
    }

    // dismiss "de verdade": avisa o app remetente, se a notificação
    // original ainda estiver viva, e tira do popup de qualquer forma.
    function dismiss(notificationId) {
        const tracked = service.server.trackedNotifications
        for (let i = 0; i < tracked.count; i++) {
            const n = tracked.get(i)
            if (n.id === notificationId) {
                n.dismiss()
                break
            }
        }
        service.dismissPopup(notificationId)
    }

    // executa uma action (botão) de uma notificação ainda viva
    function invokeAction(notificationId, identifier) {
        const tracked = service.server.trackedNotifications
        for (let i = 0; i < tracked.count; i++) {
            const n = tracked.get(i)
            if (n.id === notificationId) {
                const action = (n.actions || []).find(function (a) { return a.identifier === identifier })
                if (action) action.invoke()
                return
            }
        }
    }
}
