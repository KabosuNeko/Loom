import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

ColumnLayout {
  readonly property var s: Settings.s
  spacing: 10

  Setting {
    label: "Night light"
    hint: "redshift following the sun at the weather location"
    Toggle { checked: s.nightLight; onToggled: c => s.nightLight = c }
  }
  Setting {
    label: "Night temperature"
    Range { value: s.nightTemperature; from: 2500; to: 6000; step: 100; suffix: " K"; onMoved: v => s.nightTemperature = v }
  }
  Setting {
    label: "Location"
    hint: Weather.latlon !== "" ? "Found at " + Weather.latlon.replace(":", ", ") + " (wttr.in): also the weather page's place" : "Any place wttr.in knows"
    Field { text: s.weatherLocation; placeholder: "City"; onAccepted: t => s.weatherLocation = t.trim() }
  }
  T { visible: Weather.error !== ""; text: Weather.error; color: Theme.accent }
  Item { Layout.fillHeight: true }
}
