pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// The volume or brightness level that just changed, shown in the bar's centre. Volume follows PipeWire on its own;
// brightness has no change signal, so the brightness keys call `osd brightness`.
Singleton {
  id: root

  property bool shown: false
  property string icon: ""
  property real value: 0
  readonly property var sink: Pipewire.defaultAudioSink
  // binding a sink reports its volume once: that is not a change the user made
  property bool armed: false

  function show(glyph, v) {
    icon = glyph
    value = v
    shown = true
    hide.restart()
  }

  function volumeGlyph(audio) {
    return audio?.muted ? "󰝟" : audio?.volume < 0.34 ? "󰕿" : audio?.volume < 0.67 ? "󰖀" : "󰕾"
  }

  // up to the loudest Settings > Audio allows
  function stepVolume(d) {
    const a = sink?.audio
    if (a) a.volume = Math.max(0, Math.min(Settings.s.volumeMax / 100, a.volume + d))
  }

  function showVolume() {
    if (!armed || !sink?.audio) return
    const a = sink.audio
    show(volumeGlyph(a), a.muted ? 0 : a.volume)
  }

  // -1 until brightnessctl has answered (or with no backlight); the bar shows it
  property real brightnessLevel: -1
  function brightness() { bright.exec(["brightnessctl", "-m"]) }
  // its answer after a set is the new level
  function stepBrightness(d) { bright.exec(["brightnessctl", "-m", "set", Math.abs(d) + "%" + (d > 0 ? "+" : "-")]) }
  Component.onCompleted: brightness()

  onSinkChanged: { armed = false; arm.restart() }

  PwObjectTracker { objects: [root.sink] }
  Timer { id: arm; interval: 1500; running: true; onTriggered: root.armed = true }
  Timer { id: hide; interval: 1500; onTriggered: root.shown = false }

  Connections {
    target: root.sink?.audio ?? null
    function onVolumeChanged() { root.showVolume() }
    function onMutedChanged() { root.showVolume() }
  }

  // brightnessctl -m: name,class,current,percent,max
  Process {
    id: bright
    stdout: StdioCollector {
      onStreamFinished: {
        const f = text.trim().split(",")
        if (f.length < 5) return
        const first = root.brightnessLevel < 0
        root.brightnessLevel = Number(f[2]) / Math.max(1, Number(f[4]))
        if (!first) root.show("󰃠", root.brightnessLevel)
      }
    }
  }
}
