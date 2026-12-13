import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import qs.components
import qs.services

ColumnLayout {
  id: page
  // reboot, shutdown and logout ask for a second click
  property string armed: ""
  spacing: 12

  Timer { id: disarm; interval: 3000; onTriggered: page.armed = "" }

  function run(a) {
    if (a.confirm && armed !== a.id) { armed = a.id; disarm.restart(); return }
    Panels.ccOpen = false
    Quickshell.execDetached(a.cmd)
  }

  GridLayout {
    Layout.fillWidth: true
    columns: 3
    rowSpacing: 8
    columnSpacing: 8

    Repeater {
      model: [
        { id: "lock", icon: "󰌾", name: "Lock", cmd: ["loom-lock"] },
        { id: "suspend", icon: "󰤄", name: "Suspend", cmd: ["systemctl", "suspend"] },
        { id: "logout", icon: "󰍃", name: "Logout", cmd: ["pkill", "-x", "dwm"], confirm: true },
        { id: "reboot", icon: "󰜉", name: "Reboot", cmd: ["systemctl", "reboot"], confirm: true },
        { id: "poweroff", icon: "󰐥", name: "Shutdown", cmd: ["systemctl", "poweroff"], confirm: true }
      ]
      Rectangle {
        required property var modelData
        readonly property bool isArmed: page.armed === modelData.id
        Layout.fillWidth: true
        implicitHeight: 70
        radius: Theme.radius
        color: isArmed ? Theme.accent : hover.hovered ? Theme.surface2 : Theme.surface

        Column {
          anchors.centerIn: parent
          spacing: 4
          T { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.icon; size: 10; color: isArmed ? Theme.bg : Theme.fg }
          T { anchors.horizontalCenter: parent.horizontalCenter; text: isArmed ? "Click again" : modelData.name; size: -1; color: isArmed ? Theme.bg : Theme.fg }
        }
        HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
        Press { onActivated: page.run(modelData) }
      }
    }
  }

  T { text: "Power profile"; font.bold: true; Layout.topMargin: 6 }
  Row {
    spacing: 8
    Repeater {
      model: [
        { p: PowerProfile.PowerSaver, name: "󰌪 Saver" },
        { p: PowerProfile.Balanced, name: "󰗑 Balanced" },
        { p: PowerProfile.Performance, name: "󰓅 Performance" }
      ]
      Rectangle {
        required property var modelData
        readonly property bool current: PowerProfiles.profile === modelData.p
        visible: modelData.p !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
        implicitWidth: label.implicitWidth + 20
        implicitHeight: 28
        radius: Theme.radius
        color: current ? Theme.accent : Theme.surface
        T { id: label; anchors.centerIn: parent; text: modelData.name; color: parent.current ? Theme.bg : Theme.fg }
        Press { onActivated: PowerProfiles.profile = modelData.p }
      }
    }
  }

  Item { Layout.fillHeight: true }
}
