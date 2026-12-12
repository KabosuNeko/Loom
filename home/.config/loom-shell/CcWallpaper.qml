import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel

ColumnLayout {
  spacing: 8

  T {
    Layout.fillWidth: true
    text: Wallpaper.error || (Wallpaper.busy ? "Applying…" : folder.count + " wallpapers in " + Wallpaper.dir.replace(/^.*\/(?=Pictures)/, "~/"))
    color: Wallpaper.error ? Theme.accent : Theme.dim
    size: -1
  }

  GridView {
    id: grid
    Layout.fillWidth: true
    Layout.fillHeight: true
    clip: true
    cellWidth: Math.floor(width / 3)
    cellHeight: Math.round(cellWidth * 0.62)

    model: FolderListModel {
      id: folder
      folder: "file://" + Wallpaper.dir
      nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
      caseSensitive: false
      showDirs: false
    }

    delegate: Item {
      required property string filePath
      required property url fileUrl
      readonly property bool current: filePath === Wallpaper.current
      width: grid.cellWidth
      height: grid.cellHeight

      Rectangle {
        anchors { fill: parent; margins: 3 }
        radius: Theme.radius
        color: Theme.surface
        border.width: parent.current ? 2 : 0
        border.color: Theme.accent
        clip: true

        Image {
          anchors { fill: parent; margins: parent.border.width }
          source: parent.parent.fileUrl
          sourceSize: Qt.size(grid.cellWidth, grid.cellHeight)
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
          opacity: hover.hovered || parent.parent.current ? 1 : 0.8
        }
      }

      HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
      TapHandler { onTapped: Wallpaper.apply(filePath) }
    }
  }
}
