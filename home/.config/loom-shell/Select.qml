import QtQuick
import QtQuick.Controls

// A dropdown: shows the current choice, opens a list (searchable when long).
// options: strings, or { value, label } objects
Rectangle {
  id: root

  property var options: []
  property var current
  property string placeholder: "Choose…"
  signal picked(var value)

  readonly property var items: options.map(o => typeof o === "object" ? o : { value: o, label: String(o) })
  readonly property var chosen: items.find(i => i.value === current)

  implicitWidth: 220
  implicitHeight: 26
  radius: Theme.radius
  color: hover.hovered ? Theme.surface2 : Theme.surface

  T {
    anchors { left: parent.left; right: arrow.left; leftMargin: 8; rightMargin: 6; verticalCenter: parent.verticalCenter }
    text: root.chosen ? root.chosen.label : (root.current !== undefined && root.current !== "" ? String(root.current) : root.placeholder)
    color: root.chosen || root.current ? Theme.fg : Theme.dim
  }
  T {
    id: arrow
    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
    text: "󰅀"
    color: Theme.dim
  }

  HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
  TapHandler { onTapped: { search.text = ""; popup.open(); if (search.visible) search.forceActiveFocus() } }

  Popup {
    id: popup
    y: root.height + 2
    width: Math.max(root.width, 240)
    height: Math.min(320, list.contentHeight + (search.visible ? 44 : 12))
    padding: 6
    background: Rectangle { color: Theme.bg; radius: Theme.radius; border.color: Theme.surface2 }

    Column {
      anchors.fill: parent
      spacing: 6

      Rectangle {
        id: searchBox
        visible: root.items.length > 10
        width: parent.width
        height: visible ? 26 : 0
        radius: Theme.radius
        color: Theme.surface
        TextInput {
          id: search
          anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
          verticalAlignment: TextInput.AlignVCenter
          color: Theme.fg
          font.family: Theme.font
          font.pixelSize: Theme.fontSize
          Keys.onEscapePressed: popup.close()
        }
      }

      ListView {
        id: list
        width: parent.width
        height: parent.height - (searchBox.visible ? 32 : 0)
        clip: true
        model: root.items.filter(i => i.label.toLowerCase().includes(search.text.toLowerCase()))
        delegate: Rectangle {
          required property var modelData
          width: ListView.view.width
          height: 26
          radius: Theme.radius
          color: modelData.value === root.current ? Theme.surface2 : rowHover.hovered ? Theme.surface : "transparent"
          T {
            anchors { left: parent.left; right: parent.right; leftMargin: 8; rightMargin: 8; verticalCenter: parent.verticalCenter }
            text: parent.modelData.label
          }
          HoverHandler { id: rowHover; cursorShape: Qt.PointingHandCursor }
          TapHandler { onTapped: { root.picked(parent.modelData.value); popup.close() } }
        }
      }
    }
  }
}
