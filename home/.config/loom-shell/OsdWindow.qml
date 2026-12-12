import QtQuick
import QtQuick.Layouts
import Quickshell

// A small bar near the bottom of the screen showing the level that just changed
PanelWindow {
  anchors.bottom: true
  margins.bottom: 60
  exclusionMode: ExclusionMode.Ignore
  implicitWidth: 280
  implicitHeight: 40
  color: "transparent"

  Rectangle {
    anchors.fill: parent
    radius: height / 2
    color: Theme.bg
    border.color: Theme.surface2

    RowLayout {
      anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
      spacing: 12
      T { text: Osd.icon; size: 4 }
      Rectangle {
        Layout.fillWidth: true
        implicitHeight: 6
        radius: 3
        color: Theme.surface2
        Rectangle {
          width: parent.width * Math.min(1, Osd.value)
          height: parent.height
          radius: 3
          color: Theme.accent
          Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
      }
      T { Layout.preferredWidth: 36; horizontalAlignment: Text.AlignRight; text: Math.round(Osd.value * 100) + "%" }
    }
  }
}
