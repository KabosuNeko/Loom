pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../lib/dwm.js" as Parse

// dwm's per-monitor tag state, pushed by `xprop -spy` whenever dwm republishes it
Singleton {
  id: root

  property var monitors: []
  // window ids, the focused one first: the launcher's window list and Alt+Tab follow it
  property var recent: []

  function monitorAt(screen) {
    return monitors.find(m => m.x === screen.x && m.y === screen.y) ?? null
  }

  // dwm's dock.c reads these root properties as commands (no ClientMessage tool needed)
  function view(tag) {
    Quickshell.execDetached(["xprop", "-root", "-f", "_DWM_VIEW", "32c", "-set", "_DWM_VIEW", String(tag)])
  }
  // the next (1) or previous (-1) tag on the focused monitor: touchpad swipes (touchegg)
  function stepTag(dir) {
    const m = monitors.find(m => m.focused)
    if (m) view(Parse.stepTag(m.tags, dir, 9))
  }
  // dwm's layouts[] in Suckless/dwm/config.def.h, same order; boxes are [x, y, w, h] in 0..1 for the layout previews
  readonly property var layouts: [
    { name: "Dwindle", glyph: "󰕴", boxes: [[0, 0, .5, 1], [.5, 0, .5, .5], [.5, .5, .25, .5], [.75, .5, .25, .25], [.75, .75, .25, .25]] },
    { name: "Tile", glyph: "󰙀", boxes: [[0, 0, .55, 1], [.55, 0, .45, .5], [.55, .5, .45, .5]] },
    { name: "Columns", glyph: "󰕪", boxes: [[0, 0, .3, 1], [.3, 0, .3, 1], [.6, 0, .4, .5], [.6, .5, .4, .5]] },
    { name: "Centered", glyph: "󰕬", boxes: [[.25, 0, .5, 1], [0, 0, .25, 1], [.75, 0, .25, 1]] },
    { name: "Floating", glyph: "󰕰", boxes: [[.05, .08, .55, .6], [.38, .34, .57, .6]] },
    { name: "Bstack", glyph: "󱒈", boxes: [[0, 0, 1, .55], [0, .55, .5, .45], [.5, .55, .5, .45]] },
    { name: "N-row grid", glyph: "󰕯", boxes: [[0, 0, .5, .5], [.5, 0, .5, .5], [0, .5, .33, .5], [.33, .5, .34, .5], [.67, .5, .33, .5]] },
    { name: "Deck", glyph: "󱇙", boxes: [[0, 0, .55, 1], [.62, .12, .38, .88], [.55, 0, .38, .88]] },
    { name: "Gapless grid", glyph: "󰕫", boxes: [[0, 0, .33, 1], [.33, 0, .34, .5], [.33, .5, .34, .5], [.67, 0, .33, .5], [.67, .5, .33, .5]] },
    { name: "Spiral", glyph: "󰪷", boxes: [[0, 0, .5, 1], [.5, 0, .5, .5], [.75, .5, .25, .5], [.5, .75, .25, .25], [.5, .5, .25, .25]] },
    { name: "Monocle", glyph: "󰕮", boxes: [[0, 0, 1, 1]] },
    { name: "Grid", glyph: "󰝘", boxes: [[0, 0, .5, .5], [.5, 0, .5, .5], [0, .5, .5, .5], [.5, .5, .5, .5]] },
    { name: "Bstack horiz", glyph: "󱒉", boxes: [[0, 0, 1, .55], [0, .55, 1, .225], [0, .775, 1, .225]] },
    { name: "Centered float", glyph: "󰕱", boxes: [[0, 0, .5, 1], [.5, 0, .5, 1], [.2, .15, .6, .7]] },
    { name: "Horiz grid", glyph: "󱇚", boxes: [[0, 0, .33, .5], [.33, 0, .34, .5], [.67, 0, .33, .5], [0, .5, .5, .5], [.5, .5, .5, .5]] }
  ]
  // the focused monitor's layouts[] index, -1 until dwm publishes it (or for a layout not listed here)
  readonly property int layout: {
    const l = monitors.find(m => m.focused)?.layout ?? -1
    return l >= 0 && l < layouts.length ? l : -1
  }

  function setLayout(i) {
    Quickshell.execDetached(["xprop", "-root", "-f", "_DWM_SETLAYOUT", "32c", "-set", "_DWM_SETLAYOUT", String(i)])
  }
  function cycleLayout(dir) {
    setLayout(((layout + dir) % layouts.length + layouts.length) % layouts.length)
  }
  function activate(window) {
    Quickshell.execDetached(["xprop", "-root", "-f", "_DWM_ACTIVATE", "32c", "-set", "_DWM_ACTIVATE", String(window)])
  }

  // asks a window to close, then waits up to 2 s for it to go: an app may ask about unsaved work and stay
  signal closed()
  function close(window) {
    closer.exec(["sh", "-c", 'xprop -root -f _DWM_CLOSE 32c -set _DWM_CLOSE "$1"; i=0; '
      + 'while [ "$i" -lt 20 ] && xprop -root _NET_CLIENT_LIST | grep -qw "$2"; do sleep 0.1; i=$((i + 1)); done',
      "sh", String(window), "0x" + window.toString(16)])
  }
  Process { id: closer; onExited: root.closed() }

  Process {
    running: true
    command: ["xprop", "-root", "-spy", "_DWM_MONITORS"]
    stdout: SplitParser { onRead: line => root.monitors = Parse.parseMonitors(line) }
  }
  Process {
    running: true
    command: ["xprop", "-root", "-spy", "_NET_ACTIVE_WINDOW"]
    stdout: SplitParser {
      onRead: line => {
        const id = parseInt(line.match(/0x[0-9a-f]+$/i)?.[0] ?? "0", 16)
        if (id !== 0) root.recent = [id].concat(root.recent.filter(w => w !== id)).slice(0, 100)
      }
    }
  }
}
