import QtQuick
import qs.services

// A square button showing one glyph; `active` fills it with the accent
Rectangle {
  id: root

  property string icon
  property bool active: false
  property int size: 28
  signal clicked()

  implicitWidth: size
  implicitHeight: size
  radius: Theme.radius
  color: active ? Theme.accent : hover.hovered ? Theme.surface2 : Theme.card
  Behavior on color { enabled: !Settings.s.reduceMotion; ColorAnimation { duration: 100 } }

  Text {
    anchors.centerIn: parent
    text: root.icon
    color: root.active ? Theme.bg : Theme.fg
    font.family: Theme.font
    font.pixelSize: Math.round(root.size * 0.5)
  }

  HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
  Press { onActivated: root.clicked() }
}
