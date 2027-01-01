import QtQuick
import Quickshell
import qs.services

// A panel's window: the whole screen, see-through, with the keyboard; a click beside the panel is `dismissed`.
// Hidden while an admin password is asked for: it would cover that popup and take its keyboard
PanelWindow {
  id: overlay
  signal dismissed()
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: true
  visible: Polkit.flow === null

  MouseArea { anchors.fill: parent; onClicked: overlay.dismissed() }
}
