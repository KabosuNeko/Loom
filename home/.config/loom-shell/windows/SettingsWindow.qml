import QtQuick
import QtQuick.Layouts
import Quickshell
import "../lib/nav.js" as Nav
import qs.components
import qs.services

// Settings: a sidebar of named sections, one page loaded at a time, scrolling when long
PanelWindow {
  id: win

  readonly property var pages: [
    { id: "appearance", icon: "󰏘", name: "Appearance" },
    { id: "bar", icon: "󰍜", name: "Bar" },
    { id: "notifications", icon: "󰂚", name: "Notifications" },
    { id: "display", icon: "󰍹", name: "Display" },
    { id: "input", icon: "󰌌", name: "Input" },
    { id: "layout", icon: "󰕰", name: "Layout" },
    { id: "compositor", icon: "󰗘", name: "Compositor" },
    { id: "power", icon: "󰂄", name: "Power" },
    { id: "defaults", icon: "󰀻", name: "Default apps" },
    { id: "startup", icon: "󰐊", name: "Startup" },
    { id: "audio", icon: "󰕾", name: "Audio" },
    { id: "network", icon: "󰖩", name: "Network" },
    { id: "bluetooth", icon: "󰂯", name: "Bluetooth" },
    { id: "nightlight", icon: "󰖔", name: "Night light" },
    { id: "capture", icon: "󰄀", name: "Capture" },
    { id: "updates", icon: "󰚰", name: "Updates" },
    { id: "system", icon: "󰌢", name: "System" },
    { id: "monitor", icon: "󰓅", name: "Monitor" }
  ]
  readonly property var page: pages.find(p => p.id === Panels.settingsPage) ?? pages[0]
  function step(d) { Panels.settingsPage = pages[(pages.indexOf(page) + d + pages.length) % pages.length].id }
  readonly property var sources: ({ network: "../controlcenter/CcNetwork.qml", bluetooth: "../controlcenter/CcBluetooth.qml", monitor: "../controlcenter/CcMonitor.qml" })

  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: true

  MouseArea { anchors.fill: parent; onClicked: Panels.settingsOpen = false }

  Rectangle {
    id: panel
    transform: Appear { target: panel; shown: Panels.settingsOpen }
    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - height) / 2)
    width: 920
    height: 650
    color: Theme.panel
    radius: Theme.radius
    border.color: Theme.edge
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

    MouseArea { anchors.fill: parent }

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
          T { text: win.page.name; size: 2; font.bold: true; Layout.fillWidth: true }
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
            width: flick.width - 8
            height: flick.contentHeight
            source: win.sources[win.page.id] ?? "../settings/Set" + win.page.name.replace(/ /g, "") + ".qml"
            onSourceChanged: flick.contentY = 0
          }
        }
      }
    }
  }
}
