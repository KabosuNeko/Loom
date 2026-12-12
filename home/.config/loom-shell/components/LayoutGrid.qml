import QtQuick
import QtQuick.Layouts
import qs.services

// dwm's layouts, each drawn as its windows; a click (or Enter on a focused tile) sets it on the focused monitor
GridLayout {
  id: grid
  // the keyboard choice in the layout popup, -1 when it has none
  property int selected: -1
  columns: 4
  rowSpacing: 6
  columnSpacing: 6

  Repeater {
    model: Dwm.layouts
    Rectangle {
      id: tile
      required property var modelData
      required property int index
      readonly property bool current: Dwm.layout === index
      readonly property color ink: current ? Theme.bg : Theme.accent
      Layout.fillWidth: true
      implicitHeight: 58
      radius: Theme.radius
      color: current ? Theme.accent : hover.hovered ? Theme.surface2 : Theme.surface
      border.width: grid.selected === index ? 1 : 0
      border.color: Theme.fg
      Behavior on color { enabled: !Settings.s.reduceMotion; ColorAnimation { duration: 120 } }

      Column {
        anchors.centerIn: parent
        spacing: 4
        // the layout drawn as its windows
        Item {
          anchors.horizontalCenter: parent.horizontalCenter
          width: 36
          height: 22
          Repeater {
            model: tile.modelData.boxes
            Rectangle {
              required property var modelData
              x: Math.round(modelData[0] * 36) + 1
              y: Math.round(modelData[1] * 22) + 1
              width: Math.round(modelData[2] * 36) - 2
              height: Math.round(modelData[3] * 22) - 2
              radius: 1
              color: tile.current ? Theme.accent : Theme.surface
              border.width: 1
              border.color: tile.ink
            }
          }
        }
        T { anchors.horizontalCenter: parent.horizontalCenter; text: tile.modelData.name; size: -2; color: tile.current ? Theme.bg : Theme.fg }
      }
      HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
      Press { onActivated: Dwm.setLayout(tile.index) }
    }
  }
}
