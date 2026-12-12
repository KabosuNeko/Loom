import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services

// The level that just changed, as one more bar island: it drops from under the clock, the bar's centre
PanelWindow {
  anchors.top: true
  margins.top: Theme.barHeight
  exclusionMode: ExclusionMode.Ignore
  implicitWidth: 300
  implicitHeight: Theme.pillHeight + 8
  color: "transparent"

  Rectangle {
    id: island
    transform: Appear { target: island; shown: Osd.shown }
    anchors { left: parent.left; right: parent.right; top: parent.top }
    height: Theme.pillHeight + 4
    radius: Theme.radius
    color: Theme.panel
    border.width: 1
    border.color: Theme.edge

    RowLayout {
      anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
      spacing: 10
      T { text: Osd.icon; color: Theme.accent; size: 2 }
      T { text: Osd.label; Layout.preferredWidth: 72; color: Theme.dim; size: -1 }
      Rectangle {
        Layout.fillWidth: true
        implicitHeight: 4
        radius: 2
        color: Theme.surface2
        Rectangle {
          width: parent.width * Math.min(1, Osd.value)
          height: parent.height
          radius: 2
          color: Theme.accent
          Behavior on width { enabled: !Settings.s.reduceMotion; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
        }
      }
      T { Layout.preferredWidth: 34; horizontalAlignment: Text.AlignRight; text: Math.round(Osd.value * 100) + "%"; size: -1 }
    }
  }
}
