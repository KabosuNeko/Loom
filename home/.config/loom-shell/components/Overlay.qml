import QtQuick
import Quickshell
import qs.services

// A panel's window: the whole screen, see-through, with the keyboard; a click beside the panel is `dismissed`.
// Not the keyboard while an admin password is asked for: dwm gives it to the last window that wants it
PanelWindow {
  id: overlay
  signal dismissed()
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: Polkit.flow === null

  MouseArea { anchors.fill: parent; onClicked: overlay.dismissed() }
}
