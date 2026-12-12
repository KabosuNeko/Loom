import QtQuick

// One floating bar island: dark, a thin accent outline, its items in a row
Rectangle {
  default property alias content: row.data
  property alias spacing: row.spacing

  implicitWidth: row.implicitWidth + 18
  implicitHeight: Theme.pillHeight
  radius: Theme.radius
  color: Qt.rgba(Theme.bg.r, Theme.bg.g, Theme.bg.b, 0.92)
  border.width: 1
  border.color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.6)

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 12
  }
}
