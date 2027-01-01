import QtQuick
import Quickshell

// A panel's window: the whole screen, see-through, with the keyboard; a click beside the panel is `dismissed`
PanelWindow {
  id: overlay
  signal dismissed()
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: true

  MouseArea { anchors.fill: parent; onClicked: overlay.dismissed() }
}
