pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Io

// The session's notification server: history for the control center, toasts for the screen
Singleton {
  id: root

  readonly property bool dnd: Settings.s.dnd
  function toggleDnd() { Settings.s.dnd = !Settings.s.dnd }
  property var popups: []
  readonly property var history: server.trackedNotifications.values

  function hidePopup(n) { popups = popups.filter(p => p !== n) }
  function clear() { for (const n of history.slice()) n.dismiss() }
  // apps in the history and muted ones, for Settings > Notifications
  readonly property var apps: [...new Set(history.map(n => n.appName).filter(a => a !== "").concat(Settings.s.mutedApps))].sort()
  function setMuted(app, muted) {
    const m = Settings.s.mutedApps.filter(a => a !== app)
    Settings.s.mutedApps = muted ? m.concat([app]) : m
  }

  // one sound at a time: a burst of notifications plays once
  Process { id: sound; command: ["pw-play", "/usr/share/sounds/freedesktop/stereo/message.oga"] }

  NotificationServer {
    id: server
    keepOnReload: true
    bodySupported: true
    actionsSupported: true
    imageSupported: true
    onNotification: n => {
      n.tracked = true
      // the history keeps the newest 100: a chat app notifying all day would otherwise grow it for the whole session
      if (root.history.length > 100) root.history[0].dismiss()
      n.closed.connect(() => root.hidePopup(n))
      // kept across a shell reload: already shown once, stays in the history only
      if (n.lastGeneration) return
      const critical = n.urgency === NotificationUrgency.Critical
      if (critical || (!root.dnd && !Settings.s.mutedApps.includes(n.appName))) {
        root.popups = root.popups.concat([n]).slice(-Settings.s.popupMax)
        if (Settings.s.notifySound) sound.running = true
      }
    }
  }
}
