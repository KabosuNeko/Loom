pragma Singleton
import QtQuick
import Quickshell

// Fonts from Settings, colours from Scheme (the wallpaper)
Singleton {
  readonly property string font: Settings.s.font
  readonly property int fontSize: Settings.s.fontSize
  // the bar window: islands of pillHeight, 6px from the top edge
  readonly property int barHeight: Settings.s.barHeight
  readonly property int pillHeight: barHeight - 12
  readonly property int barFontSize: Math.round((fontSize - 1) * Settings.s.barScale)
  readonly property int radius: 4

  readonly property color bg: (Scheme.colors ?? [])[0] ?? "#161616"
  readonly property color fg: (Scheme.colors ?? [])[7] ?? "#dadada"
  readonly property color accent: Scheme.accent || "#979797"
  readonly property color surface: Qt.lighter(bg, 1.6)
  readonly property color surface2: Qt.lighter(bg, 2.2)
  readonly property color dim: Qt.darker(fg, 1.8)
}
