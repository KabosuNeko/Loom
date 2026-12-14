import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs.components
import qs.services

ColumnLayout {
  readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var source: Pipewire.defaultAudioSource
  spacing: 8

  PwObjectTracker { objects: sinks.concat(source ? [source] : []) }

  component VolumeRow: RowLayout {
    required property string label
    required property var node
    Layout.fillWidth: true
    spacing: 8
    IconButton {
      size: 26
      icon: node?.audio.muted ? "󰝟" : label === "Output" ? "󰕾" : "󰍬"
      active: node?.audio.muted ?? false
      onClicked: node.audio.muted = !node.audio.muted
    }
    Slider {
      Layout.fillWidth: true
      value: node?.audio.volume ?? 0
      max: Settings.s.volumeMax / 100
      onMoved: v => node.audio.volume = v
    }
    T { Layout.preferredWidth: 40; text: Math.round((node?.audio.volume ?? 0) * 100) + "%"; horizontalAlignment: Text.AlignRight }
  }

  T { text: "Output"; font.bold: true }
  VolumeRow { label: "Output"; node: sink; visible: sink !== null }
  T { text: "Input"; font.bold: true; visible: source !== null }
  VolumeRow { label: "Input"; node: source; visible: source !== null }

  T { text: "Output device"; font.bold: true; Layout.topMargin: 6 }
  Repeater {
    model: sinks
    Rectangle {
      required property var modelData
      readonly property bool current: modelData === sink
      Layout.fillWidth: true
      implicitHeight: 28
      radius: Theme.radius
      color: current ? Theme.surface2 : Theme.surface
      T {
        anchors { left: parent.left; right: parent.right; leftMargin: 10; rightMargin: 10; verticalCenter: parent.verticalCenter }
        text: (parent.current ? "󰄬  " : "    ") + (parent.modelData.description || parent.modelData.name)
      }
      Press { onActivated: Pipewire.preferredDefaultAudioSink = parent.modelData }
    }
  }

  Item { Layout.fillHeight: true }
}
