import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.components
import qs.services

// The adapter, paired devices (connect, trust, forget) and pairing new ones; the control center keeps the quick list
ColumnLayout {
  id: page
  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property var devices: adapter ? adapter.devices.values : []
  readonly property var paired: devices.filter(d => d.paired || d.bonded).sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name))
  readonly property var others: devices.filter(d => !d.paired && !d.bonded)
  property var confirm: null
  spacing: 10

  Component.onDestruction: if (adapter?.discovering) adapter.discovering = false
  Timer { id: unconfirm; interval: 3000; onTriggered: page.confirm = null }

  T { visible: page.adapter === null; text: "No Bluetooth adapter"; color: Theme.dim }

  T { visible: page.adapter !== null; text: "Adapter"; font.bold: true; color: Theme.accent; size: 1 }
  Setting {
    visible: page.adapter !== null
    label: "Bluetooth"
    hint: page.adapter?.name ?? ""
    Toggle { checked: page.adapter?.enabled ?? false; onToggled: c => page.adapter.enabled = c }
  }
  Setting {
    visible: page.adapter?.enabled ?? false
    label: "Visible to other devices"
    hint: "Lets a phone or another computer find this one to pair"
    Toggle { checked: page.adapter?.discoverable ?? false; onToggled: c => page.adapter.discoverable = c }
  }

  T { visible: page.adapter?.enabled ?? false; text: "Paired devices"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
  T { visible: (page.adapter?.enabled ?? false) && page.paired.length === 0; text: "None"; color: Theme.dim }
  Repeater {
    model: (page.adapter?.enabled ?? false) ? page.paired : []
    Setting {
      id: row
      required property var modelData
      label: modelData.name || modelData.address
      hint: [modelData.connected ? "Connected" : "Not connected", modelData.batteryAvailable ? "battery " + Math.round(modelData.battery * 100) + "%" : "",
        modelData.address].filter(x => x !== "").join("  ·  ")
      RowLayout {
        spacing: 8
        T { text: "Trusted"; color: Theme.dim; size: -1 }
        // trusted devices connect on their own, without asking
        Toggle { checked: row.modelData.trusted; onToggled: c => row.modelData.trusted = c }
        Button { text: row.modelData.connected ? "Disconnect" : "Connect"; onClicked: row.modelData.connected ? row.modelData.disconnect() : row.modelData.connect() }
        // two presses: a forgotten device has to be paired again
        Button {
          text: page.confirm === row.modelData ? "Sure?" : "Forget"
          onClicked: {
            if (page.confirm !== row.modelData) { page.confirm = row.modelData; unconfirm.restart(); return }
            page.confirm = null
            row.modelData.forget()
          }
        }
      }
    }
  }

  RowLayout {
    visible: page.adapter?.enabled ?? false
    Layout.fillWidth: true
    Layout.topMargin: 6
    T { text: "Other devices"; font.bold: true; color: Theme.accent; size: 1; Layout.fillWidth: true }
    Button { text: page.adapter?.discovering ? "Stop scanning" : "Scan"; onClicked: page.adapter.discovering = !page.adapter.discovering }
  }
  T {
    visible: (page.adapter?.enabled ?? false) && page.others.length === 0
    text: page.adapter?.discovering ? "Looking…" : "Scan to find devices nearby"
    color: Theme.dim
  }
  Repeater {
    model: (page.adapter?.enabled ?? false) ? page.others : []
    Setting {
      id: other
      required property var modelData
      label: modelData.name || modelData.address
      hint: modelData.pairing ? "Pairing…" : modelData.address
      Button { text: other.modelData.pairing ? "Cancel" : "Pair"; onClicked: other.modelData.pairing ? other.modelData.cancelPair() : other.modelData.pair() }
    }
  }
  Item { Layout.fillHeight: true }
}
