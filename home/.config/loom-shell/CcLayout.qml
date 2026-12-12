import QtQuick
import QtQuick.Layouts

// dwm's layout for the focused monitor, and the master/gap values also on Settings > Layout
// Arrows move the keyboard selection, Enter applies it
ColumnLayout {
  id: page
  readonly property var s: Settings.s
  readonly property int count: Dwm.layouts.length
  property int selected: Math.max(0, Dwm.layout)
  spacing: 10

  Keys.onLeftPressed: selected = (selected + count - 1) % count
  Keys.onRightPressed: selected = (selected + 1) % count
  Keys.onUpPressed: selected = (selected + count - 4) % count
  Keys.onDownPressed: selected = (selected + 4) % count
  Keys.onReturnPressed: Dwm.setLayout(selected)
  Keys.onEnterPressed: Dwm.setLayout(selected)

  T { visible: Dwm.layout < 0; Layout.fillWidth: true; text: "Needs Loom's dwm build (Super+Escape)"; color: Theme.dim; size: -1 }

  GridLayout {
    Layout.fillWidth: true
    columns: 4
    rowSpacing: 6
    columnSpacing: 6

    Repeater {
      model: Dwm.layouts
      Rectangle {
        id: tile
        required property var modelData
        required property int index
        readonly property bool current: Dwm.layout === index
        readonly property color ink: current ? Theme.bg : Theme.accent
        Layout.fillWidth: true
        implicitHeight: 58
        radius: Theme.radius
        color: current ? Theme.accent : hover.hovered ? Theme.surface2 : Theme.surface
        border.width: page.selected === index && page.activeFocus ? 1 : 0
        border.color: Theme.fg
        Behavior on color { enabled: !Settings.s.reduceMotion; ColorAnimation { duration: 120 } }

        Column {
          anchors.centerIn: parent
          spacing: 4
          // the layout drawn as its windows
          Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 36
            height: 22
            Repeater {
              model: tile.modelData.boxes
              Rectangle {
                required property var modelData
                x: Math.round(modelData[0] * 36) + 1
                y: Math.round(modelData[1] * 22) + 1
                width: Math.round(modelData[2] * 36) - 2
                height: Math.round(modelData[3] * 22) - 2
                radius: 1
                color: tile.current ? Theme.accent : Theme.surface
                border.width: 1
                border.color: tile.ink
              }
            }
          }
          T { anchors.horizontalCenter: parent.horizontalCenter; text: tile.modelData.name; size: -2; color: tile.current ? Theme.bg : Theme.fg }
        }
        HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: Dwm.setLayout(tile.index) }
      }
    }
  }

  Setting {
    label: "Master area"
    Range { value: s.mfact; from: 0.1; to: 0.9; step: 0.05; decimals: 2; onMoved: v => s.mfact = v }
  }
  Setting {
    label: "Master count"
    Range { value: s.nmaster; from: 0; to: 5; onMoved: v => s.nmaster = v }
  }
  Setting {
    label: "Window gap"
    Range { value: s.gapInner; from: 0; to: 40; suffix: " px"; onMoved: v => s.gapInner = v }
  }
  Item { Layout.fillHeight: true }
}
