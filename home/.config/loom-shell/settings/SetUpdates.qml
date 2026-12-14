import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

ColumnLayout {
  spacing: 10

  Component.onCompleted: Updates.refresh()

  RowLayout {
    Layout.fillWidth: true
    spacing: 8
    T {
      Layout.fillWidth: true
      text: Updates.checking ? "Checking…" : Updates.count === 0 ? "Everything is up to date"
            : Updates.repo.length + " packages, " + Updates.aur.length + " from the AUR" + (Updates.loomBehind > 0 ? ", Loom " + Updates.loomBehind + " commits behind" : "")
      font.bold: true
    }
    Button { text: "Check now"; enabled: !Updates.checking; onClicked: Updates.refresh() }
  }
  T {
    visible: Updates.checked.getTime() > 0
    text: "Last checked " + Qt.formatDateTime(Updates.checked, "ddd hh:mm")
    color: Theme.dim
    size: -2
  }

  Setting {
    label: "System packages"
    hint: "Opens a terminal running yay -Syu: pacman shows the changes and asks first"
    Button { text: "Update"; accent: Updates.repo.length + Updates.aur.length > 0; onClicked: Updates.updateSystem() }
  }
  Setting {
    label: "Loom"
    hint: "Pull from git, restow, rebuild slock (sudo asks for your password) and dwm (restarts in place)"
    Button { text: "Update Loom"; accent: Updates.loomBehind > 0; onClicked: Updates.updateLoom() }
  }

  T { text: "Pending"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16; visible: Updates.count > 0 }
  Repeater {
    model: Updates.repo.concat(Updates.aur.map(l => l + "  (AUR)"))
    T {
      required property var modelData
      Layout.fillWidth: true
      text: modelData
      color: Theme.dim
    }
  }
  Item { Layout.fillHeight: true }
}
