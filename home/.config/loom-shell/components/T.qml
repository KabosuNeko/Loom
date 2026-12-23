import QtQuick
import qs.services

// Text in the shell's font; `size` offsets the base size
Text {
  // much of it comes from outside (titles, notifications, network names)
  textFormat: Text.PlainText
  property int size: 0
  color: Theme.fg
  font.family: Theme.font
  font.pixelSize: Theme.fontSize + size
  elide: Text.ElideRight
}
