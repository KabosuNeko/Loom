import QtQuick
import qs.services

// What an Overlay shows: it keeps the clicks on it from dismissing the panel
Rectangle {
  color: Theme.panel
  radius: Theme.radius
  border.color: Theme.edge

  MouseArea { anchors.fill: parent }
}
