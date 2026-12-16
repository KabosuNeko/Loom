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

  // notifications carry no time: when each arrived, by id, kept across a shell reload like the history
  PersistentProperties { id: kept; reloadableId: "notificationTimes"; property string times: "{}" }  // as text: an object cannot cross a reload
  readonly property var times: JSON.parse(kept.times)
  function setTime(id, time) { kept.times = JSON.stringify(Object.assign({}, times, { [id]: time })) }

  function hidePopup(n) { popups = popups.filter(p => p !== n) }
  // closed by the user, not by its time: later updates (a download's percent) go to the history only
  property var closed: []
  function closePopup(n) { closed = closed.concat([n]); hidePopup(n) }
  function clear() { for (const n of history.slice()) n.dismiss() }
  // apps in the history and muted ones, for Settings > Notifications
  readonly property var apps: [...new Set(history.map(n => n.appName).filter(a => a !== "").concat(Settings.s.mutedApps))].sort()
  function setMuted(app, muted) {
    const m = Settings.s.mutedApps.filter(a => a !== app)
    Settings.s.mutedApps = muted ? m.concat([app]) : m
  }

  // one sound at a time: a burst of notifications plays once
  Process { id: sound; command: ["pw-play", "/usr/share/sounds/freedesktop/stereo/message.oga"] }

  function show(n) {
    setTime(n.id, Date.now())
    if (n.urgency !== NotificationUrgency.Critical && (dnd || closed.includes(n) || Settings.s.mutedApps.includes(n.appName))) return
    const shown = popups.includes(n)
    popups = popups.filter(p => p !== n).concat([n]).slice(-Settings.s.popupMax)
    if (Settings.s.notifySound && !shown) sound.running = true
  }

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
      const id = n.id
      n.closed.connect(() => { root.hidePopup(n); root.closed = root.closed.filter(c => c !== n); root.setTime(id, undefined) })
      // an app can put new text in a notification it already sent: that is news too
      n.summaryChanged.connect(() => root.show(n))
      n.bodyChanged.connect(() => root.show(n))
      // kept across a shell reload: already shown once, stays in the history only
      if (!n.lastGeneration) root.show(n)
    }
  }
}
