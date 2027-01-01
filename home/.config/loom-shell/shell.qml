//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
// tray menus (right click) are platform menus: they need a QApplication;
// the "reloaded" popup refuses every IPC call, so every shortcut, for as long as the pointer rests on it
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import "lib/battery.js" as Battery
import qs.bar
import qs.components
import qs.services
import qs.windows

ShellRoot {
  id: root

  // the clipboard history has to listen from startup, not from the first Mod+Shift+V
  readonly property var clipboard: Clipboard
  // the tray from startup, while the bar hides it: an app (Electron, Qt) looks for a tray once, as it starts
  readonly property var tray: SystemTray.items
  // the night light comes on at login
  readonly property var nightLight: NightLight
  // Settings applied to X at startup (keyboard, pointer, displays, dwm layout, picom), the wallpaper painted
  readonly property var session: Session
  readonly property var wallpaper: Wallpaper

  // warn once per discharge at the low and then the critical level (Settings > Power); plugging in re-arms both
  property int batteryWarnedAt: 101
  readonly property var battery: UPower.displayDevice
  function checkBattery(): void {
    if (!battery?.isLaptopBattery) return
    if (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.FullyCharged) { batteryWarnedAt = 101; return }
    const level = Math.round(battery.percentage * 100)
    const s = Settings.s
    const mark = Battery.warningMark(level, batteryWarnedAt, s.batteryLow, s.batteryCritical)
    if (mark === 0) return
    batteryWarnedAt = mark
    const critical = mark === s.batteryCritical
    const act = critical && s.batteryAction !== "none"
    Quickshell.execDetached(["notify-send", "-u", critical ? "critical" : "normal", "-i", critical ? "battery-caution" : "battery-low",
                             critical ? "Battery critical" : "Battery low",
                             level + "% left. " + (act ? (s.batteryAction === "suspend" ? "Suspending" : "Shutting down") + " in a minute." : "Plug in the charger.")])
    if (act) batteryAct.restart()
  }
  // a minute to plug in before the critical-battery action
  Timer {
    id: batteryAct
    interval: 60000
    onTriggered: {
      if (root.battery?.state !== UPowerDeviceState.Discharging) return
      Quickshell.execDetached(["systemctl", Settings.s.batteryAction])
      // woken without a charger: warn and act again
      root.batteryWarnedAt = 101
    }
  }
  Connections {
    target: root.battery
    function onPercentageChanged(): void { root.checkBattery() }
    function onStateChanged(): void { root.checkBattery() }
    function onIsLaptopBatteryChanged(): void { root.checkBattery() }
  }

  readonly property var focusedScreen: Quickshell.screens.find(s => Dwm.monitorAt(s)?.focused) ?? Quickshell.screens[0]

  Variants {
    model: Quickshell.screens
    Bar {}
  }

  PanelLoader {
    open: Panels.ccOpen
    ControlCenter { screen: root.focusedScreen }
  }

  PanelLoader {
    open: Panels.wallpaperOpen
    WallpaperPicker { screen: root.focusedScreen }
  }

  PanelLoader {
    open: Panels.layoutAt >= 0
    LayoutPopup { screen: root.focusedScreen }
  }

  // the launcher closes at once: it usually closes by starting an app, and a new mode wants a fresh window
  LazyLoader {
    active: Panels.picker !== ""
    Picker { screen: root.focusedScreen }
  }

  LazyLoader {
    active: Panels.settingsOpen
    SettingsWindow {}
  }

  LazyLoader {
    active: Panels.qr !== null
    QrPopup { screen: root.focusedScreen }
  }

  LazyLoader {
    active: Polkit.flow !== null
    PolkitPopup { screen: root.focusedScreen; flow: Polkit.flow }
  }

  LazyLoader {
    active: Panels.colorPicker
    ColorPicker { screen: root.focusedScreen }
  }

  LazyLoader {
    active: Notifs.popups.length > 0
    Toasts { screen: root.focusedScreen }
  }

  // qs ipc -p ~/.config/loom-shell call <target> <function>
  // loom-grab send shows croc's code this way
  IpcHandler {
    target: "qr"
    function open(title: string, text: string, hint: string): void { Panels.qr = { title: title, text: text, hint: hint } }
    function hide(): void { Panels.qr = null }
  }

  IpcHandler {
    target: "osd"
    function brightness(): void { Osd.brightness() }
    function volumeUp(): void { Osd.stepVolume(0.02) }
  }

  IpcHandler {
    target: "cc"
    function toggle(): void { Panels.toggle() }
    function open(page: string): void { Panels.ccPage = page; Panels.ccOpen = true }
  }

  IpcHandler {
    target: "picker"
    // "launcher": the mode chosen in Settings > Panels (Super+D, the gesture)
    function open(mode: string): void { Panels.openPicker(mode === "launcher" ? Settings.s.launcherMode : mode) }
    // Alt+Tab from dwm: opens the window list on the previous window; while it is open, each press moves on
    function alttab(dir: int): void {
      if (Panels.picker === "windows" && Panels.altTab !== 0) { Panels.altTab += dir; return }
      if (Panels.picker !== "windows") Panels.openPicker("windows")
      Panels.altTab = dir
    }
  }

  IpcHandler {
    target: "wallpaper"
    function toggle(): void { Panels.wallpaperOpen = !Panels.wallpaperOpen }
    function random(): void { Wallpaper.random() }
  }

  IpcHandler {
    target: "layout"
    function next(): void { Dwm.cycleLayout(1) }
    function prev(): void { Dwm.cycleLayout(-1) }
  }

  IpcHandler {
    target: "tag"
    function next(): void { Dwm.stepTag(1) }
    function prev(): void { Dwm.stepTag(-1) }
  }

  IpcHandler {
    target: "notifications"
    function hide(): void { if (Notifs.popups.length > 0) Notifs.closePopup(Notifs.popups[Notifs.popups.length - 1]) }
  }

  IpcHandler {
    target: "settings"
    function toggle(): void { Panels.settingsOpen = !Panels.settingsOpen }
    function open(page: string): void { Panels.openSettings(page) }
  }

  IpcHandler {
    target: "recorder"
    function toggle(): void { Recorder.toggle() }
  }

  IpcHandler {
    target: "colorPicker"
    function toggle(): void { Panels.colorPicker = !Panels.colorPicker }
  }

  IpcHandler {
    target: "media"
    function playPause(): void { Media.player?.togglePlaying() }
    function stop(): void { Media.player?.stop() }
    function next(): void { Media.player?.next() }
    function prev(): void { Media.player?.previous() }
  }
}
