import QtQuick
import qs.services

// Text in the shell's font; `size` offsets the base size
Text {
  property int size: 0
  color: Theme.fg
  font.family: Theme.font
  font.pixelSize: Theme.fontSize + size
  elide: Text.ElideRight
}
