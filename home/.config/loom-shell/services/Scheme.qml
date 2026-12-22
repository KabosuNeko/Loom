pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../lib/palette.js" as Lib

// The session palette from pywal16's colours for the wallpaper (Lib.palette lifts them), or a fixed theme (Settings.s.theme):
// the shell reads `colors`, dwm and X clients get *color0..15 (slock its slock.*) through xrdb, kitty loom-colors.conf, fish pywal16's colors.fish
Singleton {
  id: root

  property var colors: []
  property string accent: ""
  readonly property var themes: Lib.themes
  readonly property string theme: Settings.s.theme
  onThemeChanged: update()
  Connections {
    target: Settings.s
    function onAccentColorChanged() { root.update() }
    function onBorderColorChanged() { root.update() }
  }

  // One scan at a time (a stopped one leaves its wal writing the file): a scan for a picture no longer the wallpaper
  // is dropped, and the current one scanned next. The work on files and apps is loom-colors'
  readonly property string tool: Settings.home("~/.local/bin/loom-colors")
  readonly property string path: Settings.s.wallpaper
  property var scanned: []
  property string scanning: ""
  onPathChanged: scan.next()
  Component.onCompleted: scan.next()
  Process {
    id: scan
    // command set here, not bound: a binding on root.path would still hold the old picture when onPathChanged starts it
    function next() {
      if (running || root.path === "" || root.scanning === root.path) return
      root.scanning = root.path
      command = [root.tool, "scan", root.path]
      running = true
    }
    onRunningChanged: next()
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const j = JSON.parse(text)
          if (j.wallpaper !== root.path) return
          root.scanned = Lib.palette([...Array(16).keys()].map(i => j.colors["color" + i]))
        } catch (e) { return }
        root.update()
      }
    }
  }

  function update() {
    const t = Lib.themes[theme]
    const p = t ? t.colors : scanned
    if (p.length !== 16) return
    colors = p
    const own = Settings.s.accentColor
    accent = /^#[0-9a-f]{6}$/i.test(own) ? own : t ? t.accent : p[1]
    const bc = Settings.s.borderColor
    // a pywal colour file
    const wal = JSON.stringify({ wallpaper: Wallpaper.current, alpha: "100",
                                 special: { background: p[0], foreground: p[7], cursor: p[7] },
                                 colors: p.reduce((o, c, i) => (o["color" + i] = c, o), {}) }, null, 2)
    const res = p.map((c, i) => "*color" + i + ": " + c).concat(["*background: " + p[0], "*foreground: " + p[7],
                                                                "slock.init: " + p[0], "slock.input: " + accent, "slock.text: " + p[7],
                                                                // always written: a merge never drops an older value
                                                                "dwm.selbordercolor: " + (bc === "accent" ? accent : /^#[0-9a-f]{6}$/i.test(bc) ? bc : p[8])])
    const kitty = p.map((c, i) => "color" + i + " " + c).concat(["background " + p[0], "foreground " + p[7], "cursor " + p[7],
                                                              "selection_background " + accent, "selection_foreground " + p[0]])
    Quickshell.execDetached([tool, "apply", res.join("\n"), kitty.join("\n"), wal, accent].concat(Lib.folderShades(accent)))
  }
}
