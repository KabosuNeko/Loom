import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../lib/dwm.js" as Parse
import "../lib/rank.js" as Rank
import qs.components
import qs.services

// One searchable list for apps, clipboard history, keybinds, open windows, ~/Projects and tmux sessions:
// type to filter, Up/Down to pick, Enter to run
PanelWindow {
  id: win

  readonly property string mode: Panels.picker
  onModeChanged: { search.text = ""; lines = []; list.currentIndex = 0 }
  // lines from the mode's command (keybinds, repos, tmux)
  property var lines: []

  readonly property var all: {
    if (mode === "apps")
      return DesktopEntries.applications.values.filter(a => !a.noDisplay)
        .sort((a, b) => a.name.localeCompare(b.name))
        .map(a => ({ name: a.name, sub: a.comment || a.genericName, icon: a.icon, key: a.id, run: () => a.execute() }))
    if (mode === "clipboard")
      return Clipboard.history.map(h => ({ name: h.text.split("\n")[0], glyph: "󰅍", run: () => Quickshell.clipboardText = h.text }))
    if (mode === "keybinds")
      return Parse.parseKeys(lines.join("\n")).map(k => ({ name: k.keys, detail: k.action, glyph: "󰌌", run: () => {} }))
    if (mode === "repos")
      return lines.map(n => ({ name: n, glyph: "󰉋", run: () => Quickshell.execDetached(
        ["kitty", "-1", "tmux", "new-session", "-As", n, "-c", Quickshell.env("HOME") + "/Projects/" + n]) }))
    if (mode === "windows")
      return Parse.parseWindows(lines.join("\n")).map(w => ({ name: w.title || w.cls, detail: (w.tag >= 0 ? (w.tag + 1) + "  " : "") + w.cls,
        icon: DesktopEntries.heuristicLookup(w.cls)?.icon ?? "", run: () => Dwm.activate(w.id) }))
    if (mode === "tmux")
      // reuse a tmux client already open in kitty, else open one
      return lines.map(n => ({ name: n, glyph: "", run: () => Quickshell.execDetached(["sh", "-c",
        'c=$(tmux list-clients -F "#{client_tty} #{client_termname}" 2>/dev/null | awk \'$2 ~ /kitty/ { print $1; exit }\'); '
        + 'if [ -n "$c" ]; then tmux switch-client -c "$c" -t "$1"; else exec kitty -1 tmux attach -t "$1"; fi', "sh", n]) }))
    return []
  }
  readonly property var modes: [
    { id: "apps", glyph: "󰀻", name: "Apps" }, { id: "windows", glyph: "󰖯", name: "Windows" },
    { id: "clipboard", glyph: "󰅍", name: "Clipboard" }, { id: "repos", glyph: "󰉋", name: "Repos" },
    { id: "tmux", glyph: "", name: "Tmux" }, { id: "keybinds", glyph: "󰌌", name: "Keys" }
  ]
  readonly property var items: Rank.rank(all, search.text, Settings.s.appUses)
  readonly property string empty: ({ clipboard: Settings.s.clipboardHistory ? "Clipboard history is empty" : "Clipboard history is off (Settings > System)", repos: "No folders in ~/Projects",
                                     tmux: "No tmux sessions" })[mode] ?? "Nothing found"

  function step(d) {
    const i = modes.findIndex(m => m.id === mode)
    // switch in place: reopening the window would replay its entrance on every Tab
    Panels.picker = modes[(i + d + modes.length) % modes.length].id
  }
  function pick(item) {
    Panels.picker = ""
    if (item.key) Settings.s.appUses = Object.assign({}, Settings.s.appUses, { [item.key]: (Settings.s.appUses[item.key] ?? 0) + 1 })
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

  // wallpaper on the left, a prompt-style header and list on the right
  Rectangle {
    id: panel
    transform: Appear { target: panel }
    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - height) / 2)
    width: win.mode === "keybinds" ? 1000 : 860
    height: 400
    color: Theme.panel
    radius: Theme.radius
    border.color: Theme.edge

    MouseArea { anchors.fill: parent }

    ClippingRectangle {
      id: art
      anchors { top: parent.top; bottom: parent.bottom; left: parent.left; margins: 10 }
      width: 280
      radius: Theme.radius
      color: Theme.surface
      Image {
        anchors.fill: parent
        source: Wallpaper.current === "" ? "" : "file://" + Wallpaper.current
        sourceSize: Qt.size(560, 760)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
      }
    }

    Item {
      anchors { top: parent.top; bottom: parent.bottom; left: art.right; right: parent.right; margins: 14 }

      // user, modes and count in one row that never outgrows the panel: only the current mode shows its name
      RowLayout {
        id: header
        width: parent.width
        spacing: 6

        Rectangle {
          implicitWidth: who.implicitWidth + 14
          implicitHeight: 22
          radius: 3
          color: Theme.accent
          T { id: who; anchors.centerIn: parent; text: "󰣇 " + Quickshell.env("USER"); color: Theme.bg; font.bold: true }
        }
        Repeater {
          model: win.modes
          Rectangle {
            id: tab
            required property var modelData
            readonly property bool current: modelData.id === win.mode
            implicitWidth: tabText.implicitWidth + 14
            implicitHeight: 22
            radius: 3
            color: current ? Theme.surface2 : tabHover.hovered ? Theme.surface : "transparent"
            T {
              id: tabText
              anchors.centerIn: parent
              text: tab.current ? tab.modelData.glyph + " " + tab.modelData.name : tab.modelData.glyph
              color: tab.current ? Theme.accent : tabHover.hovered ? Theme.fg : Theme.dim
              font.bold: tab.current
            }
            HoverHandler { id: tabHover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: if (!tab.current) Panels.openPicker(tab.modelData.id) }
          }
        }
        Item { Layout.fillWidth: true }
        T { text: win.items.length + "/" + win.all.length; color: Theme.dim; size: -1 }
      }

      Item {
        id: field
        anchors { top: header.bottom; topMargin: 6; left: parent.left; right: parent.right }
        height: 26

        T { id: prompt; anchors.verticalCenter: parent.verticalCenter; text: "└─❯"; color: Theme.accent; font.bold: true }

        TextInput {
          id: search
          anchors { left: prompt.right; leftMargin: 8; right: parent.right; top: parent.top; bottom: parent.bottom }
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
          Keys.onTabPressed: win.step(1)
          Keys.onBacktabPressed: win.step(-1)

          T {
            anchors.verticalCenter: parent.verticalCenter
            visible: search.text === ""
            text: ({ apps: "launch application…", windows: "switch window…", clipboard: "paste from history…",
                     repos: "open project…", tmux: "attach session…", keybinds: "find a key…" })[win.mode] ?? ""
            color: Theme.dim
          }
        }
      }

      Rectangle {
        anchors { top: field.bottom; topMargin: 8; bottom: keys.top; bottomMargin: 8; left: parent.left; right: parent.right }
        color: Theme.card
        radius: Theme.radius
        border.color: Theme.surface2

        T {
          anchors.centerIn: parent
          visible: win.items.length === 0
          text: win.empty
          color: Theme.dim
        }

        ListView {
          id: list
          anchors { fill: parent; margins: 6 }
          clip: true
          model: win.items
          highlightMoveDuration: 0

          delegate: Rectangle {
            id: row
            required property var modelData
            readonly property bool current: ListView.isCurrentItem
            width: ListView.view.width
            height: 28
            radius: 3
            color: current ? Theme.surface : hover.hovered ? Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.5) : "transparent"

            Rectangle { visible: row.current; width: 2; height: parent.height; color: Theme.accent }

            Item {
              id: lead
              anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
              width: 18
              height: 18
              // an icon the theme lacks falls back to a glyph, not a missing-image checkerboard
              readonly property string iconSource: row.modelData.icon ? Quickshell.iconPath(row.modelData.icon, true) : ""
              IconImage { anchors.fill: parent; visible: lead.iconSource !== ""; source: lead.iconSource }
              T {
                anchors.centerIn: parent
                visible: lead.iconSource === ""
                text: row.modelData.glyph ?? "󰣆"
                color: row.current ? Theme.accent : Theme.dim
              }
            }
            T {
              id: name
              anchors { left: lead.right; leftMargin: 10; verticalCenter: parent.verticalCenter }
              width: row.modelData.detail === undefined ? Math.min(implicitWidth, parent.width - 60) : 220
              text: row.modelData.name
              font.bold: row.current
            }
            T {
              anchors { left: name.right; leftMargin: 12; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
              text: row.modelData.detail ?? row.modelData.sub ?? ""
              color: Theme.dim
              size: -1
            }
            HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: win.pick(row.modelData) }
          }
        }
      }

      T {
        id: keys
        anchors { bottom: parent.bottom; right: parent.right }
        text: "↵ open   ⇥ mode   ↑↓ move   esc close"
        color: Theme.dim
        size: -2
      }
    }
  }
}
