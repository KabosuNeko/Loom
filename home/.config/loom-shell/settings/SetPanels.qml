import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

// The launcher (and its clipboard history) and the control center's Home toggles
ColumnLayout {
  spacing: 10

  T { text: "Launcher"; font.bold: true; color: Theme.accent; size: 1 }
  Setting {
    label: "Opens on"
    hint: "The mode Super+D and the three-finger gesture start in"
    Select {
      options: [{ value: "apps", label: "Apps" }, { value: "windows", label: "Windows" }, { value: "files", label: "Files" },
                { value: "clipboard", label: "Clipboard" }, { value: "emoji", label: "Emoji" }, { value: "repos", label: "Repos" },
                { value: "tmux", label: "Tmux" }, { value: "keybinds", label: "Keys" }]
      current: Settings.s.launcherMode
      onPicked: v => Settings.s.launcherMode = v
    }
  }
  Setting {
    label: "Width"
    Range { value: Settings.s.launcherWidth; from: 600; to: 1200; step: 20; suffix: " px"; onMoved: v => Settings.s.launcherWidth = v }
  }
  Setting {
    label: "App icons"
    hint: "Off: a glyph for every entry"
    Toggle { checked: Settings.s.launcherIcons; onToggled: c => Settings.s.launcherIcons = c }
  }
  Setting {
    label: "Web search"
    hint: "What ?words search; a page of your own: its address with %s for the words"
    ColumnLayout {
      spacing: 6
      Select {
        readonly property var engines: [{ value: "", label: "Firefox's engine" },
          { value: "https://duckduckgo.com/?q=%s", label: "DuckDuckGo" }, { value: "https://www.google.com/search?q=%s", label: "Google" },
          { value: "https://search.brave.com/search?q=%s", label: "Brave" }, { value: "https://www.startpage.com/do/search?q=%s", label: "Startpage" }]
        options: engines.some(e => e.value === Settings.s.searchUrl) ? engines : engines.concat([{ value: Settings.s.searchUrl, label: "Your own" }])
        current: Settings.s.searchUrl
        onPicked: v => Settings.s.searchUrl = v
      }
      Field {
        placeholder: "https://example.org/search?q=%s"
        onAccepted: t => { if (/^https?:\/\/\S+$/.test(t.trim()) && t.includes("%s")) Settings.s.searchUrl = t.trim() }
      }
    }
  }

  T { text: "Clipboard"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
  Setting {
    label: "Keep clipboard history"
    hint: "Copied text for Super+Shift+V, in memory only; passwords you copy land here too"
    Toggle { checked: Settings.s.clipboardHistory; onToggled: c => Settings.s.clipboardHistory = c }
  }
  Setting {
    label: "Forget after"
    hint: "0 keeps entries until the shell restarts"
    Range { value: Settings.s.clipboardForgetMinutes; from: 0; to: 120; step: 5; suffix: " min"; onMoved: v => Settings.s.clipboardForgetMinutes = v }
  }
  Setting {
    label: "History"
    hint: Clipboard.history.length + " entries"
    Button { text: "Clear"; enabled: Clipboard.history.length > 0; onClicked: Clipboard.wipe() }
  }

  T { text: "Control center"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
  T { Layout.fillWidth: true; text: "The toggles on its Home page, in this order"; color: Theme.dim; size: -2 }
  Repeater {
    id: tiles
    readonly property var all: [{ id: "wifi", name: "Wi-Fi" }, { id: "bluetooth", name: "Bluetooth" }, { id: "screenshot", name: "Screenshot" },
      { id: "night", name: "Night light" }, { id: "silent", name: "Silent" }, { id: "boost", name: "Boost" },
      { id: "awake", name: "Keep awake" }, { id: "record", name: "Record screen" }, { id: "mute", name: "Mute" }]
    // the shown ones in their order, then the rest
    model: Settings.s.homeTiles.map(id => all.find(t => t.id === id)).filter(t => t)
      .concat(all.filter(t => !Settings.s.homeTiles.includes(t.id)))
    Setting {
      id: tileRow
      required property var modelData
      readonly property var order: Settings.s.homeTiles
      readonly property int at: order.indexOf(modelData.id)
      function move(d) {
        const o = order.slice()
        o.splice(at, 1)
        o.splice(at + d, 0, modelData.id)
        Settings.s.homeTiles = o
      }
      label: modelData.name
      Row {
        spacing: 6
        IconButton { icon: "󰁝"; enabled: tileRow.at > 0; opacity: enabled ? 1 : 0.3; onClicked: tileRow.move(-1) }
        IconButton { icon: "󰁅"; enabled: tileRow.at >= 0 && tileRow.at < tileRow.order.length - 1; opacity: enabled ? 1 : 0.3; onClicked: tileRow.move(1) }
        Toggle {
          anchors.verticalCenter: parent.verticalCenter
          checked: tileRow.at >= 0
          onToggled: c => Settings.s.homeTiles = c ? tileRow.order.concat([tileRow.modelData.id]) : tileRow.order.filter(id => id !== tileRow.modelData.id)
        }
      }
    }
  }
}
