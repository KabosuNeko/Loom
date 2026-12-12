pragma Singleton
import QtQuick
import Quickshell

// Which panel is open; the bar, the IPC and the panels all go through here
Singleton {
  property bool ccOpen: false
  property string ccPage: "home"
  // "" or the picker mode: apps, clipboard, keybinds, repos, tmux
  property string picker: ""
  property bool colorPicker: false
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
