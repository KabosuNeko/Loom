import QtQuick
import QtQuick.Layouts
import Quickshell

// Settings: a sidebar of sections, one page loaded at a time, scrolling when long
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
    { id: "updates", icon: "󰚰", name: "Updates" },
    { id: "system", icon: "󰌢", name: "System" },
    { id: "monitor", icon: "󰍹", name: "Monitor" }
  ]
  readonly property var page: pages.find(p => p.id === Panels.settingsPage) ?? pages[0]
  function step(d) { Panels.settingsPage = pages[(pages.indexOf(page) + d + pages.length) % pages.length].id }
  readonly property var sources: ({ network: "CcNetwork.qml", bluetooth: "CcBluetooth.qml", monitor: "CcMonitor.qml" })

  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: true

  MouseArea { anchors.fill: parent; onClicked: Panels.settingsOpen = false }

  Rectangle {
    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - height) / 2)
    width: 860
    height: 600
    color: Theme.bg
    radius: Theme.radius
    border.color: Theme.surface2
    focus: true
    Keys.onEscapePressed: Panels.settingsOpen = false
    Keys.onUpPressed: win.step(-1)
    Keys.onDownPressed: win.step(1)

    MouseArea { anchors.fill: parent }

    RowLayout {
      anchors.fill: parent
      anchors.margins: 12
      spacing: 14

      ColumnLayout {
        Layout.preferredWidth: 150
        Layout.minimumWidth: 150
        Layout.maximumWidth: 150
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
            TapHandler { onTapped: Panels.settingsPage = parent.modelData.id }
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
            width: flick.width - 8
            height: flick.contentHeight
            source: win.sources[win.page.id] ?? "Set" + win.page.name.replace(/ /g, "") + ".qml"
            onSourceChanged: flick.contentY = 0
          }
        }
      }
    }
  }
}
