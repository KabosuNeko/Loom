import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

// dwm reads its values from xrdb (dwm.mfact, ...) the moment they change; Mod+G/L/I/A still adjust live.
// picom restarts with a copy of picom.conf carrying the compositor's values.
ColumnLayout {
  readonly property var s: Settings.s
  spacing: 10

  T { text: "Layout"; font.bold: true; color: Theme.accent; size: 1 }
  T { Layout.fillWidth: true; text: "For the focused monitor; also from the bar's layout icon"; color: Theme.dim; size: -2 }
  T { visible: Dwm.layout < 0; Layout.fillWidth: true; text: "Needs Loom's dwm build (Super+Escape)"; color: Theme.dim; size: -1 }
  LayoutGrid { Layout.fillWidth: true }

  T { text: "Tiling"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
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
  Setting {
    label: "Focused border"
    hint: "The focused window's border colour"
    ColorPick {
      value: s.borderColor
      choices: [{ value: "", label: "Grey" }, { value: "accent", label: "Accent" }]
      onPicked: v => s.borderColor = v
    }
  }

  T { text: "Compositor"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
  Setting {
    label: "Compositor"
    hint: "Off: no transparency, shadows or blur (the bar islands lose their translucency)"
    Toggle { checked: s.picomEnabled; onToggled: c => s.picomEnabled = c }
  }
  Setting {
    enabled: s.picomEnabled
    label: "Focused window opacity"
    Range { value: s.activeOpacity; from: 0.5; to: 1; step: 0.05; decimals: 2; onMoved: v => s.activeOpacity = v }
  }
  Setting {
    label: "Other windows opacity"
    Range { value: s.inactiveOpacity; from: 0.5; to: 1; step: 0.05; decimals: 2; onMoved: v => s.inactiveOpacity = v }
  }
  Setting {
    label: "Shadows"
    Toggle { checked: s.shadows; onToggled: c => s.shadows = c }
  }
  Setting {
    label: "Blur behind translucent windows"
    Toggle { checked: s.blur; onToggled: c => s.blur = c }
  }
  Setting {
    label: "Fade in and out"
    Toggle { checked: s.fading; onToggled: c => s.fading = c }
  }
  Setting {
    label: "Rounded corners"
    Range { value: s.cornerRadius; from: 0; to: 16; suffix: " px"; onMoved: v => s.cornerRadius = v }
  }

  T { text: "App opacity"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
  T {
    Layout.fillWidth: true
    text: "Set from the launcher (Window opacity) on the focused app; over the opacities above"
    color: Theme.dim
    size: -2
  }
  Repeater {
    model: Object.keys(s.appOpacity).sort()
    Setting {
      id: app
      required property string modelData
      label: modelData
      RowLayout {
        spacing: 8
        Range { value: s.appOpacity[app.modelData]; from: 20; to: 100; step: 5; suffix: "%"; onMoved: v => s.appOpacity = Object.assign({}, s.appOpacity, { [app.modelData]: v }) }
        Button {
          text: "Remove"
          onClicked: { const o = Object.assign({}, s.appOpacity); delete o[app.modelData]; s.appOpacity = o }
        }
      }
    }
  }
  Item { Layout.fillHeight: true }
}
