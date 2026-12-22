pragma Singleton
import QtQuick
import Quickshell

// Which panel is open; the bar, the IPC and the panels all go through here
Singleton {
  property bool ccOpen: false
  property string ccPage: "home"
  // "" or the picker mode
  property string picker: ""
  readonly property var pickerModes: [
    { id: "apps", glyph: "󰀻", name: "Apps" }, { id: "windows", glyph: "󰖯", name: "Windows" },
    { id: "files", glyph: "󰈔", name: "Files" }, { id: "clipboard", glyph: "󰅍", name: "Clipboard" },
    { id: "repos", glyph: "󰉋", name: "Repos" }, { id: "tmux", glyph: "", name: "Tmux" },
    { id: "keybinds", glyph: "󰌌", name: "Keys" }
  ]
  // non-zero while the window list was opened by Alt+Tab: how far it has moved (Shift+Alt+Tab goes back)
  property int altTab: 0
  onPickerChanged: if (picker !== "windows") altTab = 0
  property bool colorPicker: false
  // { title, text, hint } shown as a QR code, or null
  property var qr: null
  property bool wallpaperOpen: false
  // x of the bar's layout icon while its popup is open, else -1
  property real layoutAt: -1
  property bool settingsOpen: false
  property string settingsPage: "appearance"

  function openSettings(page) {
    if (page) settingsPage = page
    ccOpen = false
    settingsOpen = true
  }

  // same mode closes; another mode closes first so it gets a fresh window and list
  function openPicker(mode) {
    const was = picker
    picker = ""
    if (was !== mode) Qt.callLater(() => picker = mode)
  }

  function toggle(page) {
    if (ccOpen && (page === undefined || page === ccPage)) { ccOpen = false; return }
    if (page !== undefined) ccPage = page
    ccOpen = true
  }
}
