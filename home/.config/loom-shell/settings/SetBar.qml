import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

ColumnLayout {
  id: page
  spacing: 10

  readonly property var clockFormats: ["MMM dd hh:mm", "ddd dd/MM hh:mm", "dd/MM hh:mm", "hh:mm", "hh:mm:ss", "ddd h:mm AP"]
  property bool customClock: !clockFormats.includes(Settings.s.clockFormat)

  Section { text: "Size" }
  Setting {
    label: "Bar height"
    Range { value: Settings.s.barHeight; from: 26; to: 56; suffix: " px"; onMoved: v => Settings.s.barHeight = v }
  }
  Setting {
    label: "Element scale"
    hint: "Text and icons on the bar"
    Range { value: Settings.s.barScale; from: 0.8; to: 1.6; step: 0.1; decimals: 1; suffix: "x"; onMoved: v => Settings.s.barScale = v }
  }

  Section { text: "Style" }
  Setting {
    label: "Shape"
    Select {
      options: [{ value: "islands", label: "Islands" }, { value: "flush", label: "One strip" }]
      // anything but flush (an older "square" too) is islands
      current: Settings.s.barStyle === "flush" ? "flush" : "islands"
      onPicked: v => Settings.s.barStyle = v
    }
  }
  Setting {
    label: "Outline"
    hint: "The accent edge round each island, or under the strip"
    Toggle { checked: Settings.s.barOutline; onToggled: c => Settings.s.barOutline = c }
  }

  Section { text: "Clock and tags" }
  Setting {
    label: "Clock format"
    hint: "How the bar shows the date and time"
    Select {
      // each choice shown as the bar would show it now
      options: page.clockFormats.map(f => ({ value: f, label: Qt.formatDateTime(new Date(), f).toUpperCase() })).concat([{ value: "custom", label: "Custom" }])
      current: page.customClock ? "custom" : Settings.s.clockFormat
      onPicked: v => { page.customClock = v === "custom"; if (v !== "custom") Settings.s.clockFormat = v }
    }
  }
  Setting {
    visible: page.customClock
    label: "Custom format"
    hint: "Qt date format: dd day, MM or MMM month, ddd weekday, hh:mm 24h, h:mm AP 12h, ss seconds; Enter saves"
    Field { text: Settings.s.clockFormat; placeholder: "MMM dd hh:mm"; onAccepted: t => Settings.s.clockFormat = t.trim() || "MMM dd hh:mm" }
  }
  Setting {
    label: "Show empty tags"
    hint: "All nine dwm tags, empty ones dimmed"
    Toggle { checked: Settings.s.showEmptyTags; onToggled: c => Settings.s.showEmptyTags = c }
  }
  Setting {
    label: "Tag names"
    hint: "Filled for a tag with windows, hollow for an empty one"
    Select {
      options: [{ value: "numbers", label: "1 2 3" }, { value: "squares", label: "■ □" },
                { value: "dots", label: "● ○" }, { value: "kanji", label: "一 二 三" }]
      current: Settings.s.tagStyle
      onPicked: v => Settings.s.tagStyle = v
    }
  }

  Section { text: "Weather" }
  Setting {
    label: "Location"
    hint: "A city, or \"city, country\"; the night light follows it"
    Field { text: Settings.s.weatherLocation; placeholder: Weather.zoneCity; onAccepted: t => Settings.s.weatherLocation = t.trim() }
  }
  Setting {
    label: "Unit"
    Select {
      options: [{ value: "C", label: "Celsius (°C)" }, { value: "F", label: "Fahrenheit (°F)" }]
      current: Settings.s.weatherUnit
      onPicked: v => Settings.s.weatherUnit = v
    }
  }
  Setting {
    label: "Refresh every"
    Range { value: Settings.s.weatherMinutes; from: 10; to: 180; step: 10; suffix: " min"; onMoved: v => Settings.s.weatherMinutes = v }
  }
  Setting {
    label: "Now"
    hint: Weather.error || (Weather.current ? Weather.place + ": " + Weather.kind.text + ", " + Weather.temp(Weather.current.temperature_2m) + Settings.s.weatherUnit : "Loading…")
    Button { text: "Refresh"; onClicked: Weather.refresh() }
  }

  Section { text: "Shown on the bar" }
  Repeater {
    model: [
      { id: "layout", name: "Layout", hint: "dwm's layout: click to choose, scroll to cycle" },
      { id: "battery", name: "Battery", hint: "Level, time left and percentage" },
      { id: "weather", name: "Weather", hint: "Now, next to the clock: its place and unit are above" },
      { id: "visualizer", name: "Visualizer", hint: "cava levels while something plays" },
      { id: "media", name: "Track", hint: "The playing title, scrolling when long" },
      { id: "updates", name: "Updates", hint: "A count when packages or Loom can be updated" },
      { id: "tray", name: "Tray button", hint: "Opens the system tray" },
      { id: "notifications", name: "Notifications" },
      { id: "clipboard", name: "Clipboard" },
      { id: "network", name: "Network" },
      { id: "bluetooth", name: "Bluetooth" },
      { id: "volume", name: "Volume" },
      { id: "brightness", name: "Brightness" },
      { id: "awake", name: "Keep awake" },
      { id: "recorder", name: "Screen recorder" }
    ]
    Setting {
      id: row
      required property var modelData
      label: modelData.name
      hint: modelData.hint ?? ""
      Toggle { checked: Settings.shown(row.modelData.id); onToggled: c => Settings.setShown(row.modelData.id, c) }
    }
  }
  Item { Layout.fillHeight: true }
}
