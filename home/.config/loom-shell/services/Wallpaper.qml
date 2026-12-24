pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The wallpaper lives in Settings; feh paints the root with the chosen fit, Scheme recolours
Singleton {
  id: root

  // no trailing slash: thumbnails are named by the md5 of "<dir>/<file>", as the picker and the shell must both spell it
  readonly property string dir: Settings.home(Settings.s.wallpaperDir).replace(/(.)\/+$/, "$1")
  readonly property string current: Settings.s.wallpaper
  readonly property var fits: ["fill", "max", "scale", "center", "tile"]
  property string error: ""

  function apply(path) { Settings.s.wallpaper = path }

  // loom-thumbs makes them; thumbsMade bumps when a pass ends
  readonly property string thumbDir: Quickshell.env("HOME") + "/.cache/loom/thumbs"
  property int thumbsMade: 0
  function thumb(path) { return "file://" + thumbDir + "/" + Qt.md5(path) + ".jpg?" + thumbsMade }
  function makeThumbs() { if (!thumbs.running) thumbs.running = true }
  readonly property bool thumbsBusy: thumbs.running

  // another picture from the folder, never the current one
  function random() { if (!pick.running) pick.running = true }
  Timer { running: Settings.s.wallpaperMinutes > 0; repeat: true; interval: Settings.s.wallpaperMinutes * 60000; onTriggered: root.random() }
  Process {
    id: pick
    command: ["sh", "-c", 'find "$1" -maxdepth 1 -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \\) ! -path "$2" | shuf -n 1',
              "sh", root.dir, root.current]
    stdout: StdioCollector { onStreamFinished: if (text.trim() !== "") root.apply(text.trim()) }
  }
  Process {
    id: thumbs
    command: [Settings.home("~/.local/bin/loom-thumbs"), root.thumbDir, root.dir]
    onExited: root.thumbsMade++
  }

  function repaint() {
    if (current === "") return
    error = ""
    paint.command = ["feh", "--no-fehbg", "--bg-" + (fits.includes(Settings.s.wallpaperFit) ? Settings.s.wallpaperFit : "fill"), current]
    paint.running = true
  }

  Connections {
    target: Settings.s
    function onWallpaperChanged() { root.repaint() }
    function onWallpaperFitChanged() { root.repaint() }
  }
  Connections {
    target: Settings
    function onLoadedChanged() { root.repaint() }
  }
  Component.onCompleted: if (Settings.loaded) repaint()

  Process {
    id: paint
    stderr: StdioCollector { id: err }
    onExited: code => { if (code !== 0) root.error = err.text.trim().split("\n").pop() || "feh exited with " + code }
  }
}
