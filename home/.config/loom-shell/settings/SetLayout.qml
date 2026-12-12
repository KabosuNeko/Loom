import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

// dwm reads these from xrdb (dwm.mfact, ...) the moment they change; Mod+G/L/I/A still adjust live
ColumnLayout {
  readonly property var s: Settings.s
  spacing: 10

  T { text: "Layout"; font.bold: true }
  T { Layout.fillWidth: true; text: "For the focused monitor; also from the bar's layout icon"; color: Theme.dim; size: -2 }
  T { visible: Dwm.layout < 0; Layout.fillWidth: true; text: "Needs Loom's dwm build (Super+Escape)"; color: Theme.dim; size: -1 }
  LayoutGrid { Layout.fillWidth: true }

  T { text: "Tiling"; font.bold: true; Layout.topMargin: 6 }
  T { Layout.fillWidth: true; text: "Applied to every monitor; needs Loom's dwm build"; color: Theme.dim; size: -2 }
  Setting {
    label: "Master area"
    Range { value: s.mfact; from: 0.1; to: 0.9; step: 0.05; decimals: 2; onMoved: v => s.mfact = v }
  }
  Setting {
    label: "Master count"
    Range { value: s.nmaster; from: 0; to: 5; onMoved: v => s.nmaster = v }
  }
  Setting {
    label: "Gap between windows"
    Range { value: s.gapInner; from: 0; to: 40; suffix: " px"; onMoved: v => s.gapInner = v }
  }
  Setting {
    label: "Gap to the screen edge"
    Range { value: s.gapOuter; from: 0; to: 40; suffix: " px"; onMoved: v => s.gapOuter = v }
  }
  Setting {
    label: "Border"
    Range { value: s.borderPx; from: 0; to: 8; suffix: " px"; onMoved: v => s.borderPx = v }
  }
  Item { Layout.fillHeight: true }
}
