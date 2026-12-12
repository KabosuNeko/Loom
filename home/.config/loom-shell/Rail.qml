import QtQuick
import QtQuick.Layouts

// A column of page icons (control center, settings); the last `pinned` pages sit apart at the bottom.
// `hovered` is the id under the pointer, so the owner can name it in its header.
ColumnLayout {
  id: rail

  required property var pages
  required property string current
  property int pinned: 0
  property string hovered: ""
  signal picked(string id)

  spacing: 2

  Repeater { model: rail.pages.slice(0, rail.pages.length - rail.pinned); delegate: button }
  Item { Layout.fillHeight: true }
  Repeater { model: rail.pinned > 0 ? rail.pages.slice(-rail.pinned) : []; delegate: button }

  Component {
    id: button
    Rectangle {
      required property var modelData
      readonly property bool current: modelData.id === rail.current
      implicitWidth: 32
      implicitHeight: 32
      radius: Theme.radius
      color: current ? Theme.accent : hover.hovered ? Theme.surface : "transparent"

      T { anchors.centerIn: parent; text: parent.modelData.icon; size: 2; color: parent.current ? Theme.bg : Theme.fg }
      HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
        onHoveredChanged: rail.hovered = hovered ? parent.modelData.id : rail.hovered === parent.modelData.id ? "" : rail.hovered
      }
      TapHandler { onTapped: rail.picked(parent.modelData.id) }
    }
  }
}
