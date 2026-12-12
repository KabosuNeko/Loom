import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

ColumnLayout {
  readonly property var s: Settings.s
  spacing: 10

  Setting {
    label: "Do not disturb"
    hint: "No popups; critical notifications still show"
    Toggle { checked: s.dnd; onToggled: c => s.dnd = c }
  }
  Setting {
    label: "Popup time"
    hint: "Critical notifications stay until clicked"
    Range { value: s.popupSeconds; from: 2; to: 20; suffix: " s"; onMoved: v => s.popupSeconds = v }
  }
  Setting {
    label: "History"
    hint: Notifs.history.length + " notifications kept"
    Button { text: "Clear"; enabled: Notifs.history.length > 0; onClicked: Notifs.clear() }
  }
  Item { Layout.fillHeight: true }
}
