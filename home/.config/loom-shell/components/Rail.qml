import QtQuick
import QtQuick.Layouts
import qs.services

// A column of pages (control center, settings): icons, or icons and names with `labels`;
// the last `pinned` pages sit apart at the bottom.
// `hovered` is the id under the pointer, so the owner can name it in its header.
ColumnLayout {
  id: rail

  required property var pages
  required property string current
  property int pinned: 0
  property bool labels: false
  // the keyboard is on the pages (not inside one): the current page shows the focus outline
  property bool active: false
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
      implicitWidth: rail.labels ? 170 : 32
      implicitHeight: rail.labels ? 30 : 32
      radius: Theme.radius
      color: current ? Theme.accent : hover.hovered ? Theme.surface : "transparent"

      T {
        x: rail.labels ? 10 : (parent.width - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        text: rail.labels ? parent.modelData.icon + "   " + parent.modelData.name : parent.modelData.icon
        size: rail.labels ? 0 : 2
        color: parent.current ? Theme.bg : Theme.fg
      }
      HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
        onHoveredChanged: rail.hovered = hovered ? parent.modelData.id : rail.hovered === parent.modelData.id ? "" : rail.hovered
      }
      TapHandler { onTapped: rail.picked(parent.modelData.id) }
      FocusRing { shown: rail.active && parent.current }
    }
  }
}
