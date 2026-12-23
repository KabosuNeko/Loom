import QtQuick
import qs.services

// One bar status item: a glyph and an optional value, clickable
Text {
  id: root

  property string icon
  property string value
  signal clicked(var mouse)
  signal wheel(int delta)

  textFormat: Text.PlainText
  text: [icon, value].filter(s => s !== "").join(" ")
  color: Theme.fg
  font.family: Theme.font
  font.pixelSize: Theme.barFontSize
  font.bold: true
  verticalAlignment: Text.AlignVCenter

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    cursorShape: Qt.PointingHandCursor
    onClicked: mouse => root.clicked(mouse)
    onWheel: ev => root.wheel(ev.angleDelta.y)
  }
}
