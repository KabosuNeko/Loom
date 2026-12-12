pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Palette from pywal (~/.cache/wal/colors.json), reloaded when wal rewrites it
Singleton {
  id: root

  readonly property string font: "Maple Mono NF"
  readonly property int fontSize: 12
  readonly property int barHeight: 26
  readonly property int radius: 4

  property color bg: "#161616"
  property color fg: "#dadada"
  property color accent: "#979797"
  readonly property color surface: Qt.lighter(bg, 1.6)
  readonly property color surface2: Qt.lighter(bg, 2.2)
  readonly property color dim: Qt.darker(fg, 1.8)

  FileView {
    path: Quickshell.env("HOME") + "/.cache/wal/colors.json"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      // wal truncates the file before writing it: keep the last palette on a partial read
      try {
        const wal = JSON.parse(text())
        root.bg = wal.special.background
        root.fg = wal.special.foreground
        root.accent = wal.colors.color1
      } catch (e) {}
    }
  }
}
