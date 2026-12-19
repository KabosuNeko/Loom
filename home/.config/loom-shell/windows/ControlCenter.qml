import QtQuick
import QtQuick.Layouts
import Quickshell
import "../lib/nav.js" as Nav
import qs.components
import qs.services

// Drop-down control center: a rail of page icons, one page loaded at a time, as tall as it needs
PanelWindow {
  id: win

  readonly property var pages: [
    { id: "home", icon: "󰋜", name: "Home" },
    { id: "audio", icon: "󰕾", name: "Audio" },
    { id: "network", icon: "󰖩", name: "Network" },
    { id: "media", icon: "󰝚", name: "Media" },
    { id: "bluetooth", icon: "󰂯", name: "Bluetooth" },
    { id: "notifications", icon: "󰂚", name: "Notifications" },
    { id: "calendar", icon: "󰃭", name: "Calendar" },
    { id: "weather", icon: "󰖐", name: "Weather" },
    { id: "monitor", icon: "󰓅", name: "Monitor" },
    { id: "power", icon: "󰐥", name: "Power" }
  ]
  readonly property var page: pages.find(p => p.id === Panels.ccPage) ?? pages[0]
  function step(d) { Panels.ccPage = pages[(pages.indexOf(page) + d + pages.length) % pages.length].id }

  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: true

  Component.onCompleted: SysInfo.refresh()

  // a click anywhere outside the panel closes it
  MouseArea { anchors.fill: parent; onClicked: Panels.ccOpen = false }

  // the page's name and buttons take the bar's centre (the bar fades its own out), as the launcher's search does
  Rectangle {
    id: title
    transform: Appear { target: title; shown: Panels.ccOpen }
    x: panel.x
    y: Math.round((Theme.barHeight - height) / 2)
    width: panel.width
    height: Theme.pillHeight
    color: Theme.panel
    radius: Theme.radius
    border.color: Theme.edge

    MouseArea { anchors.fill: parent }

    RowLayout {
      id: header
      anchors { fill: parent; leftMargin: 10; rightMargin: 3 }
      spacing: 3
      T {
        // the rail icon under the pointer names itself here
        text: (win.pages.find(p => p.id === rail.hovered) ?? win.page).name
        color: rail.hovered !== "" && rail.hovered !== win.page.id ? Theme.dim : Theme.fg
        font.bold: true
        Layout.fillWidth: true
      }
      // the Settings page of the same name, where there is one
      IconButton {
        icon: "󰒓"; size: title.height - 6
        onClicked: Panels.openSettings(["calendar", "weather"].includes(Panels.ccPage) ? "bar" : ["audio", "network", "bluetooth", "notifications", "power"].includes(Panels.ccPage) ? Panels.ccPage : undefined)
      }
      IconButton { icon: "󰅖"; size: title.height - 6; onClicked: Panels.ccOpen = false }
    }
  }

  Rectangle {
    id: panel
    transform: Appear { target: panel; shown: Panels.ccOpen }
    x: Math.round((parent.width - width) / 2)
    y: Theme.barHeight + 6
    width: 500
    height: Math.min(560, Math.max(rail.implicitHeight, body.item?.implicitHeight ?? 0) + 20)
    // a page of another height grows or shrinks to it rather than jumping
    Behavior on height { enabled: !Settings.s.reduceMotion; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    color: Theme.panel
    radius: Theme.radius
    border.color: Theme.edge
    focus: true
    Keys.onPressed: e => e.accepted = Nav.key(e.key, e.modifiers, panel, body, Window.activeFocusItem, win.step, () => Panels.ccOpen = false)

    MouseArea { anchors.fill: parent }

    RowLayout {
      anchors.fill: parent
      anchors.margins: 10
      spacing: 10

      Rail {
        id: rail
        Layout.fillHeight: true
        pages: win.pages
        current: win.page.id
        pinned: 1
        active: panel.activeFocus
        onPicked: id => { Panels.ccPage = id; panel.forceActiveFocus() }
      }

      Rectangle { Layout.fillHeight: true; implicitWidth: 1; color: Theme.surface }

      ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        Loader {
          id: body
          // each page settles in, shorter than the panel's own entrance: stepping through pages stays quick
          transform: Appear { id: pageIn; target: body; from: 6; duration: 100 }
          onLoaded: pageIn.replay()
          Layout.fillWidth: true
          Layout.fillHeight: true
          source: "../controlcenter/Cc" + win.page.name + ".qml"
        }
      }
    }
  }
}
