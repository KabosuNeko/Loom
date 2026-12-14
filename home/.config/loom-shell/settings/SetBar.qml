import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

ColumnLayout {
  spacing: 10

  T { text: "Size"; font.bold: true; color: Theme.accent; size: 1 }
  Setting {
    label: "Bar height"
    Range { value: Settings.s.barHeight; from: 26; to: 56; suffix: " px"; onMoved: v => Settings.s.barHeight = v }
  }
  Setting {
    label: "Element scale"
    hint: "Text and icons on the bar"
    Range { value: Settings.s.barScale; from: 0.8; to: 1.6; step: 0.1; decimals: 1; suffix: "x"; onMoved: v => Settings.s.barScale = v }
  }

  T { text: "Style"; font.bold: true; color: Theme.accent; size: 1 }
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

  T { text: "Clock and tags"; font.bold: true; color: Theme.accent; size: 1 }
  Setting {
    label: "Clock format"
    hint: "MMM dd hh:mm, ddd h:mm AP, hh:mm:ss (Qt date format)"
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

  T { text: "Weather"; font.bold: true; color: Theme.accent; size: 1 }
  Setting {
    label: "Location"
    hint: Weather.latlon !== "" ? "Found at " + Weather.latlon.replace(":", ", ") + " (wttr.in); the night light follows it" : "A city or any place wttr.in knows; empty: by IP"
    Field { text: Settings.s.weatherLocation; placeholder: "By IP"; onAccepted: t => Settings.s.weatherLocation = t.trim() }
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
    hint: Weather.error || (Weather.current ? Weather.current.weatherDesc[0].value + ", " + Weather.deg(Weather.current, "temp_") + Settings.s.weatherUnit : "Loading…")
    Button { text: "Refresh"; onClicked: Weather.refresh() }
  }

  T { text: "Shown on the bar"; font.bold: true; color: Theme.accent; size: 1 }
  Repeater {
    model: [
      { id: "layout", name: "Layout", hint: "dwm's layout: click to choose, scroll to cycle" },
      { id: "battery", name: "Battery", hint: "Level, time left and percentage" },
      { id: "weather", name: "Weather", hint: "Now, next to the clock: its place and unit are below" },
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
