import QtQuick
import QtQuick.Layouts

// dwm's layout for the focused monitor, and the master/gap values also on Settings > Layout
ColumnLayout {
  readonly property var s: Settings.s
  spacing: 10

  T { visible: Dwm.layout < 0; Layout.fillWidth: true; text: "Needs Loom's dwm build (sudo make install)"; color: Theme.dim; size: -1 }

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
        Layout.fillWidth: true
        implicitHeight: 52
        radius: Theme.radius
        color: current ? Theme.accent : hover.hovered ? Theme.surface2 : Theme.surface
        Behavior on color { enabled: !Settings.s.reduceMotion; ColorAnimation { duration: 120 } }

        Column {
          anchors.centerIn: parent
          spacing: 2
          T { anchors.horizontalCenter: parent.horizontalCenter; text: tile.modelData.glyph; size: 6; color: tile.current ? Theme.bg : Theme.accent }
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
