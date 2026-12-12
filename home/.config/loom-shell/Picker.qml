import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "dwm.js" as Parse

// One searchable list for apps, clipboard history, keybinds, open windows, ~/Projects and tmux sessions:
// type to filter, Up/Down to pick, Enter to run
PanelWindow {
  id: win

  readonly property string mode: Panels.picker
  // lines from the mode's command (keybinds, repos, tmux)
  property var lines: []

  readonly property var all: {
    if (mode === "apps")
      return DesktopEntries.applications.values.filter(a => !a.noDisplay)
        .sort((a, b) => a.name.localeCompare(b.name))
        .map(a => ({ name: a.name, sub: a.comment || a.genericName, icon: a.icon, run: () => a.execute() }))
    if (mode === "clipboard")
      return Clipboard.history.map(h => ({ name: h.text.split("\n")[0], glyph: "󰅍", run: () => Quickshell.clipboardText = h.text }))
    if (mode === "keybinds")
      return Parse.parseKeys(lines.join("\n")).map(k => ({ name: k.keys, detail: k.action, glyph: "󰌌", run: () => {} }))
    if (mode === "repos")
      return lines.map(n => ({ name: n, glyph: "󰉋", run: () => Quickshell.execDetached(
        ["kitty", "tmux", "new-session", "-As", n, "-c", Quickshell.env("HOME") + "/Projects/" + n]) }))
    if (mode === "windows")
      return Parse.parseWindows(lines.join("\n")).map(w => ({ name: w.title || w.cls, detail: (w.tag >= 0 ? (w.tag + 1) + "  " : "") + w.cls,
        icon: DesktopEntries.heuristicLookup(w.cls)?.icon ?? "", run: () => Dwm.activate(w.id) }))
    if (mode === "tmux")
      // reuse a tmux client already open in kitty, else open one (old Loom's tmux script)
      return lines.map(n => ({ name: n, glyph: "", run: () => Quickshell.execDetached(["sh", "-c",
        'c=$(tmux list-clients -F "#{client_tty} #{client_termname}" 2>/dev/null | awk \'$2 ~ /kitty/ { print $1; exit }\'); '
        + 'if [ -n "$c" ]; then tmux switch-client -c "$c" -t "$1"; else exec kitty tmux attach -t "$1"; fi', "sh", n]) }))
    return []
  }
  readonly property var modes: [
    { id: "apps", glyph: "󰀻", name: "Apps" }, { id: "windows", glyph: "󰖯", name: "Windows" },
    { id: "clipboard", glyph: "󰅍", name: "Clipboard" }, { id: "repos", glyph: "󰉋", name: "Repos" },
    { id: "tmux", glyph: "", name: "Tmux" }, { id: "keybinds", glyph: "󰌌", name: "Keys" }
  ]
  readonly property var items: all.filter(i => [i.name, i.detail, i.sub].join(" ").toLowerCase().includes(search.text.toLowerCase()))
  readonly property string empty: ({ clipboard: Settings.s.clipboardHistory ? "Clipboard history is empty" : "Clipboard history is off (Settings > System)", repos: "No folders in ~/Projects",
                                     tmux: "No tmux sessions" })[mode] ?? "Nothing found"

  function pick(item) {
    Panels.picker = ""
    item.run()
  }

  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: true

  Process {
    running: ["keybinds", "repos", "tmux", "windows"].includes(win.mode)
    command: win.mode === "keybinds"
      ? ["sh", "-c", 'cat "$(readlink -f "$HOME/.config/loom-shell")/../../../Suckless/dwm/config.h"']
      : win.mode === "repos"
        ? ["sh", "-c", 'for d in "$HOME"/Projects/*/; do [ -d "$d" ] && basename "$d"; done']
        : win.mode === "windows"
          // dwm's _NET_CLIENT_LIST, each with its tag (_NET_WM_DESKTOP), class and title
          ? ["sh", "-c", 'for w in $(xprop -root _NET_CLIENT_LIST | grep -oE "0x[0-9a-f]+"); do '
             + 'd=$(xprop -id "$w" _NET_WM_DESKTOP | grep -oE "[0-9]+$"); '
             + 'c=$(xprop -id "$w" WM_CLASS | sed -n "s/.*, \\"\\(.*\\)\\"$/\\1/p"); '
             + 't=$(xprop -id "$w" _NET_WM_NAME WM_NAME | sed -n "s/^[^=]*= \\"\\(.*\\)\\"$/\\1/p" | head -n1); '
             + 'printf "%s\\t%s\\t%s\\t%s\\n" "$w" "$d" "$c" "$t"; done']
          : ["tmux", "list-sessions", "-F", "#S"]
    stdout: StdioCollector { onStreamFinished: win.lines = text.split("\n").filter(l => l !== "") }
  }

  MouseArea { anchors.fill: parent; onClicked: Panels.picker = "" }

  Rectangle {
    x: Math.round((parent.width - width) / 2)
    y: Theme.barHeight + 6
    width: win.mode === "keybinds" ? 620 : 480
    height: 460
    color: Theme.bg
    radius: Theme.radius
    border.color: Theme.surface2

    MouseArea { anchors.fill: parent }

    Row {
      id: tabs
      anchors { top: parent.top; left: parent.left; right: parent.right; margins: 10 }
      spacing: 2
      Repeater {
        model: win.modes
        Rectangle {
          id: tab
          required property var modelData
          readonly property bool current: modelData.id === win.mode
          width: label.implicitWidth + 16
          height: 26
          radius: Theme.radius
          color: current ? Theme.accent : tabHover.hovered ? Theme.surface : "transparent"
          T { id: label; anchors.centerIn: parent; text: tab.modelData.glyph + " " + tab.modelData.name; color: tab.current ? Theme.bg : Theme.fg }
          HoverHandler { id: tabHover; cursorShape: Qt.PointingHandCursor }
          TapHandler { onTapped: if (!tab.current) Panels.openPicker(tab.modelData.id) }
        }
      }
    }

    Rectangle {
      id: field
      anchors { top: tabs.bottom; left: parent.left; right: parent.right; margins: 10 }
      height: 34
      radius: Theme.radius
      color: Theme.surface

      T { id: glass; anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "󰍉"; color: Theme.accent }

      TextInput {
        id: search
        anchors { fill: parent; leftMargin: 30; rightMargin: 10 }
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: Theme.fontSize + 1
        focus: true
        onTextChanged: list.currentIndex = 0
        Keys.onEscapePressed: Panels.picker = ""
        Keys.onUpPressed: list.decrementCurrentIndex()
        Keys.onDownPressed: list.incrementCurrentIndex()
        Keys.onReturnPressed: if (win.items.length > 0) win.pick(win.items[list.currentIndex])
        Keys.onEnterPressed: if (win.items.length > 0) win.pick(win.items[list.currentIndex])

        T {
          anchors.verticalCenter: parent.verticalCenter
          visible: search.text === ""
          text: "Search " + win.mode
          color: Theme.dim
        }
      }
    }

    T {
      anchors.centerIn: list
      visible: win.items.length === 0
      text: win.empty
      color: Theme.dim
    }

    ListView {
      id: list
      anchors { top: field.bottom; bottom: footer.top; left: parent.left; right: parent.right; margins: 10 }
      clip: true
      spacing: 2
      model: win.items
      highlightMoveDuration: 0

      delegate: Rectangle {
        id: row
        required property var modelData
        width: ListView.view.width
        height: modelData.sub ? 48 : 34
        radius: Theme.radius
        readonly property bool current: ListView.isCurrentItem
        color: current ? Theme.accent : hover.hovered ? Theme.surface : "transparent"

        Item {
          id: lead
          anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
          width: row.modelData.sub ? 30 : 20
          height: width

          // an icon the theme lacks falls back to a glyph, not a missing-image checkerboard
          readonly property string iconSource: row.modelData.icon ? Quickshell.iconPath(row.modelData.icon, true) : ""
          IconImage {
            anchors.fill: parent
            visible: lead.iconSource !== ""
            source: lead.iconSource
          }
          T {
            anchors.centerIn: parent
            visible: lead.iconSource === ""
            text: row.modelData.glyph ?? "󰣆"
            size: 2
            color: row.current ? Theme.bg : Theme.fg
          }
        }
        Column {
          id: name
          anchors { left: lead.right; leftMargin: 12; verticalCenter: parent.verticalCenter }
          width: row.modelData.detail === undefined ? parent.width - lead.width - 32 : 170
          spacing: 1
          T { width: parent.width; text: row.modelData.name; font.bold: row.modelData.sub !== undefined; color: row.current ? Theme.bg : Theme.fg }
          T { width: parent.width; visible: !!row.modelData.sub; text: row.modelData.sub ?? ""; size: -1; color: row.current ? Theme.bg : Theme.dim }
        }
        T {
          anchors { left: name.right; leftMargin: 10; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
          visible: row.modelData.detail !== undefined
          text: row.modelData.detail ?? ""
          color: row.current ? Theme.bg : Theme.dim
        }
        HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: win.pick(row.modelData) }
      }
    }

    Rectangle {
      id: footer
      anchors { bottom: parent.bottom; left: parent.left; right: parent.right; margins: 1 }
      height: 30
      color: Theme.surface
      bottomLeftRadius: Theme.radius
      bottomRightRadius: Theme.radius
      T {
        anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
        text: "󰌑 open    󰁅󰁝 move    Esc close"
        color: Theme.dim
        size: -1
      }
      T {
        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
        text: win.items.length + " / " + win.all.length
        color: Theme.dim
        size: -1
      }
    }
  }
}
