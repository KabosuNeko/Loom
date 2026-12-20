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
  spacing: 10

  Timer { id: disarm; interval: 3000; onTriggered: page.armed = "" }

  function run(a) {
    if (a.confirm && armed !== a.id) { armed = a.id; disarm.restart(); return }
    Panels.ccOpen = false
    Quickshell.execDetached(a.cmd)
  }

  // two that come back on their own, above three that end the session
  Repeater {
    model: [
      [
        // through xss-lock, the only one to start loom-lock: a second would wait and lock again after the unlock
        { id: "lock", icon: "󰌾", name: "Lock", cmd: ["loginctl", "lock-session"] },
        { id: "suspend", icon: "󰤄", name: "Suspend", cmd: ["systemctl", "suspend"] }
      ],
      [
        { id: "logout", icon: "󰍃", name: "Logout", cmd: ["pkill", "-x", "dwm"], confirm: true },
        { id: "reboot", icon: "󰜉", name: "Reboot", cmd: ["systemctl", "reboot"], confirm: true },
        { id: "poweroff", icon: "󰐥", name: "Shutdown", cmd: ["systemctl", "poweroff"], confirm: true }
      ]
    ]
    RowLayout {
      id: line
      required property var modelData
      spacing: 10
      uniformCellSizes: true
      Repeater {
        model: line.modelData
        Card {
          id: tile
          required property var modelData
          readonly property bool isArmed: page.armed === modelData.id
          Layout.fillWidth: true
          Layout.fillHeight: true
          implicitHeight: 100
          color: isArmed ? Theme.accent : hover.hovered ? Theme.surface2 : Theme.card

          Column {
            anchors.centerIn: parent
            spacing: 4
            T { anchors.horizontalCenter: parent.horizontalCenter; text: tile.modelData.icon; size: 14; color: tile.isArmed ? Theme.bg : Theme.fg }
            T { anchors.horizontalCenter: parent.horizontalCenter; text: tile.isArmed ? "Click again" : tile.modelData.name; size: -1; color: tile.isArmed ? Theme.bg : Theme.fg }
          }
          HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
          Press { onActivated: page.run(tile.modelData) }
        }
      }
    }
  }

  Card {
    Layout.fillWidth: true
    implicitHeight: profiles.implicitHeight + 24

    ColumnLayout {
      id: profiles
      anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
      spacing: 8
      T { text: "Power profile"; color: Theme.dim }
      RowLayout {
        spacing: 8
        uniformCellSizes: true
        Repeater {
          model: [
            { p: PowerProfile.PowerSaver, name: "󰌪 Saver" },
            { p: PowerProfile.Balanced, name: "󰗑 Balanced" },
            { p: PowerProfile.Performance, name: "󰓅 Performance" }
          ]
          Button {
            required property var modelData
            visible: modelData.p !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
            Layout.fillWidth: true
            text: modelData.name
            accent: PowerProfiles.profile === modelData.p
            onClicked: PowerProfiles.profile = modelData.p
          }
        }
      }
    }
  }
}
