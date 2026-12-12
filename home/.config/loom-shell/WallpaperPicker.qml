import QtQuick
import QtQuick.Layouts
import Quickshell

// Super+Ctrl+W: the wallpaper grid on its own, arrows to move, Enter to set, typing filters, Esc to close
PanelWindow {
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: true

  MouseArea { anchors.fill: parent; onClicked: Panels.wallpaperOpen = false }

  Rectangle {
    // drops from the bar like the control center and the launcher
    x: Math.round((parent.width - width) / 2)
    y: Theme.barHeight + 6
    width: Math.min(parent.width - 80, 900)
    height: Math.min(parent.height - Theme.barHeight - 40, 600)
    color: Theme.bg
    radius: Theme.radius
    border.color: Theme.surface2
    Keys.onEscapePressed: Panels.wallpaperOpen = false

    MouseArea { anchors.fill: parent }

    ColumnLayout {
      anchors { fill: parent; margins: 12 }
      spacing: 8
      RowLayout {
        T { text: "Wallpaper"; size: 2; font.bold: true; Layout.fillWidth: true }
        IconButton { icon: "󰒝"; size: 24; onClicked: Wallpaper.random() }
        IconButton { icon: "󰒓"; size: 24; onClicked: { Panels.wallpaperOpen = false; Panels.openSettings("appearance") } }
        IconButton { icon: "󰅖"; size: 24; onClicked: Panels.wallpaperOpen = false }
      }
      CcWallpaper { Layout.fillWidth: true; Layout.fillHeight: true; columns: 4 }
    }
  }
}
