import QtQuick
import qs.services

// One bar island: dark, a thin accent outline, its items in a row; Settings > Bar > Style shapes it
Rectangle {
  default property alias content: row.data
  property alias spacing: row.spacing

  // a pill whose items are all hidden in Settings goes too
  visible: row.visibleChildren.length > 0
  implicitWidth: row.implicitWidth + 18
  implicitHeight: Theme.pillHeight
  readonly property string style: Settings.s.barStyle
  radius: Theme.radius
  // flush: the bar draws one strip behind every island
  color: style === "flush" ? "transparent" : Theme.panel
  border.width: style !== "flush" && Settings.s.barOutline ? 1 : 0
  border.color: Theme.edge

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 12
  }
}
