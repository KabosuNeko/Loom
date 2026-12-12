pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// Volume and brightness popups. Volume follows PipeWire on its own;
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

  function showVolume() {
    if (!armed || !sink?.audio) return
    const a = sink.audio
    show(a.muted ? "󰝟" : a.volume < 0.34 ? "󰕿" : a.volume < 0.67 ? "󰖀" : "󰕾", a.muted ? 0 : a.volume)
  }

  function brightness() { bright.running = true }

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
    command: ["brightnessctl", "-m"]
    stdout: StdioCollector {
      onStreamFinished: {
        const f = text.trim().split(",")
        if (f.length >= 5) root.show("󰃠", Number(f[2]) / Math.max(1, Number(f[4])))
      }
    }
  }
}
