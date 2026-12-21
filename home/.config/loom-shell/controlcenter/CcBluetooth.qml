import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.components
import qs.services

ColumnLayout {
  id: page
  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property var devices: adapter?.enabled ? adapter.devices.values.slice().sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired)) : []
  spacing: 8
  // a paired device is unpaired on a second click within 3 s
  property var forgetting: null
  Timer { id: disarm; interval: 3000; onTriggered: page.forgetting = null }
  function forget(d) {
    if (forgetting !== d) { forgetting = d; disarm.restart(); return }
    forgetting = null
    d.forget()
  }

  Component.onDestruction: if (adapter?.discovering) adapter.discovering = false

  RowLayout {
    Layout.fillWidth: true
    T { text: "Devices"; font.bold: true; Layout.fillWidth: true }
    IconButton {
      visible: page.adapter?.enabled ?? false
      size: 24; icon: "󰑐"
      active: page.adapter?.discovering ?? false
      onClicked: page.adapter.discovering = !page.adapter.discovering
    }
    IconButton {
      visible: page.adapter !== null
      size: 24; icon: "󰂯"
      active: page.adapter?.enabled ?? false
      onClicked: page.adapter.enabled = !page.adapter.enabled
    }
  }

  // BlueZ refuses to connect, pair or forget while the adapter is off, so nothing is listed then
  T { visible: !page.adapter?.enabled; text: page.adapter ? "Bluetooth is off" : "No Bluetooth adapter"; color: Theme.dim }

  ListView {
    // the arrows walk the rows' buttons (nav.js), not the list's own current item
    keyNavigationEnabled: false
    Layout.fillWidth: true
    Layout.fillHeight: true
    clip: true
    spacing: 4
    model: page.devices

    delegate: Rectangle {
      required property var modelData
      width: ListView.view.width
      implicitHeight: 30
      radius: Theme.radius
      color: modelData.connected ? Theme.surface2 : Theme.surface

      RowLayout {
        anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
        // above the row's Press: the forget glyph takes its own clicks
        z: 1
        T { text: modelData.connected ? "󰂱" : "󰂯" }
        T { Layout.fillWidth: true; text: modelData.name || modelData.address; font.bold: modelData.connected }
        T { visible: modelData.batteryAvailable; text: Math.round(modelData.battery * 100) + "%"; color: Theme.dim }
        T {
          text: modelData.pairing ? "pairing…" : modelData.connected ? "connected" : modelData.paired ? "paired" : ""
          color: Theme.dim
          size: -1
        }
        // a paired device: unpair it
        T {
          visible: modelData.paired
          text: page.forgetting === modelData ? "Forget? 󰆴" : "󰆴"
          color: page.forgetting === modelData ? Theme.accent : Theme.dim
          MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: page.forget(modelData) }
        }
      }

      Press {
        onActivated: {
          const d = parent.modelData
          if (d.connected) d.disconnect()
          else if (d.paired) d.connect()
          else d.pair()
        }
      }
    }
  }
}
