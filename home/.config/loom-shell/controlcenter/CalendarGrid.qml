import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services

// Month grid starting on Sunday, with today marked and month navigation
ColumnLayout {
  id: root
  property date month: new Date()
  readonly property date first: new Date(month.getFullYear(), month.getMonth(), 1)
  spacing: 6

  SystemClock { id: clock; precision: SystemClock.Hours }

  function shift(n) { month = new Date(month.getFullYear(), month.getMonth() + n, 1) }

  RowLayout {
    Layout.fillWidth: true
    IconButton { size: 22; icon: "󰅁"; onClicked: root.shift(-1) }
    T { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: Qt.formatDate(root.first, "MMMM yyyy"); font.bold: true }
    IconButton { size: 22; icon: "󰅂"; onClicked: root.shift(1) }
  }

  GridLayout {
    Layout.fillWidth: true
    columns: 7
    rowSpacing: 2
    columnSpacing: 2

    Repeater {
      model: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
      T { required property string modelData; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: modelData; color: Theme.dim; size: -2 }
    }

    Repeater {
      model: 42
      Rectangle {
        required property int index
        readonly property date day: new Date(root.first.getFullYear(), root.first.getMonth(), 1 - root.first.getDay() + index)
        readonly property bool today: day.toDateString() === clock.date.toDateString()
        Layout.fillWidth: true
        implicitHeight: 24
        radius: Theme.radius
        color: today ? Theme.accent : "transparent"
        T {
          anchors.centerIn: parent
          text: parent.day.getDate()
          size: -1
          color: parent.today ? Theme.bg : parent.day.getMonth() === root.first.getMonth() ? Theme.fg : Theme.dim
        }
      }
    }
  }
}
