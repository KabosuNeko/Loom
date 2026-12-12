import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Networking
import Quickshell.Bluetooth

PanelWindow {
  id: bar

  required property var modelData
  readonly property var monitor: Dwm.monitorAt(modelData)
  readonly property var player: Media.player
  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var battery: UPower.displayDevice
  readonly property var netDevice: Networking.devices.values.find(d => d.connected) ?? null
  readonly property var adapter: Bluetooth.defaultAdapter

  screen: modelData
  anchors { top: true; left: true; right: true }
  implicitHeight: Theme.barHeight
  color: Theme.bg

  PwObjectTracker { objects: [bar.sink] }
  SystemClock { id: clock; precision: SystemClock.Minutes }

  // left: dwm tags; 1-5 always, higher ones while viewed or occupied
  Row {
    anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
    spacing: 4

    Repeater {
      model: 9
      Rectangle {
        required property int index
        readonly property int bit: 1 << index
        readonly property bool viewed: bar.monitor !== null && (bar.monitor.tags & bit) !== 0
        readonly property bool occupied: bar.monitor !== null && (bar.monitor.occupied & bit) !== 0
        readonly property bool urgent: bar.monitor !== null && (bar.monitor.urgent & bit) !== 0

        visible: index < 5 || viewed || occupied
        width: 18
        height: 18
        radius: 3
        color: viewed ? Theme.accent : urgent ? Theme.fg : occupied ? Theme.surface : "transparent"

        Text {
          anchors.centerIn: parent
          text: index + 1
          color: parent.viewed || parent.urgent ? Theme.bg : parent.occupied ? Theme.fg : Theme.dim
          font.family: Theme.font
          font.pixelSize: Theme.fontSize - 1
          font.bold: parent.viewed
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: Dwm.view(index)
        }
      }
    }
  }

  // centre: date, time and what is playing
  Row {
    anchors.centerIn: parent
    spacing: 14

    Label {
      value: Qt.formatDateTime(clock.date, "MMM dd  hh:mm").toUpperCase()
      font.bold: true
      font.letterSpacing: 1
      onClicked: Panels.toggle("home")
    }

    Label {
      visible: bar.player !== null && bar.player.trackTitle !== ""
      icon: bar.player?.isPlaying ? "󰐊" : "󰏤"
      value: {
        const p = bar.player
        if (!p) return ""
        const s = p.trackArtist ? p.trackArtist + " - " + p.trackTitle : p.trackTitle
        return s.length > 48 ? s.slice(0, 47) + "…" : s
      }
      color: Theme.dim
      onClicked: mouse => mouse.button === Qt.RightButton ? Panels.toggle("media") : bar.player.togglePlaying()
    }
  }

  // right: tray and system status
  RowLayout {
    anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
    spacing: 12

    Row {
      spacing: 8
      Repeater {
        model: SystemTray.items
        IconImage {
          id: trayIcon
          required property var modelData
          implicitSize: 15
          source: modelData.icon

          QsMenuAnchor {
            id: trayMenu
            menu: trayIcon.modelData.menu
            anchor.item: trayIcon
            anchor.edges: Edges.Bottom
          }

          MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: mouse => {
              const item = trayIcon.modelData
              if (mouse.button === Qt.MiddleButton) item.secondaryActivate()
              else if (mouse.button === Qt.RightButton || item.onlyMenu) { if (item.hasMenu) trayMenu.open() }
              else item.activate()
            }
          }
        }
      }
    }

    Label {
      icon: !bar.netDevice ? "󰖪" : bar.netDevice.type === DeviceType.Wifi ? "󰖩" : "󰈀"
      color: bar.netDevice ? Theme.fg : Theme.dim
      onClicked: Panels.toggle("network")
    }

    Label {
      visible: bar.adapter !== null
      icon: !bar.adapter?.enabled ? "󰂲" : bar.adapter.devices.values.some(d => d.connected) ? "󰂱" : "󰂯"
      color: bar.adapter?.enabled ? Theme.fg : Theme.dim
      onClicked: Panels.toggle("bluetooth")
    }

    Label {
      readonly property var audio: bar.sink?.audio ?? null
      visible: audio !== null
      icon: audio?.muted ? "󰝟" : "󰕾"
      value: audio ? Math.round(audio.volume * 100) + "%" : ""
      onClicked: mouse => mouse.button === Qt.RightButton ? Panels.toggle("audio") : audio.muted = !audio.muted
      onWheel: delta => audio.volume = Math.max(0, Math.min(1.5, audio.volume + (delta > 0 ? 0.05 : -0.05)))
    }

    Label {
      readonly property int level: Math.round((bar.battery?.percentage ?? 0) * 100)
      readonly property bool charging: bar.battery?.state === UPowerDeviceState.Charging
      visible: bar.battery?.isLaptopBattery ?? false
      icon: charging ? "󰂄" : ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"][Math.min(9, Math.floor(level / 10))]
      value: level + "%"
      color: level <= 15 && !charging ? Theme.accent : Theme.fg
      onClicked: Panels.toggle("power")
    }

    Label {
      icon: "󰐥"
      color: Panels.ccOpen ? Theme.accent : Theme.fg
      onClicked: Panels.toggle("power")
    }
  }
}
