import QtQuick
import QtQuick.Layouts
import Quickshell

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
    { id: "power", icon: "󰐥", name: "Power" }
  ]
  readonly property var page: pages.find(p => p.id === Panels.ccPage) ?? pages[0]
  // the rail icon under the pointer names itself in the header
  property string hovered: ""
  function step(d) { Panels.ccPage = pages[(pages.indexOf(page) + d + pages.length) % pages.length].id }

  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: true

  Component.onCompleted: SysInfo.refresh()

  // a click anywhere outside the panel closes it
  MouseArea { anchors.fill: parent; onClicked: Panels.ccOpen = false }

  Rectangle {
    id: panel
    x: Math.round((parent.width - width) / 2)
    y: Theme.barHeight + 6
    width: 500
    height: Math.min(560, Math.max(rail.implicitHeight, header.implicitHeight + 10 + (body.item?.implicitHeight ?? 0)) + 20)
    color: Theme.bg
    radius: Theme.radius
    border.color: Theme.surface2
    focus: true
    Keys.onEscapePressed: Panels.ccOpen = false
    Keys.onUpPressed: win.step(-1)
    Keys.onDownPressed: win.step(1)

    MouseArea { anchors.fill: parent }

    RowLayout {
      anchors.fill: parent
      anchors.margins: 10
      spacing: 10

      ColumnLayout {
        id: rail
        Layout.fillHeight: true
        spacing: 2

        Repeater { model: win.pages.slice(0, -1); delegate: railButton }
        // power sits apart at the bottom
        Item { Layout.fillHeight: true }
        Repeater { model: win.pages.slice(-1); delegate: railButton }

        Component {
          id: railButton
          Rectangle {
            required property var modelData
            readonly property bool current: modelData.id === win.page.id
            implicitWidth: 32
            implicitHeight: 32
            radius: Theme.radius
            color: current ? Theme.accent : hover.hovered ? Theme.surface : "transparent"

            T { anchors.centerIn: parent; text: parent.modelData.icon; size: 2; color: parent.current ? Theme.bg : Theme.fg }
            HoverHandler {
              id: hover
              cursorShape: Qt.PointingHandCursor
              onHoveredChanged: win.hovered = hovered ? parent.modelData.id : win.hovered === parent.modelData.id ? "" : win.hovered
            }
            TapHandler { onTapped: Panels.ccPage = parent.modelData.id }
          }
        }
      }

      Rectangle { Layout.fillHeight: true; implicitWidth: 1; color: Theme.surface }

      ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        RowLayout {
          id: header
          Layout.fillWidth: true
          T {
            text: (win.pages.find(p => p.id === win.hovered) ?? win.page).name
            color: win.hovered !== "" && win.hovered !== win.page.id ? Theme.dim : Theme.fg
            size: 2
            font.bold: true
            Layout.fillWidth: true
          }
          IconButton { icon: "󰒓"; size: 24; onClicked: Panels.openSettings() }
          IconButton { icon: "󰅖"; size: 24; onClicked: Panels.ccOpen = false }
        }

        Loader {
          id: body
          Layout.fillWidth: true
          Layout.fillHeight: true
          source: "Cc" + win.page.name + ".qml"
        }
      }
    }
  }
}
