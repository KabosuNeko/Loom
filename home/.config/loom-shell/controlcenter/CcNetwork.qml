import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import qs.components
import qs.services

ColumnLayout {
  id: page
  readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
  readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired && d.connected) ?? null
  readonly property var networks: wifi ? wifi.networks.values.slice().sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength)) : []
  // the network whose password is being typed
  property var asking: null
  // held still while a password is typed: a new order rebuilds the rows and would empty the field
  property var rows: []
  Binding { target: page; property: "rows"; value: page.networks; when: page.asking === null; restoreMode: Binding.RestoreNone }
  spacing: 8

  // scan only while the page is open
  Component.onCompleted: if (wifi) wifi.scannerEnabled = true
  Component.onDestruction: { other.enabled = false; if (wifi) wifi.scannerEnabled = false }
  // the control center's page, closing after it opened Settings on this one, turns it off
  Connections { id: other; target: page.wifi; function onScannerEnabledChanged() { if (!page.wifi.scannerEnabled) page.wifi.scannerEnabled = true } }

  RowLayout {
    Layout.fillWidth: true
    T { text: "Wi-Fi"; font.bold: true; Layout.fillWidth: true }
    IconButton { size: 24; icon: "󰖩"; active: Networking.wifiEnabled; onClicked: Networking.wifiEnabled = !Networking.wifiEnabled }
  }

  T { visible: page.wired !== null; text: "󰈀  Wired: " + (page.wired?.name ?? ""); color: Theme.dim }
  T { visible: page.wifi === null; text: "No Wi-Fi device"; color: Theme.dim }

  ListView {
    // the arrows walk the rows' buttons (nav.js), not the list's own current item
    keyNavigationEnabled: false
    Layout.fillWidth: true
    Layout.fillHeight: true
    clip: true
    spacing: 4
    model: page.rows

    delegate: Rectangle {
      required property var modelData
      readonly property bool secured: modelData.security !== WifiSecurityType.Open
      width: ListView.view.width
      implicitHeight: page.asking === modelData ? 62 : 30
      radius: Theme.radius
      color: modelData.connected ? Theme.surface2 : Theme.surface

      RowLayout {
        anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 8; rightMargin: 4; topMargin: 4 }
        height: 22
        T { text: ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"][Math.min(4, Math.floor(modelData.signalStrength * 5))] }
        T { Layout.fillWidth: true; text: modelData.name; font.bold: modelData.connected }
        T { visible: modelData.stateChanging; text: "…"; color: Theme.dim }
        T { visible: secured; text: "󰌾"; color: Theme.dim }
        // a saved network: forget its password and settings
        ConfirmButton { id: forget; visible: modelData.known; implicitHeight: 22; label: "󰆴"; onConfirmed: modelData.forget() }
      }

      Press {
        // beside the forget button, not under it: a click there would connect too
        anchors.rightMargin: forget.visible ? forget.width + 4 : 0
        onActivated: {
          const n = parent.modelData
          if (!n.connected && !n.known && parent.secured) { page.asking = n; return }
          // a password being typed for another network is given up
          page.asking = null
          n.connected ? n.disconnect() : n.connect()
        }
      }

      Rectangle {
        visible: page.asking === parent.modelData
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 6 }
        height: 24
        radius: Theme.radius
        color: Theme.bg
        TextInput {
          id: psk
          anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
          verticalAlignment: TextInput.AlignVCenter
          echoMode: TextInput.Password
          color: Theme.fg
          font.family: Theme.font
          font.pixelSize: Theme.fontSize
          focus: parent.visible
          onAccepted: { page.asking?.connectWithPsk(text); page.asking = null }
          Keys.onEscapePressed: page.asking = null
        }
        T {
          visible: psk.text === ""
          anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
          text: "Password, Enter to connect"
          color: Theme.dim
        }
      }
    }
  }
}
