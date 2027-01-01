import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

// Drops down under the bar's layout icon (Panels.layoutAt is the icon's x): dwm's layouts and master/gap values
Overlay {
  id: win
  // the icon's x, kept while the popup plays its exit after layoutAt went back to -1
  property real at: -1
  readonly property real want: Panels.layoutAt
  onWantChanged: if (want >= 0) at = want
  Component.onCompleted: at = want
  onDismissed: Panels.layoutAt = -1

  PanelBox {
    id: panel
    transform: Appear { target: panel; shown: Panels.layoutAt >= 0 }
    x: Math.round(Math.max(8, Math.min(parent.width - width - 8, win.at - 20)))
    y: Theme.barHeight + 6
    width: 420
    height: column.implicitHeight + 24
    focus: true
    Keys.onEscapePressed: Panels.layoutAt = -1

    Column {
      id: column
      anchors { fill: parent; margins: 12 }
      spacing: 8
      T { text: "Layout"; size: 2; font.bold: true }
      // arrows move the keyboard selection, Enter applies it
      ColumnLayout {
        id: page
        width: parent.width
        focus: true
        readonly property int count: Dwm.layouts.length
        property int selected: Math.max(0, Dwm.layout)
        spacing: 10

        Keys.onLeftPressed: page.selected = (page.selected + page.count - 1) % page.count
        Keys.onRightPressed: page.selected = (page.selected + 1) % page.count
        Keys.onUpPressed: page.selected = (page.selected + page.count - grid.columns) % page.count
        Keys.onDownPressed: page.selected = (page.selected + grid.columns) % page.count
        Keys.onReturnPressed: Dwm.setLayout(page.selected)
        Keys.onEnterPressed: Dwm.setLayout(page.selected)

        T { visible: Dwm.layout < 0; Layout.fillWidth: true; text: "Needs Loom's dwm build (Super+Escape)"; color: Theme.dim; size: -1 }

        LayoutGrid {
          id: grid
          Layout.fillWidth: true
          selected: page.activeFocus ? page.selected : -1
        }

        Setting {
          label: "Master area"
          Range { value: Settings.s.mfact; from: 0.1; to: 0.9; step: 0.05; decimals: 2; onMoved: v => Settings.s.mfact = v }
        }
        Setting {
          label: "Master count"
          Range { value: Settings.s.nmaster; from: 0; to: 5; onMoved: v => Settings.s.nmaster = v }
        }
        Setting {
          label: "Window gap"
          Range { value: Settings.s.gapInner; from: 0; to: 40; suffix: " px"; onMoved: v => Settings.s.gapInner = v }
        }
      }
    }
  }
}
