import QtQuick
import qs.components
import qs.controlcenter
import qs.services

// Drops down under the bar's layout icon (Panels.layoutAt is the icon's x): dwm's layouts and master/gap values
Overlay {
  id: win
  // the icon's x, kept while the popup plays its exit after layoutAt went back to -1
  property real at: -1
  readonly property real want: Panels.layoutAt
  onWantChanged: if (want >= 0) at = want
  Component.onCompleted: at = want
  onDismissed: Panels.layoutAt = -1

  PanelBox {
    id: panel
    transform: Appear { target: panel; shown: Panels.layoutAt >= 0 }
    x: Math.round(Math.max(8, Math.min(parent.width - width - 8, win.at - 20)))
    y: Theme.barHeight + 6
    width: 420
    height: column.implicitHeight + 24
    focus: true
    Keys.onEscapePressed: Panels.layoutAt = -1

    Column {
      id: column
      anchors { fill: parent; margins: 12 }
      spacing: 8
      T { text: "Layout"; size: 2; font.bold: true }
      CcLayout { width: parent.width; focus: true }
    }
  }
}
