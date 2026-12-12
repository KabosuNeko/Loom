pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "dwm.js" as Parse

// dwm's per-monitor tag state, pushed by `xprop -spy` whenever dwm republishes it
Singleton {
  id: root

  property var monitors: []

  function monitorAt(screen) {
    return monitors.find(m => m.x === screen.x && m.y === screen.y) ?? null
  }

  // dwm's dock.c reads these root properties as commands (no ClientMessage tool needed)
  function view(tag) {
    Quickshell.execDetached(["xprop", "-root", "-f", "_DWM_VIEW", "32c", "-set", "_DWM_VIEW", String(tag)])
  }
  // dwm's layouts[] in Suckless/dwm/config.def.h, same order
  readonly property var layouts: [
    { name: "Tile", glyph: "󰙀" }, { name: "Monocle", glyph: "󰕮" }, { name: "Spiral", glyph: "󰪷" },
    { name: "Dwindle", glyph: "󰕴" }, { name: "Deck", glyph: "󱇙" }, { name: "Bstack", glyph: "󱒈" },
    { name: "Bstack horiz", glyph: "󱒉" }, { name: "Grid", glyph: "󰝘" }, { name: "N-row grid", glyph: "󰕯" },
    { name: "Horiz grid", glyph: "󱇚" }, { name: "Gapless grid", glyph: "󰕫" }, { name: "Centered", glyph: "󰕬" },
    { name: "Centered float", glyph: "󰕱" }, { name: "Floating", glyph: "󰕰" }
  ]
  // the focused monitor's layouts[] index, -1 before a dwm that publishes it
  readonly property int layout: monitors.find(m => m.focused)?.layout ?? -1

  function setLayout(i) {
    Quickshell.execDetached(["xprop", "-root", "-f", "_DWM_SETLAYOUT", "32c", "-set", "_DWM_SETLAYOUT", String(i)])
  }
  function cycleLayout(dir) {
    setLayout(((layout + dir) % layouts.length + layouts.length) % layouts.length)
  }
  function activate(window) {
    Quickshell.execDetached(["xprop", "-root", "-f", "_DWM_ACTIVATE", "32c", "-set", "_DWM_ACTIVATE", String(window)])
  }

  Process {
    running: true
    command: ["xprop", "-root", "-spy", "_DWM_MONITORS"]
    stdout: SplitParser { onRead: line => root.monitors = Parse.parseMonitors(line) }
  }
}
