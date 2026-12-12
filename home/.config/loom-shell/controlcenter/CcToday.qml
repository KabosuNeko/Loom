import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

ColumnLayout {
  readonly property var c: Weather.current
  spacing: 10

  CalendarGrid { Layout.fillWidth: true }

  T { text: "Weather"; font.bold: true; Layout.topMargin: 6 }
  T { visible: c === null; text: Weather.error || "Loading…"; color: Theme.dim }

  RowLayout {
    visible: c !== null
    spacing: 16
    T { text: Weather.icon(c?.weatherCode); size: 36; color: Theme.accent }
    ColumnLayout {
      spacing: 2
      T { text: Weather.deg(c, "temp_") + Settings.s.weatherUnit; size: 14; font.bold: true }
      T { text: c?.weatherDesc[0].value ?? ""; color: Theme.dim }
      T { text: Weather.location || "Your location (by IP)"; color: Theme.dim; size: -1 }
    }
  }

  T {
    visible: c !== null
    text: "Feels like " + Weather.deg(c, "FeelsLike") + Settings.s.weatherUnit + "   󰖎 " + (c?.humidity ?? "") + "%   󰖝 " + (c?.windspeedKmph ?? "") + " km/h"
  }

  Repeater {
    model: Weather.days
    Rectangle {
      required property var modelData
      Layout.fillWidth: true
      implicitHeight: 32
      radius: Theme.radius
      color: Theme.card
      RowLayout {
        anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
        T { Layout.preferredWidth: 110; text: Qt.formatDate(new Date(modelData.date + "T00:00"), "ddd dd/MM") }
        T { text: Weather.icon(modelData.hourly[4]?.weatherCode); color: Theme.accent; size: 2 }
        Item { Layout.fillWidth: true }
        T { text: Weather.deg(modelData, "mintemp") + " / " + Weather.deg(modelData, "maxtemp") }
      }
    }
  }

  Item { Layout.fillHeight: true }
}
