import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs.components
import qs.services

// Output and input devices, and each playing app's volume
ColumnLayout {
  readonly property var sources: Pipewire.nodes.values.filter(n => !n.isSink && !n.isStream && n.audio)
  readonly property var streams: Pipewire.nodes.values.filter(n => n.isStream && n.isSink && n.audio)
  spacing: 10

  PwObjectTracker { objects: sources.concat(streams) }

  Loader {
    Layout.fillWidth: true
    Layout.preferredHeight: item ? item.implicitHeight : 0
    source: "../controlcenter/CcAudio.qml"
  }

  T { text: "Input device"; font.bold: true; Layout.topMargin: 6; visible: sources.length > 0 }
  Repeater {
    model: sources
    Rectangle {
      required property var modelData
      readonly property bool current: modelData === Pipewire.defaultAudioSource
      Layout.fillWidth: true
      implicitHeight: 28
      radius: Theme.radius
      color: current ? Theme.surface2 : Theme.surface
      T {
        anchors { left: parent.left; right: parent.right; leftMargin: 10; rightMargin: 10; verticalCenter: parent.verticalCenter }
        text: (parent.current ? "󰄬  " : "    ") + (parent.modelData.description || parent.modelData.name)
      }
      Press { onActivated: Pipewire.preferredDefaultAudioSource = parent.modelData }
    }
  }

  T { text: "Applications"; font.bold: true; Layout.topMargin: 6 }
  T { visible: streams.length === 0; text: "Nothing is playing"; color: Theme.dim }
  Repeater {
    model: streams
    Setting {
      id: row
      required property var modelData
      label: modelData.properties["application.name"] ?? modelData.name
      hint: modelData.properties["media.name"] ?? ""
      Range {
        value: Math.round((row.modelData.audio?.volume ?? 0) * 100)
        from: 0
        to: 150
        suffix: "%"
        onMoved: v => row.modelData.audio.volume = v / 100
      }
    }
  }
  Item { Layout.fillHeight: true }
}
