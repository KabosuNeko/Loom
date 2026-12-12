import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
  id: page
  readonly property var s: Settings.s
  property bool hasXinput: true
  spacing: 10

  Process { running: true; command: ["sh", "-c", "command -v xinput"]; onExited: code => page.hasXinput = code === 0 }

  T { text: "Keyboard"; font.bold: true }
  Setting {
    label: "Repeat delay"
    hint: "How long a held key waits before repeating"
    Range { value: page.s.repeatDelay; from: 150; to: 1000; step: 10; suffix: " ms"; onMoved: v => page.s.repeatDelay = v }
  }
  Setting {
    label: "Repeat rate"
    Range { value: page.s.repeatRate; from: 10; to: 80; suffix: "/s"; onMoved: v => page.s.repeatRate = v }
  }
  Setting {
    label: "Layouts"
    hint: "XKB names, comma separated: us,de. Vietnamese typing is fcitx5's job"
    Field { text: page.s.kbLayout; placeholder: "us"; onAccepted: t => page.s.kbLayout = t.trim() || "us" }
  }
  Setting {
    label: "Options"
    hint: "Switching layouts and remaps"
    Select {
      options: [{ value: "", label: "None" }, { value: "grp:alt_shift_toggle", label: "Alt+Shift switches layout" },
                { value: "grp:win_space_toggle", label: "Super+Space switches layout" }, { value: "caps:escape", label: "Caps Lock is Escape" },
                { value: "ctrl:nocaps", label: "Caps Lock is Ctrl" }, { value: "caps:swapescape", label: "Swap Caps Lock and Escape" }]
      current: page.s.kbOptions
      onPicked: v => page.s.kbOptions = v
    }
  }

  T { text: "Mouse and touchpad"; font.bold: true; Layout.topMargin: 6 }
  T { visible: !page.hasXinput; text: "Needs xinput (pacman -S xorg-xinput)"; color: Theme.accent }
  Setting {
    label: "Pointer speed"
    Range { value: page.s.pointerSpeed; from: -1; to: 1; step: 0.1; decimals: 1; onMoved: v => page.s.pointerSpeed = v }
  }
  Setting {
    label: "Natural scrolling"
    hint: "Touchpad only; a mouse wheel keeps its usual direction"
    Toggle { checked: page.s.naturalScroll; onToggled: c => page.s.naturalScroll = c }
  }
  Setting {
    label: "Tap to click"
    Toggle { checked: page.s.tapToClick; onToggled: c => page.s.tapToClick = c }
  }
  Setting {
    label: "Left handed"
    Toggle { checked: page.s.leftHanded; onToggled: c => page.s.leftHanded = c }
  }
  Item { Layout.fillHeight: true }
}
