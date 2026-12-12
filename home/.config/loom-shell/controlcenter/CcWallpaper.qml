import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import qs.components
import qs.services

ColumnLayout {
  id: page
  property int columns: 3
  // typed letters filter by file name; arrows stay with the grid
  property string filter: ""
  Component.onCompleted: Wallpaper.makeThumbs()
  spacing: 8

  T {
    Layout.fillWidth: true
    text: Wallpaper.error || (Wallpaper.busy ? "Applying…" : page.filter !== "" ? "Search: " + page.filter + " (" + folder.count + ")"
          : folder.count + " wallpapers in " + Wallpaper.dir.replace(/^.*\/(?=Pictures)/, "~/") + (Wallpaper.thumbsBusy ? " · making thumbnails…" : ""))
    color: Wallpaper.error ? Theme.accent : Theme.dim
    size: -1
  }

  GridView {
    id: grid
    Layout.fillWidth: true
    Layout.fillHeight: true
    clip: true
    focus: true
    // reached by the keyboard (nav.js): the arrows then move through the pictures, Left at the edge goes back
    activeFocusOnTab: true
    onActiveFocusChanged: if (activeFocus && currentIndex < 0 && count > 0) currentIndex = 0
    currentIndex: -1
    cellWidth: Math.floor(width / page.columns)
    Keys.onReturnPressed: if (currentIndex >= 0) Wallpaper.apply(folder.get(currentIndex, "filePath"))
    Keys.onEnterPressed: if (currentIndex >= 0) Wallpaper.apply(folder.get(currentIndex, "filePath"))
    Keys.onPressed: event => {
      if (event.key === Qt.Key_Backspace && page.filter !== "") { page.filter = page.filter.slice(0, -1); event.accepted = true }
      else if (/^[\w .-]$/.test(event.text)) { page.filter += event.text; currentIndex = 0; event.accepted = true }
    }
    cellHeight: Math.round(cellWidth * 0.62)

    model: FolderListModel {
      id: folder
      folder: "file://" + Wallpaper.dir
      nameFilters: ["jpg", "jpeg", "png", "webp"].map(e => "*" + page.filter + "*." + e)
      caseSensitive: false
      showDirs: false
    }

    delegate: Item {
      required property string filePath
      required property url fileUrl
      required property int index
      readonly property bool current: filePath === Wallpaper.current
      readonly property bool selected: GridView.isCurrentItem
      width: grid.cellWidth
      height: grid.cellHeight

      Rectangle {
        anchors { fill: parent; margins: 3 }
        radius: Theme.radius
        color: Theme.surface
        border.width: parent.current || parent.selected ? 2 : 0
        border.color: parent.current ? Theme.accent : Theme.fg
        clip: true

        Image {
          // the full picture only until the next thumbnail pass made this one's thumbnail
          property int failedAt: -1
          anchors { fill: parent; margins: parent.border.width }
          source: failedAt === Wallpaper.thumbsMade ? parent.parent.fileUrl : Wallpaper.thumb(parent.parent.filePath)
          onStatusChanged: if (status === Image.Error) failedAt = Wallpaper.thumbsMade
          sourceSize: Qt.size(grid.cellWidth, grid.cellHeight)
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
          opacity: hover.hovered || parent.parent.current || parent.parent.selected ? 1 : 0.8
        }
      }

      HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
      TapHandler { onTapped: Wallpaper.apply(filePath) }
    }
  }
}
