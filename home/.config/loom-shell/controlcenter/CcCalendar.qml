import QtQuick
import QtQuick.Layouts
import Quickshell
import "../lib/calendar.js" as Dates
import qs.components
import qs.services

// Today on the left, the month on the right: weeks start on Monday, the lunar date sits under each day
RowLayout {
  id: page
  readonly property date today: clock.date
  property date month: new Date()
  readonly property date first: new Date(month.getFullYear(), month.getMonth(), 1)
  readonly property var lunarToday: Dates.lunar(today)
  readonly property int daysLeft: Math.round((new Date(today.getFullYear() + 1, 0, 1) - new Date(today.getFullYear(), today.getMonth(), today.getDate())) / 86400000)
  spacing: 10

  function shift(n) { month = new Date(month.getFullYear(), month.getMonth() + n, 1) }

  SystemClock { id: clock; precision: SystemClock.Hours }

  Card {
    Layout.preferredWidth: 126
    Layout.fillHeight: true

    ColumnLayout {
      anchors { fill: parent; margins: 12 }
      spacing: 2
      T { text: Qt.formatDate(page.today, "dddd"); color: Theme.dim }
      T { text: page.today.getDate(); size: 44; font.bold: true; color: Theme.accent }
      T { text: Qt.formatDate(page.today, "MMMM yyyy"); font.bold: true }
      Item { Layout.fillHeight: true }
      T { text: "Lunar " + page.lunarToday.day + "/" + page.lunarToday.month + (page.lunarToday.leap ? " leap" : "") }
      T { text: "Week " + Dates.week(page.today); color: Theme.dim; size: -1 }
      T { text: page.daysLeft + (page.daysLeft === 1 ? " day" : " days") + " to " + (page.today.getFullYear() + 1); color: Theme.dim; size: -1 }
    }
    // back to this month
    Press { onActivated: page.month = page.today }
  }

  Card {
    Layout.fillWidth: true
    Layout.fillHeight: true
    implicitHeight: 306

    WheelHandler {
      // a touchpad sends many small turns: a month for each full notch
      property real turned: 0
      acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
      onWheel: e => {
        turned += e.angleDelta.y
        if (Math.abs(turned) < 120) return
        page.shift(turned > 0 ? -1 : 1)
        turned = 0
      }
    }

    ColumnLayout {
      anchors { fill: parent; margins: 10 }
      spacing: 6

      RowLayout {
        IconButton { size: 22; icon: "󰅁"; onClicked: page.shift(-1) }
        T { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: Qt.formatDate(page.first, "MMMM yyyy"); font.bold: true }
        IconButton { size: 22; icon: "󰅂"; onClicked: page.shift(1) }
      }

      GridLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        columns: 7
        rowSpacing: 2
        columnSpacing: 2
        uniformCellWidths: true

        Repeater {
          model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
          T { required property string modelData; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: modelData; color: Theme.dim; size: -2 }
        }

        Repeater {
          model: 42
          Rectangle {
            id: cell
            required property int index
            readonly property date day: new Date(page.first.getFullYear(), page.first.getMonth(), 1 - (page.first.getDay() + 6) % 7 + index)
            readonly property var lunar: Dates.lunar(day)
            readonly property bool current: day.toDateString() === page.today.toDateString()
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Theme.radius
            color: current ? Theme.accent : "transparent"
            opacity: day.getMonth() === page.first.getMonth() ? 1 : 0.35

            Column {
              anchors.centerIn: parent
              T {
                anchors.horizontalCenter: parent.horizontalCenter
                text: cell.day.getDate()
                font.bold: cell.current
                color: cell.current ? Theme.bg : cell.index % 7 > 4 ? Theme.dim : Theme.fg
              }
              // a lunar month's first day names the month
              T {
                anchors.horizontalCenter: parent.horizontalCenter
                text: cell.lunar.day === 1 ? "1/" + cell.lunar.month : cell.lunar.day
                size: -4
                color: cell.current ? Theme.bg : cell.lunar.day === 1 ? Theme.accent : Theme.dim
              }
            }
          }
        }
      }
    }
  }
}
