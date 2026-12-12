import QtQuick
import qs.services

// One floating bar island: dark, a thin accent outline, its items in a row
Rectangle {
  default property alias content: row.data
  property alias spacing: row.spacing

  implicitWidth: row.implicitWidth + 18
  implicitHeight: Theme.pillHeight
  radius: Theme.radius
  color: Theme.panel
  border.width: 1
  border.color: Theme.edge

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 12
  }
}
