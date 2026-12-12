pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// The session's notification server: history for the control center, toasts for the screen
Singleton {
  id: root

  readonly property bool dnd: Settings.s.dnd
  function toggleDnd() { Settings.s.dnd = !Settings.s.dnd }
  property var popups: []
  readonly property var history: server.trackedNotifications.values

  function hidePopup(n) { popups = popups.filter(p => p !== n) }
  function clear() { for (const n of history.slice()) n.dismiss() }

  NotificationServer {
    id: server
    keepOnReload: true
    bodySupported: true
    actionsSupported: true
    imageSupported: true
    onNotification: n => {
      n.tracked = true
      n.closed.connect(() => root.hidePopup(n))
      if (!root.dnd || n.urgency === NotificationUrgency.Critical) root.popups = root.popups.concat([n])
    }
  }
}
