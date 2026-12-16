import QtQuick
import QtQuick.Layouts
import "../lib/weather.js" as Wmo
import qs.components
import qs.services

// The weather now and its details on the left, the next days or hours on the right
ColumnLayout {
  id: page
  readonly property var c: Weather.current
  readonly property var f: Weather.forecast
  property bool hourly: false
  readonly property var rows: f === null ? [] : hourly
    ? Wmo.nextHours(f.hourly, f.current.time, 3, 6).map(h => ({ name: h.time, code: h.code, temp: Weather.temp(h.temp) }))
    : f.daily.time.map((d, i) => ({ name: Qt.formatDate(new Date(d + "T00:00"), "ddd"), code: f.daily.weather_code[i],
                                    temp: Weather.temp(f.daily.temperature_2m_min[i]) + " / " + Weather.temp(f.daily.temperature_2m_max[i]) }))
  readonly property var details: f === null ? [] : [
    ["󰔏", "Feels like", Weather.temp(f.current.apparent_temperature)],
    ["󰖎", "Humidity", f.current.relative_humidity_2m + "%"],
    ["󰖝", "Wind", Math.round(f.current.wind_speed_10m) + " km/h " + Wmo.compass(f.current.wind_direction_10m)],
    ["󱃃", "Low", Weather.temp(f.daily.temperature_2m_min[0])],
    ["󱃂", "High", Weather.temp(f.daily.temperature_2m_max[0])],
    ["󰖜", "Sunrise", f.daily.sunrise[0].slice(11)],
    ["󰖛", "Sunset", f.daily.sunset[0].slice(11)],
    ["󰔉", "Elevation", Math.round(f.elevation) + " m"],
    ["󰖙", "UV index", f.current.uv_index.toFixed(1)],
    ["󰅐", "Timezone", f.timezone_abbreviation]
  ]

  component Card: Rectangle {
    radius: Theme.radius
    color: Theme.card
    border.color: Theme.surface2
  }

  T { visible: page.c === null; text: Weather.error || "Loading…"; color: Theme.dim }

  RowLayout {
    visible: page.c !== null
    spacing: 10

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 10

      Card {
        id: now
        Layout.fillWidth: true
        implicitHeight: 130
        clip: true

        // streaks behind the text while it rains
        Repeater {
          model: Weather.kind?.rain ? 28 : 0
          Rectangle {
            required property int index
            x: (index * 61) % now.width
            y: (index * 37) % now.height - 8
            width: 1
            height: 10 + index % 4 * 5
            rotation: 15
            color: Theme.accent
            opacity: 0.12 + index % 3 * 0.08
          }
        }

        RowLayout {
          anchors { fill: parent; margins: 12 }
          spacing: 12
          T { text: Weather.kind?.icon ?? ""; size: 56; color: Theme.accent }
          ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            T { text: page.c ? Weather.temp(page.c.temperature_2m) + Settings.s.weatherUnit : ""; size: 16; font.bold: true; color: Theme.accent }
            T { text: Weather.kind?.text ?? ""; Layout.fillWidth: true }
            T { text: Weather.place; color: Theme.dim; size: -1; Layout.fillWidth: true; wrapMode: Text.Wrap; maximumLineCount: 2 }
          }
        }
      }

      Card {
        Layout.fillWidth: true
        Layout.fillHeight: true
        implicitHeight: list.implicitHeight + 20
        ColumnLayout {
          id: list
          anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
          spacing: 7
          Repeater {
            model: page.details
            RowLayout {
              required property var modelData
              spacing: 8
              T { text: modelData[0]; color: Theme.accent; Layout.preferredWidth: 16 }
              T { text: modelData[1]; color: Theme.dim; Layout.fillWidth: true }
              T { text: modelData[2]; font.bold: true }
            }
          }
        }
      }
    }

    Card {
      Layout.preferredWidth: 172
      Layout.fillHeight: true
      ColumnLayout {
        anchors { fill: parent; margins: 10 }
        spacing: 6

        RowLayout {
          spacing: 0
          Button { text: "Daily"; accent: !page.hourly; Layout.fillWidth: true; onClicked: page.hourly = false }
          Button { text: "Hourly"; accent: page.hourly; Layout.fillWidth: true; onClicked: page.hourly = true }
        }

        Repeater {
          model: page.rows
          ColumnLayout {
            required property var modelData
            required property int index
            readonly property var kind: Wmo.wmo(modelData.code)
            Layout.fillHeight: true
            spacing: 2
            Rectangle { visible: index > 0; Layout.fillWidth: true; implicitHeight: 1; color: Theme.surface2 }
            Item { Layout.fillHeight: true }
            RowLayout {
              spacing: 6
              T { text: kind.icon; color: Theme.accent; size: 2 }
              T { text: modelData.name; font.bold: true; Layout.fillWidth: true }
              T { text: modelData.temp }
            }
            T { text: kind.text; color: Theme.dim; size: -1; Layout.fillWidth: true }
            Item { Layout.fillHeight: true }
          }
        }
      }
    }
  }
}
