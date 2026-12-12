import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
  id: root

  readonly property var focusedScreen: Quickshell.screens.find(s => Dwm.monitorAt(s)?.focused) ?? Quickshell.screens[0]

  Variants {
    model: Quickshell.screens
    Bar {}
  }

  LazyLoader {
    active: Panels.ccOpen
    ControlCenter { screen: root.focusedScreen }
  }

  LazyLoader {
    active: Notifs.popups.length > 0
    Toasts { screen: root.focusedScreen }
  }

  LazyLoader {
    active: Osd.shown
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
    target: "media"
    function playPause(): void { Media.player?.togglePlaying() }
    function stop(): void { Media.player?.stop() }
    function next(): void { Media.player?.next() }
    function prev(): void { Media.player?.previous() }
  }
}
