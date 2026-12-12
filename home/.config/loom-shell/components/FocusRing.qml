import QtQuick
import qs.services

// The keyboard's place: an accent outline round the parent while `shown`
Rectangle {
  property bool shown: parent.activeFocus
  anchors { fill: parent; margins: -3 }
  radius: (parent.radius ?? Theme.radius) + 3
  color: "transparent"
  border.width: 2
  border.color: Theme.accent
  visible: shown
}
