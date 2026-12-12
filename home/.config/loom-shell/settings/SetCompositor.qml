import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

// picom restarts with a copy of picom.conf carrying these values
ColumnLayout {
  readonly property var s: Settings.s
  spacing: 10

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
  Item { Layout.fillHeight: true }
}
