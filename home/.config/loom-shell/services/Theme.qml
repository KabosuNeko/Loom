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
  // the windows' corners (picom, Settings > Windows): the shell matches them
  readonly property int radius: Settings.s.cornerRadius

  readonly property color bg: (Scheme.colors ?? [])[0] ?? "#161616"
  readonly property color fg: (Scheme.colors ?? [])[7] ?? "#dadada"
  readonly property color accent: Scheme.accent || "#979797"
  // warnings (low battery) stay red whatever the wallpaper's palette: they have to read as warnings
  readonly property color danger: "#e5484d"
  readonly property color surface: Qt.lighter(bg, 1.6)
  readonly property color surface2: Qt.lighter(bg, 2.2)
  // secondary text: 1.25 keeps every built-in theme at 4.5:1 or more on its background (WCAG AA)
  readonly property color dim: Qt.darker(fg, 1.25)
  // every floating surface (bar islands, panels, popups, toasts) shares one translucency and edge
  readonly property color panel: Qt.rgba(bg.r, bg.g, bg.b, Settings.s.panelOpacity)
  readonly property color edge: Qt.rgba(accent.r, accent.g, accent.b, 0.5)
  // cards and buttons inside a panel: the panel shows through them the same way
  readonly property color card: Qt.rgba(surface.r, surface.g, surface.b, 0.55)
}
