pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// The player the shell shows: the one picked in the media page, else whichever is playing
Singleton {
  id: root

  property var chosen: null
  readonly property var players: Mpris.players.values
  readonly property var player: chosen && players.includes(chosen) ? chosen
                               : players.find(p => p.isPlaying) ?? players[0] ?? null

  function fmt(s) {
    s = Math.max(0, Math.floor(s))
    return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0")
  }

  // MPRIS does not push position: poll it only while something plays and the control center, which shows it, is open
  Timer {
    running: Panels.ccOpen && (root.player?.isPlaying ?? false)
    triggeredOnStart: true
    interval: 1000
    repeat: true
    onTriggered: root.player.positionChanged()
  }
}
