import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.components
import qs.services

ColumnLayout {
  id: page
  readonly property var s: Settings.s
  property bool hasXinput: true
  property bool hasTouchpad: false
  // gestures: touchegg's client runs in the session (.xinitrc), its daemon as a system service
  property string gestures: ""
  spacing: 10

  Process { running: true; command: ["sh", "-c", "command -v xinput"]; onExited: code => page.hasXinput = code === 0 }
  Process {
    running: true
    command: ["sh", "-c", 'for id in $(xinput list --id-only 2>/dev/null); do xinput list-props "$id" | grep -q "libinput Tapping Enabled (" && exit 0; done; exit 1']
    onExited: code => page.hasTouchpad = code === 0
  }
  Process {
    running: true
    command: ["sh", "-c", "command -v touchegg >/dev/null || { echo missing; exit; }; systemctl is-active -q touchegg && pgrep -xu \"$(id -u)\" touchegg >/dev/null && echo on || echo off"]
    stdout: StdioCollector { onStreamFinished: page.gestures = text.trim() }
  }

  T { text: "Keyboard"; font.bold: true; color: Theme.accent; size: 1 }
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

  T { text: "Mouse"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
  T { visible: !page.hasXinput; text: "Needs xinput (pacman -S xorg-xinput)"; color: Theme.accent }
  Setting {
    label: "Pointer speed"
    Range { value: page.s.pointerSpeed; from: -1; to: 1; step: 0.1; decimals: 1; onMoved: v => page.s.pointerSpeed = v }
  }
  Setting {
    label: "Flat acceleration"
    hint: "The pointer moves as far as the hand, fast or slow: for games and drawing"
    Toggle { checked: page.s.pointerFlat; onToggled: c => page.s.pointerFlat = c }
  }
  Setting {
    label: "Left handed"
    hint: "Mouse and touchpad"
    Toggle { checked: page.s.leftHanded; onToggled: c => page.s.leftHanded = c }
  }

  ColumnLayout {
    visible: page.hasTouchpad
    Layout.fillWidth: true
    spacing: 10

    T { text: "Touchpad"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
    Setting {
      label: "Speed"
      Range { value: page.s.touchpadSpeed; from: -1; to: 1; step: 0.1; decimals: 1; onMoved: v => page.s.touchpadSpeed = v }
    }
    Setting {
      label: "Natural scrolling"
      hint: "Content follows the fingers; a mouse wheel keeps its usual direction"
      Toggle { checked: page.s.naturalScroll; onToggled: c => page.s.naturalScroll = c }
    }
    Setting {
      label: "Scrolling"
      Select {
        options: [{ value: false, label: "Two fingers" }, { value: true, label: "Along the edge" }]
        current: page.s.edgeScroll
        onPicked: v => page.s.edgeScroll = v
      }
    }
    Setting {
      label: "Tap to click"
      hint: "One finger clicks, two right-click, three middle-click"
      Toggle { checked: page.s.tapToClick; onToggled: c => page.s.tapToClick = c }
    }
    Setting {
      label: "Tap and drag"
      hint: "Tap, then touch again and move to drag"
      Toggle { checked: page.s.tapDrag; onToggled: c => page.s.tapDrag = c }
    }
    Setting {
      label: "Right click"
      hint: "When the pad is pressed down"
      Select {
        options: [{ value: false, label: "Bottom-right corner" }, { value: true, label: "Two-finger press" }]
        current: page.s.clickFingers
        onPicked: v => page.s.clickFingers = v
      }
    }
    Setting {
      label: "Off while typing"
      hint: "Ignores a palm on the pad while keys are pressed"
      Toggle { checked: page.s.typingOff; onToggled: c => page.s.typingOff = c }
    }
    Setting {
      label: "Gestures"
      hint: (page.gestures === "off" ? "Not running: sudo systemctl enable --now touchegg, then log in again. "
             : page.gestures === "missing" ? "Needs touchegg: install.sh offers it on a laptop. " : "")
            + "Three fingers: left/right step through tags, up opens the launcher, down the control center; "
            + "four fingers left/right change the layout. In ~/.config/touchegg/touchegg.conf"
      T {
        text: page.gestures === "on" ? "On" : page.gestures === "off" ? "Off" : page.gestures === "missing" ? "Not installed" : ""
        color: page.gestures === "on" ? Theme.fg : Theme.accent
      }
    }
  }
  Item { Layout.fillHeight: true }
}
