import QtQuick
import QtQuick.Layouts
import qs.services

// One audio device in a list to choose from, the one in use ticked
Rectangle {
  id: root
  required property var node
  required property bool current
  signal picked()
  Layout.fillWidth: true
  implicitHeight: 28
  radius: Theme.radius
  color: current ? Theme.surface2 : Theme.surface
  T {
    anchors { left: parent.left; right: parent.right; leftMargin: 10; rightMargin: 10; verticalCenter: parent.verticalCenter }
    text: (root.current ? "󰄬  " : "    ") + (root.node.description || root.node.name)
  }
  Press { onActivated: root.picked() }
}
