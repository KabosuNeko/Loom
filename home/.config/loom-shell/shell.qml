import QtQuick
import Quickshell
import Quickshell.Io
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
  // the night light comes on at login
  readonly property var nightLight: NightLight
  // Settings applied to X at startup (keyboard, pointer, displays, dwm layout, picom), the wallpaper painted
  readonly property var session: Session
  readonly property var wallpaper: Wallpaper

  // warn once per discharge at 15% and then 5%; plugging in re-arms both
  property int batteryWarnedAt: 101
  readonly property var battery: UPower.displayDevice
  function checkBattery(): void {
    if (!battery?.isLaptopBattery) return
    if (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.FullyCharged) { batteryWarnedAt = 101; return }
    const level = Math.round(battery.percentage * 100)
    const mark = Battery.warningMark(level, batteryWarnedAt)
    if (mark === 0) return
    batteryWarnedAt = mark
    Quickshell.execDetached(["notify-send", "-u", mark === 5 ? "critical" : "normal", "-i", mark === 5 ? "battery-caution" : "battery-low",
                             mark === 5 ? "Battery critical" : "Battery low", level + "% left. Plug in the charger."])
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

  PanelLoader {
    open: Panels.settingsOpen
    SettingsWindow { screen: root.focusedScreen }
  }

  LazyLoader {
    active: Panels.colorPicker
    ColorPicker { screen: root.focusedScreen }
  }

  LazyLoader {
    active: Notifs.popups.length > 0
    Toasts { screen: root.focusedScreen }
  }

  PanelLoader {
    open: Osd.shown
    OsdWindow { screen: root.focusedScreen }
  }

  // qs ipc -p ~/.config/loom-shell call <target> <function>
  IpcHandler {
    target: "osd"
    function brightness(): void { Osd.brightness() }
  }

  IpcHandler {
    target: "cc"
    function toggle(): void { Panels.toggle() }
    function open(page: string): void { Panels.ccPage = page; Panels.ccOpen = true }
  }

  IpcHandler {
    target: "picker"
    function open(mode: string): void { Panels.openPicker(mode) }
  }

  IpcHandler {
    target: "wallpaper"
    function toggle(): void { Panels.wallpaperOpen = !Panels.wallpaperOpen }
    function random(): void { Wallpaper.random() }
  }

  IpcHandler {
    target: "layout"
    function toggle(): void { Panels.layoutAt = Panels.layoutAt >= 0 ? -1 : 0 }
    function next(): void { Dwm.cycleLayout(1) }
    function prev(): void { Dwm.cycleLayout(-1) }
  }

  IpcHandler {
    target: "tag"
    function next(): void { Dwm.stepTag(1) }
    function prev(): void { Dwm.stepTag(-1) }
  }

  IpcHandler {
    target: "clipboard"
    function wipe(): void {
      Clipboard.wipe()
      Quickshell.execDetached(["notify-send", "-i", "edit-clear", "Clipboard", "History cleared"])
    }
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
