import QtQuick
import Quickshell

// Drops down under the bar's layout icon (Panels.layoutAt is the icon's x): dwm's layouts and master/gap values
PanelWindow {
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: true

  MouseArea { anchors.fill: parent; onClicked: Panels.layoutAt = -1 }

  Rectangle {
    id: panel
    transform: Appear { target: panel }
    x: Math.round(Math.max(8, Math.min(parent.width - width - 8, Panels.layoutAt - 20)))
    y: Theme.barHeight + 6
    width: 420
    height: column.implicitHeight + 24
    color: Theme.panel
    radius: Theme.radius
    border.color: Theme.edge
    focus: true
    Keys.onEscapePressed: Panels.layoutAt = -1

    MouseArea { anchors.fill: parent }

    Column {
      id: column
      anchors { fill: parent; margins: 12 }
      spacing: 8
      T { text: "Layout"; size: 2; font.bold: true }
      CcLayout { width: parent.width; focus: true }
    }
  }
}
