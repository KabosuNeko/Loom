pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Bar levels (0-100) from cava, only while something is playing and a wave is on screen
Singleton {
  id: root

  property var levels: []

  Process {
    running: (Media.player?.isPlaying ?? false) && !Settings.s.reduceMotion
             && (Settings.shown("visualizer") || (Panels.ccOpen && Panels.ccPage === "media"))
    command: ["sh", "-c", 'f="${XDG_RUNTIME_DIR:-/tmp}/loom-cava.conf"; printf "%s\\n" "[general]" "bars = 12" "framerate = 15" "[output]" "method = raw" "raw_target = /dev/stdout" "data_format = ascii" "ascii_max_range = 100" > "$f"; exec cava -p "$f"']
    stdout: SplitParser { onRead: line => root.levels = line.split(";").filter(s => s !== "").map(Number) }
    onRunningChanged: if (!running) root.levels = []
  }
}
