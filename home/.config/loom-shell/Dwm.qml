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

  function view(tag) {
    Quickshell.execDetached(["xdotool", "set_desktop", String(tag)])
  }

  Process {
    running: true
    command: ["xprop", "-root", "-spy", "_DWM_MONITORS"]
    stdout: SplitParser { onRead: line => root.monitors = Parse.parseMonitors(line) }
  }
}
