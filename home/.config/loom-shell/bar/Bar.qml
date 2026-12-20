import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Networking
import Quickshell.Bluetooth
import "../lib/battery.js" as Battery
import qs.services

// A transparent strip of floating islands: tags and battery on the left,
// clock, a small visualizer and the playing track in the centre, status on the right
PanelWindow {
  id: bar

  required property var modelData
  readonly property var monitor: Dwm.monitorAt(modelData)
  readonly property var player: Media.player
  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var battery: UPower.displayDevice
  readonly property var netDevice: Networking.devices.values.find(d => d.connected) ?? null
  readonly property var adapter: Bluetooth.defaultAdapter
  property bool trayOpen: false

  screen: modelData
  anchors { top: true; left: true; right: true }
  implicitHeight: Theme.barHeight
  color: "transparent"

  Rectangle {
    visible: Settings.s.barStyle === "flush"
    anchors.fill: parent
    color: Theme.panel
    Rectangle {
      visible: Settings.s.barOutline
      anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
      height: 1
      color: Theme.edge
    }
  }

  PwObjectTracker { objects: [bar.sink] }
  SystemClock { id: clock; precision: /s/.test(Settings.s.clockFormat) ? SystemClock.Seconds : SystemClock.Minutes }

  Row {
    anchors { left: parent.left; leftMargin: 12; top: parent.top; topMargin: 6 }
    spacing: 6

    // dwm tags that are viewed or hold windows
    Pill {
      Repeater {
        model: 9
        Label {
          required property int index
          readonly property int bit: 1 << index
          readonly property bool viewed: bar.monitor !== null && (bar.monitor.tags & bit) !== 0
          readonly property bool occupied: bar.monitor !== null && (bar.monitor.occupied & bit) !== 0
          readonly property bool urgent: bar.monitor !== null && (bar.monitor.urgent & bit) !== 0
          visible: Settings.s.showEmptyTags || viewed || occupied || urgent
          value: Settings.s.tagStyle === "squares" ? (viewed || occupied ? "■" : "□")
                 : Settings.s.tagStyle === "dots" ? (viewed || occupied ? "●" : "○")
                 : Settings.s.tagStyle === "kanji" ? "一二三四五六七八九"[index] : index + 1
          color: viewed || urgent ? Theme.accent : occupied ? Theme.fg : Theme.dim
          font.underline: urgent
          onClicked: Dwm.view(index)
        }
      }
    }

    Pill {
      id: batt
      readonly property int level: Math.round((bar.battery?.percentage ?? 0) * 100)
      readonly property bool charging: bar.battery?.state === UPowerDeviceState.Charging
      // on the charger, charging or already full: the glyph keeps its bolt
      readonly property bool plugged: charging || bar.battery?.state === UPowerDeviceState.FullyCharged
                                      || bar.battery?.state === UPowerDeviceState.PendingCharge
      readonly property real remaining: charging ? bar.battery?.timeToFull ?? 0 : bar.battery?.timeToEmpty ?? 0
      readonly property bool shown: (bar.battery?.isLaptopBattery ?? false) && Settings.shown("battery")
      readonly property bool low: level <= Settings.s.batteryLow && !plugged
      readonly property bool critical: level <= Settings.s.batteryCritical && !plugged
      readonly property color tint: low ? Theme.danger : Theme.accent
      readonly property bool motion: !Settings.s.reduceMotion
      // tenths shown by the glyph: fills up from the level while charging
      property int fill: Math.round(level / 10)
      spacing: 8

      Timer {
        running: batt.shown && batt.charging && batt.motion
        interval: 500
        repeat: true
        onTriggered: batt.fill = batt.fill >= 10 ? Math.round(batt.level / 10) : batt.fill + 1
        onRunningChanged: if (!running) batt.fill = Qt.binding(() => Math.round(batt.level / 10))
      }

      // dim until dwm publishes its layout
      Label {
        id: layoutIcon
        visible: Settings.shown("layout")
        icon: Dwm.layouts[Math.max(0, Dwm.layout)].glyph
        color: Panels.layoutAt >= 0 ? Theme.accent : Dwm.layout < 0 ? Theme.dim : Theme.fg
        onClicked: Panels.layoutAt = Panels.layoutAt >= 0 ? -1 : layoutIcon.mapToItem(null, 0, 0).x
        onWheel: delta => Dwm.cycleLayout(delta > 0 ? -1 : 1)
      }
      Label {
        id: battIcon
        visible: batt.shown
        icon: Battery.glyph(batt.fill, batt.plugged)
        color: batt.tint
        onClicked: Panels.toggle("power")

        SequentialAnimation on opacity {
          running: batt.shown && batt.critical && batt.motion
          loops: Animation.Infinite
          NumberAnimation { to: 0.25; duration: 600 }
          NumberAnimation { to: 1; duration: 600 }
          onRunningChanged: if (!running) battIcon.opacity = 1
        }
        // plugging in or out: a short bounce, so the change is seen
        SequentialAnimation {
          id: bump
          NumberAnimation { target: battIcon; property: "scale"; to: 1.4; duration: 120; easing.type: Easing.OutQuad }
          NumberAnimation { target: battIcon; property: "scale"; to: 1; duration: 220; easing.type: Easing.OutBack }
        }
        Connections {
          target: batt
          function onPluggedChanged() { if (batt.motion) bump.restart() }
        }
      }
      Rectangle {
        visible: batt.shown
        anchors.verticalCenter: parent.verticalCenter
        width: 30
        height: 4
        color: Theme.surface2
        Rectangle {
          width: parent.width * batt.level / 100
          height: parent.height
          color: batt.tint
          Behavior on width { enabled: batt.motion; NumberAnimation { duration: 300 } }
          Behavior on color { enabled: batt.motion; ColorAnimation { duration: 300 } }
        }
      }
      Label {
        visible: batt.shown && value !== ""
        value: Battery.duration(batt.remaining)
        color: Theme.dim
      }
      Label {
        visible: batt.shown
        value: batt.level + "%"
        color: batt.low ? batt.tint : Theme.fg
      }
    }
  }

  // a level that just changed (volume, brightness) takes the centre for a moment: nothing covers the windows
  Pill {
    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 6 }
    visible: opacity > 0
    opacity: Osd.shown ? 1 : 0
    Behavior on opacity { enabled: !Settings.s.reduceMotion; NumberAnimation { duration: 150 } }
    spacing: 10
    Label { icon: Osd.icon; color: Theme.accent }
    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      width: 140
      height: 4
      color: Theme.surface2
      Rectangle {
        width: parent.width * Math.min(1, Osd.value)
        height: parent.height
        color: Theme.accent
        Behavior on width { enabled: !Settings.s.reduceMotion; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
      }
    }
    Label { value: Math.round(Osd.value * 100) + "%" }
  }

  Row {
    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 6 }
    // faded, not hidden: hiding would leave the clock pill, which shows while its items do, hidden for good;
    // the launcher's search field and the control center's title take its place too, on the screen they open on
    opacity: Osd.shown || (Panels.picker !== "" || Panels.ccOpen) && (bar.monitor?.focused ?? true) ? 0 : 1
    enabled: opacity === 1
    Behavior on opacity { enabled: !Settings.s.reduceMotion; NumberAnimation { duration: 150 } }
    spacing: 6

    Pill {
      Label {
        value: Qt.formatDateTime(clock.date, Settings.s.clockFormat || "MMM dd hh:mm").toUpperCase()
        font.letterSpacing: 1
        onClicked: Panels.toggle("calendar")
      }
      Label {
        readonly property bool shown: Settings.shown("weather") && Weather.current !== null
        visible: shown
        icon: shown ? Weather.kind?.icon ?? "" : ""
        value: shown ? Weather.temp(Weather.current.temperature_2m) : ""
        color: Theme.accent
        onClicked: Panels.toggle("weather")
      }
    }

    // mirrored cava levels: a flat line while nothing plays
    Pill {
      visible: bar.player !== null && Settings.shown("visualizer") && !Settings.s.reduceMotion
      implicitWidth: 64
      Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        Repeater {
          model: Settings.shown("visualizer") && !Settings.s.reduceMotion ? 24 : 0
          Rectangle {
            required property int index
            readonly property var levels: Cava.levels
            readonly property real v: levels.length === 12 ? levels[index < 12 ? 11 - index : index - 12] / 100 : 0
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 1 + v * 12
            color: Theme.fg
          }
        }
      }
      TapHandler { onTapped: Panels.toggle("media") }
    }

    // the track; one that does not fit scrolls while it plays, or under the pointer
    Pill {
      id: track
      readonly property string text: {
        const p = bar.player
        if (!p) return ""
        return (p.trackArtist ? p.trackTitle + " - " + p.trackArtist : p.trackTitle).toUpperCase()
      }
      visible: text !== "" && Settings.shown("media")
      implicitWidth: 180
      HoverHandler { id: over }

      Item {
        anchors.verticalCenter: parent.verticalCenter
        width: track.width - 20
        height: title.height
        clip: true

        TextMetrics { id: once; font: title.font; text: track.text }
        TextMetrics { id: lap; font: title.font; text: track.text + "      " }

        Label {
          id: title
          readonly property bool overflow: once.advanceWidth > parent.width
          // the title twice: scrolling one title plus the gap wraps around seamlessly
          value: overflow ? lap.text + track.text : track.text
          onClicked: mouse => mouse.button === Qt.RightButton ? Panels.toggle("media") : bar.player.togglePlaying()

          // a pixel about 30 times a second: an animation moves it no faster, but redraws the screen at its full rate
          Timer {
            id: scroll
            running: title.overflow && (over.hovered || (bar.player?.isPlaying ?? false)) && track.visible && !Settings.s.reduceMotion
            interval: 32
            repeat: true
            onTriggered: title.x = title.x - 1 <= -lap.advanceWidth ? title.x - 1 + lap.advanceWidth : title.x - 1
            onRunningChanged: if (!running) title.x = 0
          }
        }

        // letters fade out at the ends instead of being cut mid-glyph
        Repeater {
          model: !title.overflow ? [] : scroll.running ? [0, 1] : [1]
          Rectangle {
            required property int modelData
            x: modelData === 0 ? 0 : parent.width - width
            width: 14
            height: parent.height
            gradient: Gradient {
              orientation: Gradient.Horizontal
              GradientStop { position: 0; color: modelData === 0 ? Theme.panel : Qt.rgba(Theme.panel.r, Theme.panel.g, Theme.panel.b, 0) }
              GradientStop { position: 1; color: modelData === 0 ? Qt.rgba(Theme.panel.r, Theme.panel.g, Theme.panel.b, 0) : Theme.panel }
            }
          }
        }
      }
    }
  }

  Row {
    anchors { right: parent.right; rightMargin: 12; top: parent.top; topMargin: 6 }
    spacing: 6

    Pill {
      id: trayPill
      readonly property bool shown: bar.trayOpen && Settings.shown("tray")
      visible: trayPill.shown && SystemTray.items.values.length > 0
      spacing: 10
      Repeater {
        model: trayPill.shown ? SystemTray.items.values : []
        IconImage {
          id: trayIcon
          required property var modelData
          anchors.verticalCenter: parent.verticalCenter
          implicitSize: Theme.barFontSize + 3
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

    Pill {
      visible: Settings.shown("tray")
      Label {
        icon: bar.trayOpen ? "󰅂" : "󰅁"
        onClicked: bar.trayOpen = !bar.trayOpen
      }
    }

    Pill {
      Label {
        readonly property bool shown: Settings.shown("updates")
        visible: shown && Updates.count > 0
        icon: "󰚰"
        value: visible ? Updates.count : ""
        color: Theme.accent
        onClicked: Panels.openSettings("updates")
      }
      Label {
        visible: Settings.shown("notifications")
        icon: Notifs.dnd ? "󰂛" : "󰂚"
        color: Notifs.dnd ? Theme.accent : Theme.fg
        onClicked: mouse => mouse.button === Qt.RightButton ? Notifs.toggleDnd() : Panels.toggle("notifications")
      }
      Label {
        visible: Settings.shown("clipboard")
        icon: "󰅍"
        onClicked: Panels.picker = "clipboard"
      }
    }

    // the machine's state, apart from what is waiting for you above
    Pill {
      Label {
        visible: Settings.shown("network")
        readonly property real signal: bar.netDevice?.networks?.values.find(n => n.connected)?.signalStrength ?? 1
        icon: !bar.netDevice ? "󰤮" : bar.netDevice.type !== DeviceType.Wifi ? "󰈀" : ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"][Math.min(4, Math.floor(signal * 5))]
        color: bar.netDevice ? Theme.fg : Theme.dim
        onClicked: Panels.toggle("network")
      }
      Label {
        visible: bar.adapter !== null && Settings.shown("bluetooth")
        icon: !bar.adapter?.enabled ? "󰂲" : bar.adapter.devices.values.some(d => d.connected) ? "󰂱" : "󰂯"
        color: bar.adapter?.enabled ? Theme.fg : Theme.dim
        onClicked: Panels.toggle("bluetooth")
      }
      Label {
        readonly property var audio: bar.sink?.audio ?? null
        visible: audio !== null && Settings.shown("volume")
        icon: Osd.volumeGlyph(audio)
        value: audio ? Math.round(audio.volume * 100) + "%" : ""
        onClicked: mouse => mouse.button === Qt.RightButton ? Panels.toggle("audio") : audio.muted = !audio.muted
        onWheel: delta => audio.volume = Math.max(0, Math.min(Settings.s.volumeMax / 100, audio.volume + (delta > 0 ? 0.05 : -0.05)))
      }
      Label {
        visible: Osd.brightnessLevel >= 0 && Settings.shown("brightness")
        icon: "󰃠"
        value: Math.round(Osd.brightnessLevel * 100) + "%"
        onWheel: delta => Quickshell.execDetached(["sh", "-c",
          "brightnessctl -q set 5%" + (delta > 0 ? "+" : "-") + " && qs ipc -p ~/.config/loom-shell call osd brightness"])
      }
      Label {
        visible: Settings.shown("awake")
        icon: KeepAwake.on ? "󰅶" : "󰛊"
        color: KeepAwake.on ? Theme.accent : Theme.fg
        onClicked: KeepAwake.on = !KeepAwake.on
      }
      Label {
        readonly property bool shown: Settings.shown("recorder")
        visible: shown
        icon: "󰕧"
        color: shown && Recorder.active ? Theme.accent : Theme.fg
        onClicked: Recorder.toggle()
      }
      Label {
        icon: "󰐥"
        color: Panels.ccOpen && Panels.ccPage === "power" ? Theme.accent : Theme.fg
        onClicked: Panels.toggle("power")
      }
    }
  }
}
