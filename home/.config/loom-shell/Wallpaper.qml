pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// wal recolours the session (colors.json for the shell, xrdb for dwm), feh paints the root.
// .xinitrc repaints from ~/.cache/wal/wal, so wal's record is the only saved state.
Singleton {
  id: root

  readonly property string dir: Quickshell.env("HOME") + "/Pictures/Wallpapers"
  property string current: ""
  property bool busy: false
  property string error: ""

  function apply(path) {
    if (busy) return
    busy = true
    error = ""
    proc.command = ["sh", "-c", "wal -q -n -i \"$1\" && feh --no-fehbg --bg-fill \"$1\"", "sh", path]
    proc.running = true
  }

  FileView {
    path: Quickshell.env("HOME") + "/.cache/wal/wal"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.current = text().trim()
  }

  Process {
    id: proc
    stderr: StdioCollector { id: err }
    onExited: code => {
      root.busy = false
      if (code !== 0) root.error = err.text.trim().split("\n").pop() || "wal exited with " + code
    }
  }
}
