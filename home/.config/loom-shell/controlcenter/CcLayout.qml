import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

// dwm's layout for the focused monitor, and the master/gap values also on Settings > Windows
// Arrows move the keyboard selection, Enter applies it
ColumnLayout {
  id: page
  readonly property var s: Settings.s
  readonly property int count: Dwm.layouts.length
  property int selected: Math.max(0, Dwm.layout)
  spacing: 10

  Keys.onLeftPressed: selected = (selected + count - 1) % count
  Keys.onRightPressed: selected = (selected + 1) % count
  Keys.onUpPressed: selected = (selected + count - grid.columns) % count
  Keys.onDownPressed: selected = (selected + grid.columns) % count
  Keys.onReturnPressed: Dwm.setLayout(selected)
  Keys.onEnterPressed: Dwm.setLayout(selected)

  T { visible: Dwm.layout < 0; Layout.fillWidth: true; text: "Needs Loom's dwm build (Super+Escape)"; color: Theme.dim; size: -1 }

  LayoutGrid {
    id: grid
    Layout.fillWidth: true
    selected: page.activeFocus ? page.selected : -1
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
