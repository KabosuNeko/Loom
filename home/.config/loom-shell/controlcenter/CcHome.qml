import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import qs.components
import qs.services

ColumnLayout {
  spacing: 8

  // a quick toggle, named under its glyph: the glyphs alone do not say which is which
  component Tile: ColumnLayout {
    property alias icon: button.icon
    property alias active: button.active
    property string name
    signal clicked()
    spacing: 3
    IconButton { id: button; size: 48; Layout.alignment: Qt.AlignHCenter; onClicked: parent.clicked() }
    T { text: parent.name; size: -2; color: Theme.dim; Layout.alignment: Qt.AlignHCenter }
  }

  SystemClock { id: clock; precision: SystemClock.Minutes }

  Rectangle {
    Layout.fillWidth: true
    implicitHeight: 66
    radius: Theme.radius
    color: Theme.card

    Row {
      anchors { fill: parent; margins: 10 }
      spacing: 12
      ClippingRectangle {
        width: 46; height: 46; radius: 23
        color: Theme.accent
        T { anchors.centerIn: parent; text: "󰀄"; color: Theme.bg; size: 10 }
        // sourceSize: decode the photo at avatar size, not full size
        Image { anchors.fill: parent; source: "file://" + Quickshell.env("HOME") + "/.pfp.png"; sourceSize: Qt.size(92, 92); cache: false; fillMode: Image.PreserveAspectCrop; asynchronous: true }
      }
      Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        T { text: SysInfo.user + "@" + (SysInfo.info.host ?? ""); font.bold: true }
        T { text: "Uptime - " + SysInfo.uptimeText(); color: Theme.dim; size: -1 }
        T { text: (SysInfo.info.os ?? "") + " · " + (SysInfo.info.kernel ?? ""); color: Theme.dim; size: -1 }
      }
    }
  }

  RowLayout {
    Layout.fillWidth: true
    spacing: 8

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 8

      Rectangle {
        Layout.fillWidth: true
        implicitHeight: 76
        radius: Theme.radius
        color: Theme.card

        Row {
          anchors { fill: parent; margins: 10 }
          spacing: 10
          Rectangle {
            width: 56; height: 56; radius: Theme.radius
            color: Theme.surface2
            clip: true
            T { anchors.centerIn: parent; text: "󰝚"; size: 8; color: Theme.dim }
            Image { anchors.fill: parent; source: Media.player?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop; asynchronous: true }
          }
          Column {
            width: parent.width - 66
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            T { width: parent.width; text: Media.player?.trackTitle || "Nothing playing"; font.bold: true }
            T { width: parent.width; text: Media.player?.trackArtist ?? ""; color: Theme.dim; size: -1 }
            T {
              visible: Media.player !== null
              text: (Media.player?.isPlaying ? "Playing" : "Paused") + ((Media.player?.length ?? 0) > 0 ? " · " + Media.fmt(Media.player.position) + " / " + Media.fmt(Media.player.length) : "")
              color: Theme.dim
              size: -1
            }
          }
        }
        Press { onActivated: Panels.ccPage = "media" }
      }

      // the day and the weather; the time is on the bar already
      Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        implicitHeight: 56
        radius: Theme.radius
        color: Theme.card

        Row {
          anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
          spacing: 12
          Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            T { text: Qt.formatDateTime(clock.date, "dddd, d MMMM"); size: 2; font.bold: true }
            T {
              text: Weather.current ? Weather.icon(Weather.current.weatherCode) + " " + Weather.deg(Weather.current, "temp_") + Settings.s.weatherUnit + " · " + Weather.current.weatherDesc[0].value : Weather.error
              color: Theme.dim
              size: -1
            }
          }
        }
        Press { onActivated: Panels.ccPage = "today" }
      }
    }

    GridLayout {
      columns: 2
      rowSpacing: 8
      columnSpacing: 8

      Tile { name: "Wi-Fi"; icon: "󰖩"; active: Networking.wifiEnabled; onClicked: Networking.wifiEnabled = !Networking.wifiEnabled }
      Tile {
        name: "Bluetooth"; icon: "󰂯"
        active: Bluetooth.defaultAdapter?.enabled ?? false
        onClicked: if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled
      }
      Tile {
        name: "Screenshot"; icon: "󰄀"
        onClicked: { Panels.ccOpen = false; Quickshell.execDetached(["sh", "-c", "sleep 0.3; exec ~/.local/bin/screenshot"]) }
      }
      Tile { name: "Night"; icon: "󰖔"; active: NightLight.on; onClicked: NightLight.toggle() }
      Tile { name: "Silent"; icon: Notifs.dnd ? "󰂛" : "󰂚"; active: Notifs.dnd; onClicked: Notifs.toggleDnd() }
      Tile {
        name: "Boost"; icon: "󰓅"
        active: PowerProfiles.profile === PowerProfile.Performance
        onClicked: PowerProfiles.profile = active ? PowerProfile.Balanced : PowerProfile.Performance
      }
    }
  }

  Item { Layout.fillHeight: true }
}
