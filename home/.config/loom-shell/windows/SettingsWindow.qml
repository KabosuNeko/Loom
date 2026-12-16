import QtQuick
import QtQuick.Layouts
import Quickshell
import "../lib/nav.js" as Nav
import qs.components
import qs.services

// Settings: a sidebar of named sections, one page loaded at a time, scrolling when long.
// A window of its own: dwm tiles, moves, resizes and tags it like any app
FloatingWindow {
  id: win

  // grouped, the rail names each group above its first page
  readonly property var pages: [
    { id: "network", icon: "󰖩", name: "Network", group: "Connections" },
    { id: "bluetooth", icon: "󰂯", name: "Bluetooth", group: "Connections" },
    { id: "audio", icon: "󰕾", name: "Audio", group: "Devices" },
    { id: "display", icon: "󰍹", name: "Display", group: "Devices" },
    { id: "input", icon: "󰌌", name: "Input", group: "Devices" },
    { id: "power", icon: "󰂄", name: "Power", group: "Devices" },
    { id: "appearance", icon: "󰏘", name: "Appearance", group: "Desktop" },
    { id: "bar", icon: "󰍜", name: "Bar", group: "Desktop" },
    { id: "panels", icon: "󰨇", name: "Panels", group: "Desktop" },
    { id: "windows", icon: "󰕰", name: "Windows", group: "Desktop" },
    { id: "notifications", icon: "󰂚", name: "Notifications", group: "Desktop" },
    { id: "apps", icon: "󰀻", name: "Apps", group: "Apps" },
    { id: "capture", icon: "󰄀", name: "Capture", group: "Apps" },
    { id: "account", icon: "󰀄", name: "Account", group: "System" },
    { id: "updates", icon: "󰚰", name: "Updates", group: "System" },
    { id: "system", icon: "󰌢", name: "System", group: "System" }
  ]
  readonly property var page: pages.find(p => p.id === Panels.settingsPage) ?? pages[0]
  function step(d) { Panels.settingsPage = pages[(pages.indexOf(page) + d + pages.length) % pages.length].id }

  title: "Loom Settings"
  implicitWidth: 920
  implicitHeight: 650
  color: Theme.panel
  // closed by dwm (its kill key) as well as by Esc and the close button
  onVisibleChanged: if (!visible) Panels.settingsOpen = false

  Item {
    id: panel
    anchors.fill: parent
    focus: true
    Keys.onPressed: e => e.accepted = Nav.key(e.key, e.modifiers, panel, loader, Window.activeFocusItem, win.step, () => Panels.settingsOpen = false)
    // a control reached by the keyboard scrolls into view
    readonly property Item focused: Window.activeFocusItem
    onFocusedChanged: {
      let i = focused
      while (i && i !== loader) i = i.parent
      if (!i) return
      const y = focused.mapToItem(flick.contentItem, 0, 0).y
      if (y < flick.contentY) flick.contentY = Math.max(0, y - 8)
      else if (y + focused.height > flick.contentY + flick.height)
        flick.contentY = Math.min(flick.contentHeight - flick.height, y + focused.height - flick.height + 8)
    }

    RowLayout {
      anchors.fill: parent
      anchors.margins: 12
      spacing: 14

      Rail {
        id: rail
        Layout.fillHeight: true
        pages: win.pages
        current: win.page.id
        // names, not only icons: Settings has too many pages to tell apart by icon
        labels: true
        active: panel.activeFocus
        onPicked: id => { Panels.settingsPage = id; panel.forceActiveFocus() }
      }

      Rectangle { Layout.fillHeight: true; implicitWidth: 1; color: Theme.surface }

      ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        RowLayout {
          Layout.fillWidth: true
          T { text: win.page.name; size: 2; font.bold: true; Layout.fillWidth: true; Layout.leftMargin: 16 }
          IconButton { icon: "󰅖"; size: 24; onClicked: Panels.settingsOpen = false }
        }

        Flickable {
          id: flick
          Layout.fillWidth: true
          Layout.fillHeight: true
          clip: true
          contentWidth: width
          contentHeight: Math.max(height, loader.item ? loader.item.implicitHeight : 0)
          boundsBehavior: Flickable.StopAtBounds

          Loader {
            id: loader
            // each page settles in, shorter than the panel's own entrance: stepping through pages stays quick
            transform: Appear { id: pageIn; target: loader; from: 6; duration: 100 }
            onLoaded: pageIn.replay()
            // the page spans the window, with even margins; Setting spreads its controls across it
            x: 16
            width: flick.width - 32
            height: flick.contentHeight
            source: "../settings/Set" + win.page.name + ".qml"
            onSourceChanged: flick.contentY = 0
          }
        }
      }
    }
  }
}
