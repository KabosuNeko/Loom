pragma Singleton
import QtQuick
import Quickshell

// Text clipboard history, newest first, as { text, at }; X11 tells Qt about every new owner.
// Off or expiring in Settings, since a password copied from a manager lands here too.
// shortcut: text only and kept in memory (lost on shell restart), persist it if that bites
Singleton {
  id: root

  property var history: []

  function wipe() { history = [] }
  function remove(text) { history = history.filter(h => h.text !== text) }

  Connections {
    target: Settings.s
    function onClipboardHistoryChanged() { if (!Settings.s.clipboardHistory) root.wipe() }
  }
  Timer {
    running: Settings.s.clipboardForgetMinutes > 0 && root.history.length > 0
    interval: 30000
    repeat: true
    onTriggered: root.history = root.history.filter(h => Date.now() - h.at < Settings.s.clipboardForgetMinutes * 60000)
  }

  Connections {
    target: Quickshell
    function onClipboardTextChanged() {
      const t = Quickshell.clipboardText
      if (Settings.s.clipboardHistory && t.trim() !== "")
        root.history = [{ text: t, at: Date.now() }].concat(root.history.filter(h => h.text !== t)).slice(0, 50)
    }
  }
}
