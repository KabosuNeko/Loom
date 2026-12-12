import QtQuick
import qs.services

// A text button; `accent` for the main action
Rectangle {
  id: root

  property string text
  property bool accent: false
  property bool enabled: true
  signal clicked()

  implicitWidth: label.implicitWidth + 24
  implicitHeight: 26
  radius: Theme.radius
  opacity: enabled ? 1 : 0.5
  color: accent ? Theme.accent : hover.hovered ? Theme.surface2 : Theme.surface

  T { id: label; anchors.centerIn: parent; text: root.text; color: root.accent ? Theme.bg : Theme.fg }
  HoverHandler { id: hover; cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor }
  Press { enabled: root.enabled; onActivated: root.clicked() }
}
