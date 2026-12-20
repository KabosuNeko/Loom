import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../lib/dwm.js" as Parse
import "../lib/rank.js" as Rank
import "../lib/calc.js" as Calc
import "../lib/link.js" as Link
import qs.components
import qs.services

// One searchable list for apps (and Loom's tools, and a calculator), open windows, files, clipboard history,
// ~/Projects, tmux sessions and keybinds: type to filter, Up/Down to pick, Enter to run
PanelWindow {
  id: win

  readonly property string mode: Panels.picker
  onModeChanged: { search.text = ""; list.currentIndex = 0; fetch() }
  // lines from the mode's command (keybinds, repos, tmux, windows, files)
  property var lines: []
  // the terminal chosen in Settings > Apps
  readonly property string term: Quickshell.env("HOME") + "/.local/bin/loom-term"
  property bool anpan: false
  Process { running: true; command: ["sh", "-c", "command -v anpan"]; onExited: code => win.anpan = code === 0 }
  readonly property var grab: what => () => Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/loom-grab"].concat(what))
  // run from the apps list, ranked by use like the apps
  readonly property var tools: [
    { name: "Copy text from screen", sub: "Pick a region: its text goes to the clipboard (OCR)", glyph: "󰊄", key: "loom:text", run: grab(["text"]) },
    { name: "Scan QR code", sub: "Pick a region with a QR code: its text goes to the clipboard", glyph: "󰐲", key: "loom:qr", run: grab(["qr"]) },
    { name: "Show clipboard as QR code", sub: "For a phone to scan", glyph: "󰐳", key: "loom:qrshow",
      run: () => Panels.qr = { title: "Clipboard", text: Quickshell.clipboardText, hint: "Scan with a phone camera to open or copy it there" } },
    // the key stays loom:video: it holds the entry's use count
    { name: "Download from clipboard link", sub: "Video, audio, magnet or .torrent in anpan (yt-dlp when anpan is missing), like Super+Shift+Y",
      glyph: "󰕧", key: "loom:video", run: grab(["link"]) },
    // anpan offers audio in its own quality list: this one is for a machine without it
    { name: "Download audio from clipboard link", sub: "yt-dlp, as mp3, into ~/Downloads", glyph: "󰎆", key: "loom:audio", run: grab(["audio"]) },
    { name: "Send files", sub: "To another computer with croc; Shift+Enter in Files sends the file picked there", glyph: "󰒖", key: "loom:send", run: grab(["send"]) }
  ].concat([100, 90, 80, 70, 60].map(n => ({ name: "Window opacity " + n + "%", sub: "Every window of the focused app (Settings > Windows)",
    glyph: "󰂵", key: "loom:opacity" + n, run: () => Session.setFocusedOpacity(n) })))

  readonly property var all: {
    if (mode === "apps")
      return DesktopEntries.applications.values.filter(a => !a.noDisplay)
        .sort((a, b) => a.name.localeCompare(b.name))
        .map(a => ({ name: a.name, sub: a.comment || a.genericName, keywords: a.keywords.join(" "), icon: a.icon, key: a.id,
          // execute() ignores Terminal=true: a TUI app (anpan, futon) would start with no terminal and quit
          run: () => a.runInTerminal ? Quickshell.execDetached([win.term].concat(a.command)) : a.execute() })).concat(tools.filter(t => !(t.key === "loom:audio" && win.anpan)))
    if (mode === "clipboard")
      return Clipboard.history.map(h => ({ name: h.image ? "Image" : h.text.split("\n")[0], image: h.image, glyph: "󰅍",
        detail: h.image ? "Copied at " + Qt.formatTime(new Date(h.at), "hh:mm") : "", run: () => Clipboard.copy(h), remove: () => Clipboard.remove(h) }))
    if (mode === "keybinds")
      return Parse.parseKeys(lines.join("\n")).map(k => ({ name: k.keys, detail: k.action, glyph: "󰌌", run: () => {} }))
    if (mode === "repos")
      return lines.map(n => ({ name: n, glyph: "󰉋", run: () => Quickshell.execDetached(
        [win.term, "tmux", "new-session", "-As", n, "-c", Quickshell.env("HOME") + "/Projects/" + n]) }))
    if (mode === "windows")
      // most recently focused first: the one before the current is second, where Alt+Tab starts
      return Parse.parseWindows(lines.join("\n")).sort((a, b) => recent(a.id) - recent(b.id)).map(w => ({ name: w.title || w.cls, detail: (w.tag >= 0 ? (w.tag + 1) + "  " : "") + w.cls,
        icon: DesktopEntries.heuristicLookup(w.cls)?.icon ?? "", run: () => Dwm.activate(w.id), close: () => Dwm.close(w.id) }))
    if (mode === "tmux")
      // reuse a tmux client already open in kitty, else open one
      return lines.map(n => ({ name: n, glyph: "", run: () => Quickshell.execDetached(["sh", "-c",
        'c=$(tmux list-clients -F "#{client_tty} #{client_termname}" 2>/dev/null | awk \'$2 ~ /kitty/ { print $1; exit }\'); '
        + 'if [ -n "$c" ]; then tmux switch-client -c "$c" -t "$1"; else exec "$2" tmux attach -t "$1"; fi', "sh", n, win.term]) }))
    if (mode === "files")
      return lines.map(f => ({ name: f.slice(f.lastIndexOf("/") + 1), detail: f.slice(0, f.lastIndexOf("/")).replace(Quickshell.env("HOME"), "~"),
        glyph: "󰈔", run: () => Quickshell.execDetached(["xdg-open", f]), send: grab(["send", f]) }))
    return []
  }
  property string hoveredMode: ""
  function recent(id) { const i = Dwm.recent.indexOf(id); return i < 0 ? 1e9 : i }
  readonly property var modes: [
    { id: "apps", glyph: "󰀻", name: "Apps" }, { id: "windows", glyph: "󰖯", name: "Windows" },
    { id: "files", glyph: "󰈔", name: "Files" }, { id: "clipboard", glyph: "󰅍", name: "Clipboard" },
    { id: "repos", glyph: "󰉋", name: "Repos" }, { id: "tmux", glyph: "", name: "Tmux" },
    { id: "keybinds", glyph: "󰌌", name: "Keys" }
  ]
  // "12*7" in the apps list: the answer first, Enter copies it
  readonly property var answer: mode === "apps" && Calc.looksLikeMath(search.text) ? Calc.calc(search.text) : null
  // a typed or pasted link: open it, or download it like Super+Shift+Y
  readonly property string link: mode === "apps" ? Link.link(search.text) : ""
  readonly property var linkItems: link === "" ? [] : (link.startsWith("magnet:") ? [] : [
    { name: "Open in browser", sub: link, glyph: "󰖟", run: () => Quickshell.execDetached(["xdg-open", link]) }
  ]).concat([{ name: "Download with anpan", sub: link + (anpan ? "" : "   (yt-dlp: anpan is not installed)"), glyph: "󰇚", run: grab(["link", link]) }])
  // "?words" searches the web, nothing else listed; text that matches nothing offers it too
  readonly property bool asked: mode === "apps" && search.text.startsWith("?")
  readonly property string query: (asked ? search.text.slice(1) : search.text).trim()
  // files come from plocate already matched: ranking them again by name would drop matches on the folder
  readonly property var ranked: asked ? [] : mode === "files" ? all : Rank.rank(all, search.text, Settings.s.appUses)
  readonly property var webItems: mode === "apps" && answer === null && link === "" && query !== "" && ranked.length === 0
    ? [{ name: "Search the web for \"" + query + "\"", sub: Settings.s.searchUrl === "" ? "Firefox's search engine" : Settings.s.searchUrl.split("/")[2], glyph: "󰖟",
         run: () => Quickshell.execDetached(Settings.s.searchUrl === "" ? ["firefox", "--search", query]
                                            : ["xdg-open", Settings.s.searchUrl.replace("%s", encodeURIComponent(query))]) }] : []
  readonly property var items: (answer === null ? [] : [{ name: "= " + Calc.show(answer), sub: "Enter copies it", glyph: "󰃬",
    run: () => Quickshell.clipboardText = Calc.show(answer) }]).concat(linkItems, ranked, webItems)
  readonly property string empty: ({ clipboard: Settings.s.clipboardHistory ? "Clipboard history is empty" : "Clipboard history is off (Settings > Panels)", repos: "No folders in ~/Projects",
                                     tmux: "No tmux sessions", files: search.text.trim().length < 2 ? "Type a file name" : "Nothing found" })[mode] ?? "Nothing found"

  // Alt+Tab: the n-th most recent window, Alt's release picks it
  function syncAltTab() {
    if (Panels.altTab !== 0 && items.length > 0) list.currentIndex = ((Panels.altTab % items.length) + items.length) % items.length
  }
  onItemsChanged: syncAltTab()
  Connections { target: Dwm; function onClosed() { if (win.mode === "windows") win.runList("windows", win.listCommand("windows")) } }
  Connections { target: Panels; function onAltTabChanged() { win.syncAltTab() } }

  function step(d) {
    const i = modes.findIndex(m => m.id === mode)
    // switch in place: reopening the window would replay its entrance on every Tab
    Panels.picker = modes[(i + d + modes.length) % modes.length].id
  }
  function clearClipboard() {
    Clipboard.wipe()
    Quickshell.execDetached(["notify-send", "-a", "Loom", "-i", "edit-clear", "Clipboard history cleared"])
  }
  function pick(item) {
    Panels.picker = ""
    if (item.key) Settings.s.appUses = Object.assign({}, Settings.s.appUses, { [item.key]: Rank.touch(Settings.s.appUses[item.key], Date.now() / 1000) })
    item.run()
  }

  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: true

  // run per mode, not bound to it: switching between two listed modes must run the new one's command
  Component.onCompleted: fetch()
  function fetch() {
    lines = []
    if (["keybinds", "repos", "tmux", "windows"].includes(mode)) runList(mode, listCommand(mode))
    if (mode === "files") indexer.running = true
  }
  // files: the system's locate database leaves out a btrfs /home (PRUNE_BIND_MOUNTS), so ~ gets its own,
  // rebuilt when older than 10 minutes as the mode opens (about 3 s), then searched as the text changes
  readonly property string homeDb: Quickshell.env("HOME") + "/.cache/loom/home.db"
  Process {
    id: indexer
    command: ["sh", "-c", '[ -n "$(find "$1" -mmin -10 2>/dev/null)" ] && exit 0; mkdir -p "${1%/*}"; '
      + 'updatedb -l no -U "$HOME" -o "$1" -n ".git .cache node_modules"', "sh", win.homeDb]
    onExited: if (search.text.trim().length >= 2) locate.restart()
  }
  Timer {
    id: locate
    interval: 150
    onTriggered: {
      win.lines = []
      if (win.mode === "files" && search.text.trim().length >= 2)
        win.runList("files", ["sh", "-c", 'plocate -d "$2" -i -l 2000 -- "$1" | grep -vF "/." | head -n 200', "sh", search.text.trim(), win.homeDb])
    }
  }
  // a function of the mode, not a binding: onModeChanged can run before a binding on the mode has caught up
  function listCommand(mode) {
    return mode === "keybinds"
      ? ["sh", "-c", 'cat "$(readlink -f "$HOME/.config/loom-shell")/../../../Suckless/dwm/config.h"']
      : mode === "repos"
        ? ["sh", "-c", 'for d in "$HOME"/Projects/*/; do [ -d "$d" ] && basename "$d"; done']
        : mode === "windows"
          // dwm's _NET_CLIENT_LIST, each with its tag (_NET_WM_DESKTOP), class and title: one xprop a window
          ? ["sh", "-c", 'for w in $(xprop -root _NET_CLIENT_LIST | grep -oE "0x[0-9a-f]+"); do echo "=$w"; '
             + 'xprop -id "$w" _NET_WM_DESKTOP WM_CLASS _NET_WM_NAME WM_NAME; done | awk "$1"', "sh",
             'function out() { if (w != "") printf "%s\\t%s\\t%s\\t%s\\n", w, d, c, t } '
             + '/^=0x/ { out(); w = substr($0, 2); d = c = t = ""; next } '
             + '/^_NET_WM_DESKTOP.*= [0-9]+$/ { d = $NF } '
             + '/^WM_CLASS.*", "/ { c = $0; sub(/.*, "/, "", c); sub(/"$/, "", c) } '
             + '/^(_NET_WM_NAME|WM_NAME)\\(.*= "/ && t == "" { t = $0; sub(/^[^=]*= "/, "", t); sub(/"$/, "", t) } '
             + 'END { out() }']
          : ["tmux", "list-sessions", "-F", "#S"]
  }
  // each run's output starts with its mode: a run cut short by a mode switch can still finish after the next one
  // starts, and its lines must not land in the new list
  function runList(mode, cmd) { lister.exec(["sh", "-c", 'printf "#%s\\n" "$0"; exec "$@"', mode].concat(cmd)) }
  Process {
    id: lister
    stdout: StdioCollector {
      onStreamFinished: {
        const l = text.split("\n")
        if (l[0] !== "#" + win.mode) return
        const at = list.currentIndex
        win.lines = l.slice(1).filter(x => x !== "")
        // after Ctrl+W the list is read again: stay at the same place in it
        if (win.mode === "windows" && Panels.altTab === 0) list.currentIndex = Math.max(0, Math.min(at, win.items.length - 1))
      }
    }
  }

  MouseArea { anchors.fill: parent; onClicked: Panels.picker = "" }

  // the search field takes the bar's centre (the bar fades its own out), the list drops under the bar
  Rectangle {
    id: field
    transform: Appear { target: field }
    x: Math.round((parent.width - width) / 2)
    y: Math.round((Theme.barHeight - height) / 2)
    // one width for every mode: a mode switch must not make the panel jump
    width: Settings.s.launcherWidth
    height: Theme.pillHeight
    color: Theme.panel
    radius: Theme.radius
    border.color: Theme.edge

    MouseArea { anchors.fill: parent }

    RowLayout {
      anchors { fill: parent; leftMargin: 4; rightMargin: 10 }
      spacing: 2

      Repeater {
        model: win.modes
        Rectangle {
          id: tab
          required property var modelData
          readonly property bool current: modelData.id === win.mode
          implicitWidth: field.height - 6
          implicitHeight: field.height - 6
          radius: Theme.radius
          color: current ? Theme.accent : tabHover.hovered ? Theme.surface2 : "transparent"
          T { anchors.centerIn: parent; text: tab.modelData.glyph; color: tab.current ? Theme.bg : Theme.dim }
          HoverHandler {
            id: tabHover
            cursorShape: Qt.PointingHandCursor
            // the glyphs alone do not say which mode is which: the hovered one names itself where the count is
            onHoveredChanged: win.hoveredMode = hovered ? tab.modelData.name : win.hoveredMode === tab.modelData.name ? "" : win.hoveredMode
          }
          TapHandler { onTapped: Panels.picker = tab.modelData.id }
        }
      }
      Rectangle { implicitWidth: 1; implicitHeight: field.height - 12; Layout.leftMargin: 6; Layout.rightMargin: 8; color: Theme.surface2 }

      TextInput {
        id: search
        Layout.fillWidth: true
        Layout.fillHeight: true
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        focus: true
        onTextChanged: { list.currentIndex = 0; if (win.mode === "files") locate.restart() }
        Keys.onEscapePressed: Panels.picker = ""
        Keys.onUpPressed: list.decrementCurrentIndex()
        Keys.onDownPressed: list.incrementCurrentIndex()
        Keys.onPressed: e => {
          const it = win.items[list.currentIndex]
          if (e.key === Qt.Key_W && e.modifiers & Qt.ControlModifier) it?.close?.()
          // the history in view, so it is not wiped by a stray key
          else if (e.key === Qt.Key_Delete && e.modifiers & Qt.ControlModifier && win.mode === "clipboard") win.clearClipboard()
          else if (e.key === Qt.Key_Delete && e.modifiers & Qt.ShiftModifier) it?.remove?.()
          else return
          e.accepted = true
        }
        // Shift+Enter on a file sends it with croc
        Keys.onReturnPressed: e => {
          const it = win.items[list.currentIndex]
          if (!it) return
          if ((e.modifiers & Qt.ShiftModifier) && it.send) { Panels.picker = ""; it.send() }
          else win.pick(it)
        }
        Keys.onEnterPressed: if (win.items.length > 0) win.pick(win.items[list.currentIndex])
        Keys.onReleased: e => { if (Panels.altTab !== 0 && e.key === Qt.Key_Alt && win.items.length > 0) win.pick(win.items[list.currentIndex]) }
        Keys.onTabPressed: win.step(1)
        Keys.onBacktabPressed: win.step(-1)

        T {
          anchors.verticalCenter: parent.verticalCenter
          width: parent.width
          visible: search.text === ""
          text: ({ apps: "Launch an app, 12*7, ?search the web", windows: "Switch window", clipboard: "Copy from history, then paste it yourself",
                   files: "Find a file in ~", repos: "Open a project", tmux: "Attach a session", keybinds: "Find a key" })[win.mode] ?? ""
          color: Theme.dim
        }
      }
      T { text: win.hoveredMode || win.items.length + "/" + win.all.length; color: Theme.dim; size: -1 }
    }
  }

  Rectangle {
    id: panel
    transform: Appear { target: panel }
    x: field.x
    y: Theme.barHeight + 6
    width: field.width
    // as tall as its rows, up to 9 of them, easing to a new count of rows
    height: Math.min(9 * 42, Math.max(40, list.contentHeight)) + keys.height + 28
    Behavior on height { enabled: !Settings.s.reduceMotion; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    color: Theme.panel
    radius: Theme.radius
    border.color: Theme.edge

    MouseArea { anchors.fill: parent }

    T {
      anchors.centerIn: list
      visible: win.items.length === 0
      text: win.empty
      color: Theme.dim
    }

    ListView {
      id: list
      anchors { left: parent.left; right: parent.right; top: parent.top; bottom: keys.top; margins: 8; bottomMargin: 8 }
      clip: true
      spacing: 2
      model: win.items
      highlightMoveDuration: 0

      delegate: Rectangle {
        id: row
        required property var modelData
        readonly property bool current: ListView.isCurrentItem
        readonly property string second: row.modelData.detail ?? row.modelData.sub ?? ""
        width: ListView.view.width
        height: 40
        radius: Theme.radius
        color: current ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.22) : hover.hovered ? Theme.surface : "transparent"
        border.color: current ? Theme.accent : "transparent"

        Item {
          id: lead
          anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
          width: row.modelData.image ? 56 : 22
          height: row.modelData.image ? 34 : 22
          // an icon the theme lacks falls back to a glyph, not a missing-image checkerboard
          readonly property string iconSource: row.modelData.icon && Settings.s.launcherIcons ? Quickshell.iconPath(row.modelData.icon, true) : ""
          IconImage { implicitSize: lead.width; visible: lead.iconSource !== ""; source: lead.iconSource }
          Image {
            anchors.fill: parent
            source: row.modelData.image ? "file://" + row.modelData.image : ""
            sourceSize.height: 68
            fillMode: Image.PreserveAspectFit
            asynchronous: true
          }
          T {
            anchors.centerIn: parent
            visible: lead.iconSource === "" && !row.modelData.image
            text: row.modelData.glyph ?? "󰣆"
            size: 2
            color: row.current ? Theme.accent : Theme.dim
          }
        }
        Column {
          anchors { left: lead.right; leftMargin: 12; right: trash.visible ? trash.left : parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
          T { width: parent.width; text: row.modelData.name; font.bold: row.current }
          T { width: parent.width; visible: row.second !== ""; text: row.second; color: Theme.dim; size: -3 }
        }
        HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: win.pick(row.modelData) }
        // an entry that can go (clipboard history): on the row under the pointer or picked
        T {
          id: trash
          anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
          visible: row.modelData.remove !== undefined && (hover.hovered || row.current)
          text: "󰆴"
          color: trashArea.containsMouse ? Theme.danger : Theme.dim
          // a MouseArea, not a TapHandler: it keeps the click from the row, which would copy and close
          MouseArea { id: trashArea; anchors { fill: parent; margins: -8 } hoverEnabled: true; onClicked: row.modelData.remove() }
        }
      }
    }

    T {
      anchors { bottom: parent.bottom; left: parent.left; margins: 10 }
      visible: win.mode === "clipboard" && Clipboard.history.length > 0
      text: "󰆴 Clear all (^⌦)"
      color: clearHover.hovered ? Theme.danger : Theme.dim
      size: -2
      HoverHandler { id: clearHover; cursorShape: Qt.PointingHandCursor }
      TapHandler { onTapped: win.clearClipboard() }
    }
    T {
      id: keys
      anchors { bottom: parent.bottom; right: parent.right; margins: 10 }
      text: ({ files: "⇧↵ send   ↵ open", windows: "^W close window   ↵ go to", clipboard: "⇧⌦ remove   ↵ copy", keybinds: "" }[win.mode] ?? "↵ open") + "   ⇥ mode   ↑↓ move   esc close"
      color: Theme.dim
      size: -2
    }
  }
}
