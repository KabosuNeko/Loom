pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Clipboard history, newest first, as { text, at } or { image: its file, at }; X11 tells Qt about every new owner.
// Off or expiring in Settings, since a password copied from a manager lands here too.
// shortcut: kept in memory, pictures in the runtime dir (also memory), the newest 10; lost on shell restart, persist it if that bites
Singleton {
  id: root

  property var history: []

  function wipe() { set([]) }
  function remove(entry) { set(history.filter(h => h !== entry)) }
  // a picture that left the history takes its file along
  function set(list) {
    const gone = history.filter(h => h.image && !list.some(k => k.image === h.image)).map(h => h.image)
    history = list
    if (gone.length > 0) Quickshell.execDetached(["rm", "-f", "--"].concat(gone))
  }
  function add(entry) {
    let images = 0
    set([entry].concat(history.filter(h => h.text !== entry.text || h.image !== entry.image))
      .filter(h => !h.image || ++images <= 10).slice(0, 50))
  }
  // puts an entry back on the clipboard
  function copy(entry) {
    if (entry.image) Quickshell.execDetached(["xclip", "-selection", "clipboard", "-t", "image/" + entry.image.split(".").pop(), "-i", entry.image])
    else Quickshell.clipboardText = entry.text
  }

  readonly property string imageDir: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/loom-clipboard"
  Component.onCompleted: Quickshell.execDetached(["rm", "-rf", imageDir])
  Process {
    id: grab
    command: [Settings.home("~/.local/bin/loom-clip-image"), root.imageDir]
    stdout: StdioCollector { onStreamFinished: if (text !== "" && Settings.s.clipboardHistory) root.add({ image: text, at: Date.now() }) }
  }

  Connections {
    target: Settings.s
    function onClipboardHistoryChanged() { if (!Settings.s.clipboardHistory) root.wipe() }
  }
  Timer {
    running: Settings.s.clipboardForgetMinutes > 0 && root.history.length > 0
    interval: 30000
    repeat: true
    onTriggered: root.set(root.history.filter(h => Date.now() - h.at < Settings.s.clipboardForgetMinutes * 60000))
  }

  Connections {
    target: Quickshell
    function onClipboardTextChanged() {
      const t = Quickshell.clipboardText
      // shortcut: entries over 64k characters are not kept in memory, persist or stream them if that bites
      if (!Settings.s.clipboardHistory) return
      if (t === "") grab.exec(grab.command)
      else if (t.trim() !== "" && t.length <= 65536) root.add({ text: t, at: Date.now() })
    }
  }
}
