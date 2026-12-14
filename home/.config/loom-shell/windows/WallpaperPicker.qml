import QtQuick
import QtQuick.Layouts
import Quickshell
import Qt.labs.folderlistmodel
import qs.components
import qs.services

// Super+Ctrl+W: a strip of wallpapers along the bottom, the chosen one large in the middle.
// Left/Right browse and preview it on the desktop, Enter sets it, typing filters, Esc puts the old one back.
PanelWindow {
  id: win

  property string filter: ""
  // the path painted as a preview, "" while the saved wallpaper shows
  property string previewing: ""

  function close() { Panels.wallpaperOpen = false }
  // every way out (Esc, a click outside, Super+Ctrl+W again) puts a picture that was only previewed back
  Connections {
    target: Panels
    function onWallpaperOpenChanged() {
      if (Panels.wallpaperOpen) return
      if (win.previewing !== "") Wallpaper.repaint()
      win.previewing = ""
      Scheme.preview = ""
    }
  }
  function choose() {
    if (strip.currentIndex < 0) return
    const p = folder.get(strip.currentIndex, "filePath")
    // the scan already holds this picture's colours, so nothing would re-run: write them out now
    const shown = Scheme.preview === p
    Wallpaper.apply(p)
    previewing = ""
    close()
    if (shown) Scheme.update()
  }

  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: true

  Component.onCompleted: Wallpaper.makeThumbs()

  MouseArea { anchors.fill: parent; onClicked: win.close() }

  FolderListModel {
    id: folder
    folder: "file://" + Wallpaper.dir
    nameFilters: ["jpg", "jpeg", "png", "webp"].map(e => "*" + win.filter + "*." + e)
    caseSensitive: false
    showDirs: false
    // start on the wallpaper in use
    onStatusChanged: if (status === FolderListModel.Ready) strip.currentIndex = Math.max(0, indexOf("file://" + Wallpaper.current.split("/").map(encodeURIComponent).join("/")))
  }

  // a preview once browsing pauses: feh on a 4K picture is not instant
  Timer {
    id: preview
    interval: 250
    onTriggered: {
      const p = strip.currentIndex >= 0 ? folder.get(strip.currentIndex, "filePath") : ""
      if (p === "" || p === (win.previewing || Wallpaper.current)) return
      win.previewing = p === Wallpaper.current ? "" : p
      Wallpaper.repaint(p)
      Scheme.preview = win.previewing
    }
  }

  Rectangle {
    id: panel
    transform: Appear { target: panel; from: 8; shown: Panels.wallpaperOpen }
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 24 }
    height: 300
    radius: Theme.radius
    color: Theme.panel
    border.color: Theme.edge

    MouseArea { anchors.fill: parent }

    ColumnLayout {
      anchors { fill: parent; margins: 14 }
      spacing: 10

      ListView {
        id: strip
        Layout.fillWidth: true
        Layout.fillHeight: true
        orientation: ListView.Horizontal
        spacing: 12
        clip: true
        focus: true
        model: folder
        // the current picture stays in the middle
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: width / 2 - 170
        preferredHighlightEnd: width / 2 + 170
        highlightMoveDuration: Settings.s.reduceMotion ? 0 : 180
        onCurrentIndexChanged: preview.restart()

        Keys.onEscapePressed: win.close()
        Keys.onReturnPressed: win.choose()
        Keys.onEnterPressed: win.choose()
        Keys.onPressed: event => {
          if (event.key === Qt.Key_Backspace && win.filter !== "") { win.filter = win.filter.slice(0, -1); event.accepted = true }
          else if (/^[\w .-]$/.test(event.text)) { win.filter += event.text; event.accepted = true }
        }

        delegate: Item {
          id: card
          required property string filePath
          required property url fileUrl
          required property int index
          readonly property bool selected: ListView.isCurrentItem
          width: selected ? 340 : 220
          height: strip.height
          Behavior on width { enabled: !Settings.s.reduceMotion; NumberAnimation { duration: 180 } }

          Rectangle {
            anchors.centerIn: parent
            width: parent.width
            height: Math.round(width * 0.62)
            radius: Theme.radius
            color: Theme.surface
            border.width: card.selected ? 2 : 0
            border.color: Theme.accent
            clip: true

            Image {
              // the full picture only until the next thumbnail pass made this one's thumbnail
              property int failedAt: -1
              anchors { fill: parent; margins: parent.border.width }
              source: failedAt === Wallpaper.thumbsMade ? card.fileUrl : Wallpaper.thumb(card.filePath)
              onStatusChanged: if (status === Image.Error) failedAt = Wallpaper.thumbsMade
              sourceSize: Qt.size(480, 300)
              fillMode: Image.PreserveAspectCrop
              asynchronous: true
              opacity: card.selected || hover.hovered ? 1 : 0.6
            }
            T {
              visible: card.filePath === Wallpaper.current
              anchors { right: parent.right; top: parent.top; margins: 6 }
              text: "󰄬"
              color: Theme.accent
            }
          }

          HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
          TapHandler { onTapped: card.selected ? win.choose() : strip.currentIndex = card.index }
        }
      }

      RowLayout {
        Layout.fillWidth: true
        T {
          Layout.fillWidth: true
          text: strip.currentIndex >= 0 && folder.count > 0
            ? folder.get(strip.currentIndex, "fileName") + "  ·  " + (strip.currentIndex + 1) + " / " + folder.count
            : win.filter !== "" ? "Nothing matches" : "No pictures in " + Wallpaper.dir
          font.bold: true
        }
        T {
          text: (win.filter !== "" ? "filter: " + win.filter + "   " : "") + (Wallpaper.thumbsBusy ? "making thumbnails…   " : "")
                + "←→ browse   Enter set   type to filter   Esc cancel"
          color: Theme.dim
          size: -1
        }
      }
    }
  }
}
