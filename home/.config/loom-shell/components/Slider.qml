import QtQuick
import qs.services

// Horizontal 0..max slider; emits moved() while dragged or clicked
Item {
  id: root

  property real value: 0
  property real max: 1
  // one press of Left/Right
  property real keyStep: max / 20
  signal moved(real value)

  implicitHeight: 14
  activeFocusOnTab: true
  Keys.onLeftPressed: moved(Math.max(0, value - keyStep))
  Keys.onRightPressed: moved(Math.min(max, value + keyStep))
  FocusRing {}

  Rectangle {
    id: track
    anchors.verticalCenter: parent.verticalCenter
    width: parent.width
    height: 6
    radius: 3
    color: Theme.surface2

    Rectangle {
      width: Math.max(0, Math.min(1, root.value / root.max)) * parent.width
      height: parent.height
      radius: 3
      color: Theme.accent
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    function emitAt(x) { root.moved(Math.max(0, Math.min(1, x / width)) * root.max) }
    onPressed: mouse => emitAt(mouse.x)
    onPositionChanged: mouse => { if (pressed) emitAt(mouse.x) }
  }
}
