import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.components
import qs.services

// XDG autostart entries that loom-autostart runs at login. Turning one off writes
// ~/.config/autostart/<file> with Hidden=true (a copy of the system entry when needed).
ColumnLayout {
  id: page
  property var entries: []
  spacing: 10

  Process {
    id: listing
    running: true
    command: [Quickshell.env("HOME") + "/.local/bin/loom-autostart", "--list"]
    stdout: StdioCollector {
      onStreamFinished: page.entries = text.split("\n").map(l => l.split("\t")).filter(f => f.length === 3)
        .map(f => ({ file: f[0], name: f[1] || f[0], on: f[2] === "true" }))
    }
  }
  Process { id: change; onExited: listing.running = true }

  function set(file, on) {
    change.command = ["sh", "-c", 'u="${XDG_CONFIG_HOME:-$HOME/.config}/autostart"; mkdir -p "$u"; f="$u/$1"; '
      + '[ -f "$f" ] || cp "/etc/xdg/autostart/$1" "$f" || exit 1; '
      + 'if grep -q "^Hidden=" "$f"; then sed -i "s/^Hidden=.*/Hidden=$2/" "$f"; else printf "Hidden=%s\\n" "$2" >> "$f"; fi',
      "sh", file, on ? "false" : "true"]
    change.running = true
  }
  function add(name, cmd) {
    const file = name.toLowerCase().replace(/[^a-z0-9]+/g, "-") + ".desktop"
    change.command = ["sh", "-c", 'u="${XDG_CONFIG_HOME:-$HOME/.config}/autostart"; mkdir -p "$u"; '
      + 'printf "[Desktop Entry]\\nType=Application\\nName=%s\\nExec=%s\\n" "$2" "$3" > "$u/$1"', "sh", file, name, cmd]
    change.running = true
  }

  T { Layout.fillWidth: true; text: "Run at login by loom-autostart (picom is started by .xinitrc)"; color: Theme.dim; size: -2 }
  Repeater {
    model: page.entries
    Setting {
      id: row
      required property var modelData
      label: modelData.name
      hint: modelData.file
      Toggle { checked: row.modelData.on; onToggled: c => page.set(row.modelData.file, c) }
    }
  }

  T { text: "Add a command"; font.bold: true; Layout.topMargin: 6 }
  RowLayout {
    spacing: 8
    Field { id: newName; implicitWidth: 150; placeholder: "Name" }
    Field { id: newCmd; Layout.fillWidth: true; placeholder: "Command" }
    Button {
      text: "Add"
      onClicked: {
        const n = newName.value.trim(), c = newCmd.value.trim()
        if (n === "" || c === "") return
        page.add(n, c)
        newName.clear()
        newCmd.clear()
      }
    }
  }
  Item { Layout.fillHeight: true }
}
