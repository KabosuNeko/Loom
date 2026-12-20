import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import "../lib/weather.js" as Wmo
import qs.components
import qs.services

ColumnLayout {
  id: home
  spacing: 8

  // every quick toggle by id (Settings.s.homeTiles); icon and active are functions so a Tile's bindings follow them
  readonly property var tiles: ({
    wifi: { name: "Wi-Fi", icon: () => "󰖩", active: () => Networking.wifiEnabled, run: () => Networking.wifiEnabled = !Networking.wifiEnabled },
    bluetooth: { name: "Bluetooth", icon: () => "󰂯", active: () => Bluetooth.defaultAdapter?.enabled ?? false,
                 run: () => { if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled } },
    screenshot: { name: "Screenshot", icon: () => "󰄀", active: () => false,
                  run: () => { Panels.ccOpen = false; Quickshell.execDetached(["sh", "-c", "sleep 0.3; exec ~/.local/bin/screenshot"]) } },
    night: { name: "Night", icon: () => "󰖔", active: () => NightLight.on, run: () => NightLight.toggle() },
    silent: { name: "Silent", icon: () => Notifs.dnd ? "󰂛" : "󰂚", active: () => Notifs.dnd, run: () => Notifs.toggleDnd() },
    boost: { name: "Boost", icon: () => "󰓅", active: () => PowerProfiles.profile === PowerProfile.Performance,
             run: () => PowerProfiles.profile = PowerProfiles.profile === PowerProfile.Performance ? PowerProfile.Balanced : PowerProfile.Performance },
    awake: { name: "Awake", icon: () => KeepAwake.on ? "󰅶" : "󰛊", active: () => KeepAwake.on, run: () => KeepAwake.on = !KeepAwake.on },
    record: { name: "Record", icon: () => "󰕧", active: () => Recorder.active, run: () => Recorder.toggle() },
    mute: { name: "Mute", icon: () => "󰝟", active: () => Pipewire.defaultAudioSink?.audio?.muted ?? false,
            run: () => { const a = Pipewire.defaultAudioSink?.audio; if (a) a.muted = !a.muted } }
  })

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

  Card {
    Layout.fillWidth: true
    implicitHeight: 66

    Row {
      anchors { fill: parent; margins: 10 }
      spacing: 12
      ClippingRectangle {
        width: 46; height: 46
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

      Card {
        Layout.fillWidth: true
        implicitHeight: 76

        Row {
          anchors { fill: parent; margins: 10 }
          spacing: 10
          Rectangle {
            width: 56; height: 56; radius: Theme.radius
            color: Theme.surface2
            clip: true
            T { anchors.centerIn: parent; text: "󰝚"; size: 8; color: Theme.dim }
            Image {
              anchors.fill: parent
              source: Media.player?.trackArtUrl ?? ""
              sourceSize: Qt.size(112, 112)
              fillMode: Image.PreserveAspectCrop
              asynchronous: true
            }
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

      // today, then the weather now and for the next days; the time is on the bar already
      Card {
        Layout.fillWidth: true
        Layout.fillHeight: true
        implicitHeight: 140

        ColumnLayout {
          anchors { fill: parent; margins: 10 }
          spacing: 8

          Item {
            Layout.fillWidth: true
            implicitHeight: day.implicitHeight
            RowLayout {
              id: day
              anchors.fill: parent
              spacing: 10
              T { text: clock.date.getDate(); size: 22; font.bold: true; color: Theme.accent }
              ColumnLayout {
                spacing: 0
                T { text: Qt.formatDate(clock.date, "dddd"); font.bold: true; Layout.fillWidth: true }
                T { text: Qt.formatDate(clock.date, "MMMM yyyy"); color: Theme.dim; size: -1 }
              }
            }
            Press { onActivated: Panels.ccPage = "calendar" }
          }

          Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.surface2 }

          Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: ahead.implicitHeight
            ColumnLayout {
              id: ahead
              anchors.fill: parent
              spacing: 6
              T {
                Layout.fillWidth: true
                text: Weather.current ? Weather.kind.icon + "  " + Weather.temp(Weather.current.temperature_2m) + Settings.s.weatherUnit + "  " + Weather.kind.text : Weather.error
                color: Weather.current ? Theme.fg : Theme.dim
              }
              RowLayout {
                Layout.fillHeight: true
                uniformCellSizes: true
                Repeater {
                  model: Weather.forecast ? [1, 2, 3] : []
                  ColumnLayout {
                    required property int modelData
                    readonly property var daily: Weather.forecast.daily
                    spacing: 1
                    T { text: Qt.formatDate(new Date(daily.time[modelData] + "T00:00"), "ddd"); color: Theme.dim; size: -1 }
                    T { text: Wmo.wmo(daily.weather_code[modelData]).icon + " " + Weather.temp(daily.temperature_2m_max[modelData]); Layout.fillWidth: true }
                  }
                }
              }
            }
            Press { onActivated: Panels.ccPage = "weather" }
          }
        }
      }
    }

    GridLayout {
      columns: 2
      uniformCellWidths: true
      rowSpacing: 8
      columnSpacing: 8

      // the toggles Settings > Panels picks, in its order
      Repeater {
        model: Settings.s.homeTiles.filter(id => home.tiles[id] !== undefined)
        Tile {
          Layout.alignment: Qt.AlignHCenter
          required property string modelData
          readonly property var tile: home.tiles[modelData]
          name: tile.name
          icon: tile.icon()
          active: tile.active()
          onClicked: tile.run()
        }
      }
    }
  }

  Item { Layout.fillHeight: true }
}
