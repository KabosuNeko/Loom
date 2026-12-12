import QtQuick
import QtQuick.Layouts
import Quickshell

// Drop-down control center: a sidebar of pages, one page loaded at a time
PanelWindow {
  id: win

  readonly property var pages: [
    { id: "home", icon: "󰋜", name: "Home" },
    { id: "media", icon: "󰝚", name: "Media" },
    { id: "audio", icon: "󰕾", name: "Audio" },
    { id: "power", icon: "󰐥", name: "Power" },
    { id: "network", icon: "󰖩", name: "Network" },
    { id: "bluetooth", icon: "󰂯", name: "Bluetooth" },
    { id: "weather", icon: "󰖐", name: "Weather" },
    { id: "calendar", icon: "󰃭", name: "Calendar" },
    { id: "notifications", icon: "󰂚", name: "Notifications" }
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

  Rectangle {
    id: panel
    x: Math.round((parent.width - width) / 2)
    y: Theme.barHeight + 6
    width: 580
    height: 420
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
      spacing: 12

      ColumnLayout {
        Layout.preferredWidth: 130
        Layout.minimumWidth: 130
        Layout.maximumWidth: 130
        Layout.fillHeight: true
        spacing: 2

        Repeater {
          model: win.pages
          Rectangle {
            required property var modelData
            readonly property bool current: modelData.id === win.page.id
            Layout.fillWidth: true
            implicitHeight: 26
            radius: Theme.radius
            color: current ? Theme.accent : hover.hovered ? Theme.surface : "transparent"

            T {
              anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
              text: parent.modelData.icon + "  " + parent.modelData.name
              color: parent.current ? Theme.bg : Theme.fg
            }
            HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: Panels.ccPage = parent.modelData.id }
          }
        }
        Item { Layout.fillHeight: true }
      }

      ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        RowLayout {
          Layout.fillWidth: true
          T { text: win.page.name; size: 2; font.bold: true; Layout.fillWidth: true }
          IconButton { icon: "󰒓"; size: 24; onClicked: Panels.openSettings() }
          IconButton { icon: "󰐥"; size: 24; onClicked: Panels.ccPage = "power" }
          IconButton { icon: "󰅖"; size: 24; onClicked: Panels.ccOpen = false }
        }

        Loader {
          Layout.fillWidth: true
          Layout.fillHeight: true
          source: "Cc" + win.page.name + ".qml"
        }
      }
    }
  }
}
