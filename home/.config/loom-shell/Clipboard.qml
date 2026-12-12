pragma Singleton
import QtQuick
import Quickshell

// Text clipboard history, newest first; X11 tells Qt about every new owner
// shortcut: text only and kept in memory (lost on shell restart), persist it if that bites
Singleton {
  id: root

  property var history: []

  function wipe() { history = [] }

  Connections {
    target: Quickshell
    function onClipboardTextChanged() {
      const t = Quickshell.clipboardText
      if (t.trim() !== "") root.history = [t].concat(root.history.filter(h => h !== t)).slice(0, 50)
    }
  }
}
