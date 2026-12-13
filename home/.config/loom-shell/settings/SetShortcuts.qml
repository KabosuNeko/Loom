import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../lib/dwm.js" as Parse
import qs.components
import qs.services

// Every dwm key binding, read from the config.h dwm was built from (as the launcher's Keys list), with a filter
ColumnLayout {
  id: page
  property var keys: []
  readonly property var shown: keys.filter(k => (k.keys + " " + k.action).toLowerCase().includes(filter.value.trim().toLowerCase()))
  spacing: 10

  Process {
    running: true
    command: ["sh", "-c", 'cat "$(readlink -f "$HOME/.config/loom-shell")/../../../Suckless/dwm/config.h"']
    stdout: StdioCollector { onStreamFinished: page.keys = Parse.parseKeys(text) }
  }

  Field { id: filter; Layout.fillWidth: true; placeholder: "Filter by key or action" }
  T {
    Layout.fillWidth: true
    text: page.shown.length + " of " + page.keys.length + ". Changed in Suckless/dwm/config.def.h, applied with Super+Escape."
    color: Theme.dim
    size: -2
  }
  Repeater {
    model: page.shown
    Setting {
      required property var modelData
      label: modelData.action
      Rectangle {
        implicitWidth: cap.implicitWidth + 16
        implicitHeight: 22
        radius: Theme.radius
        color: Theme.surface
        T { id: cap; anchors.centerIn: parent; text: modelData.keys; font.bold: true; size: -1 }
      }
    }
  }
  Item { Layout.fillHeight: true }
}
