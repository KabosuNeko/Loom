pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The wallpaper lives in Settings; feh paints the root with the chosen fit, Scheme recolours
Singleton {
  id: root

  readonly property string dir: Settings.home(Settings.s.wallpaperDir)
  readonly property string current: Settings.s.wallpaper
  readonly property var fits: ["fill", "max", "scale", "center", "tile"]
  property bool busy: paint.running
  property string error: ""

  function apply(path) { Settings.s.wallpaper = path }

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

  // one-time move from pywal: start from the wallpaper it last applied
  FileView {
    path: Settings.loaded && Settings.s.wallpaper === "" ? Quickshell.env("HOME") + "/.cache/wal/wal" : ""
    onLoaded: if (text().trim() !== "") Settings.s.wallpaper = text().trim()
  }

  Process {
    id: paint
    stderr: StdioCollector { id: err }
    onExited: code => { if (code !== 0) root.error = err.text.trim().split("\n").pop() || "feh exited with " + code }
  }
}
