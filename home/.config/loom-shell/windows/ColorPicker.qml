import QtQuick
import Quickshell
import qs.components
import qs.services

// Click a pixel: its hex goes to the clipboard and a notification
Overlay {
  id: win

  Item {
    anchors.fill: parent
    focus: true
    Keys.onEscapePressed: Panels.colorPicker = false
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.CrossCursor
    onClicked: mouse => {
      Panels.colorPicker = false
      // read the root once this window is gone
      Quickshell.execDetached(["sh", "-c",
        'sleep 0.2; c=$(import -window root -crop "1x1+$1+$2" -depth 8 txt:- | grep -oE "#[0-9A-Fa-f]{6}" | head -n1) && [ -n "$c" ] && printf %s "$c" | xclip -selection clipboard && notify-send -i color-management "Color Picked" "$c copied to clipboard"',
        "sh", String(win.screen.x + Math.round(mouse.x)), String(win.screen.y + Math.round(mouse.y))])
    }
  }
}
