pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Bar levels (0-100) from cava, only while something is playing and a wave is on screen
Singleton {
  id: root

  property var levels: []
  // 0 to 1 for one of the wave's 24 bars: the 12 bands from the middle outwards, low notes in the middle; flat while nothing plays
  function level(bar) { return levels.length === 12 ? levels[bar < 12 ? 11 - bar : bar - 12] / 100 : 0 }

  Process {
    running: (Media.player?.isPlaying ?? false) && !Settings.s.reduceMotion
             && (Settings.shown("visualizer") || (Panels.ccOpen && Panels.ccPage === "media"))
    command: ["sh", "-c", 'f="${XDG_RUNTIME_DIR:-/tmp}/loom-cava.conf"; printf "%s\\n" "[general]" "bars = 12" "framerate = 15" "[output]" "method = raw" "raw_target = /dev/stdout" "data_format = ascii" "ascii_max_range = 100" > "$f"; exec cava -p "$f"']
    stdout: SplitParser { onRead: line => root.levels = line.split(";").filter(s => s !== "").map(Number) }
    onRunningChanged: if (!running) root.levels = []
  }
}
