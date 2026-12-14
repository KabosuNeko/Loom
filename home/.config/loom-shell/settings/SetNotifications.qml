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
    label: "Popup position"
    Select {
      options: [{ value: "top-right", label: "Top right" }, { value: "top-left", label: "Top left" },
                { value: "bottom-right", label: "Bottom right" }, { value: "bottom-left", label: "Bottom left" }]
      current: s.popupPosition
      onPicked: v => s.popupPosition = v
    }
  }
  Setting {
    label: "Sound"
    hint: "A short chime with each popup"
    Toggle { checked: s.notifySound; onToggled: c => s.notifySound = c }
  }
  Setting {
    label: "Popup time"
    hint: "Critical notifications stay until clicked"
    Range { value: s.popupSeconds; from: 2; to: 20; suffix: " s"; onMoved: v => s.popupSeconds = v }
  }
  Setting {
    label: "Shown at once"
    hint: "More push the oldest out; they stay in the history"
    Range { value: s.popupMax; from: 1; to: 10; onMoved: v => s.popupMax = v }
  }
  Setting {
    label: "Popup width"
    Range { value: s.popupWidth; from: 260; to: 600; step: 20; suffix: " px"; onMoved: v => s.popupWidth = v }
  }
  Setting {
    label: "History"
    hint: Notifs.history.length + " notifications kept"
    Button { text: "Clear"; enabled: Notifs.history.length > 0; onClicked: Notifs.clear() }
  }

  T { text: "Apps"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
  T { Layout.fillWidth: true; text: Notifs.apps.length === 0 ? "Apps show up here once they notify" : "Off: no popup, the notification still lands in the history"; color: Theme.dim; size: -2 }
  Repeater {
    model: Notifs.apps
    Setting {
      required property string modelData
      label: modelData
      Toggle { checked: !s.mutedApps.includes(modelData); onToggled: c => Notifs.setMuted(modelData, !c) }
    }
  }
  Item { Layout.fillHeight: true }
}
