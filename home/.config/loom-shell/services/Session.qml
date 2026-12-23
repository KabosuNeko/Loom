pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Puts the X session in the state Settings describes: at startup and after every change
// (debounced, so a slider drag runs each tool once). Each part is one idempotent command.
Singleton {
  id: root

  readonly property var s: Settings.s

  function sh(script, ...args) { Quickshell.execDetached(["sh", "-c", script, "sh"].concat(args.map(String))) }
  function bin(name, ...args) { Quickshell.execDetached([Settings.home("~/.local/bin/" + name)].concat(args.map(String))) }
  // -nocpp: the lock message is text, not cpp input; flock: a merge writes the whole database back, and login starts several
  function xrdb(...lines) { sh('printf "%s\\n" "$@" | flock "$HOME" xrdb -nocpp -merge', ...lines.filter(l => l !== "")) }

  function applyInput() {
    sh('xset r rate "$1" "$2"; setxkbmap -layout "$3" -option "" ${4:+-option "$4"}', s.repeatDelay, s.repeatRate, s.kbLayout, s.kbOptions)
    const on = v => v ? 1 : 0
    // two and three values: bottom areas or fingers; two fingers or edge; adaptive or flat
    bin("loom-pointers", "speed=" + s.pointerSpeed.toFixed(2),
      "flat=" + (s.pointerFlat ? "0 1 0" : "1 0 0"), "left=" + on(s.leftHanded), "pad_speed=" + s.touchpadSpeed.toFixed(2),
      "natural=" + on(s.naturalScroll), "tap=" + on(s.tapToClick), "drag=" + on(s.tapDrag), "typing_off=" + on(s.typingOff),
      "click=" + (s.clickFingers ? "0 1" : "1 0"), "scroll=" + (s.edgeScroll ? "0 1 0" : "1 0 0"))
  }

  function applyLayout() {
    xrdb("dwm.mfact: " + s.mfact.toFixed(2), "dwm.nmaster: " + s.nmaster, "dwm.gapinner: " + s.gapInner,
         "dwm.gapouter: " + s.gapOuter, "dwm.borderpx: " + s.borderPx)
  }

  function applyPower() {
    if (KeepAwake.on) return  // it calls this when turned off
    const blank = s.blankMinutes * 60, off = s.screenOffMinutes * 60
    // blanking is what xss-lock locks on
    sh(blank > 0 ? 'xset s "$1" "$1"' : "xset s off", blank)
    sh(off > 0 ? 'xset +dpms dpms "$1" "$1" "$1"' : "xset -dpms", off)
  }

  function applyDpi() { xrdb("Xft.dpi: " + s.dpi) }

  function applyCursor() {
    // no theme picked: .Xresources' own stands
    xrdb("Xcursor.size: " + s.cursorSize, s.cursorTheme && "Xcursor.theme: " + s.cursorTheme)
  }

  // GTK reads settings.ini at start: new apps get the icons, cursor and font. Only on a change in
  // Settings, never at startup: until one is picked, the file's own values stand
  function applyGtk() {
    const keys = { "gtk-icon-theme-name": s.iconTheme, "gtk-cursor-theme-name": s.cursorTheme, "gtk-cursor-theme-size": s.cursorSize,
                   "gtk-font-name": s.font === "" ? "" : s.font + " " + s.fontSize }
    const pairs = []
    for (const k in keys)
      if (keys[k] !== "") pairs.push(k, keys[k])
    bin("loom-gtk", s.iconTheme, ...pairs)
  }

  // atStart: loom-picom then leaves a copy that is up to date alone
  function applyPicom(atStart) {
    const rules = Object.keys(s.appOpacity).filter(c => /^[\w. -]+$/.test(c))
      .map(c => "    { match = \"class_g = '" + c + "'\"; opacity = " + (s.appOpacity[c] / 100).toFixed(2) + "; },\n").join("")
    bin("loom-picom", s.picomEnabled, s.shadows, s.blur, s.fading, s.cornerRadius,
      s.activeOpacity.toFixed(2), s.inactiveOpacity.toFixed(2), rules, atStart ? "start" : "")
  }

  // the launcher's "Window opacity": the focused window's app (WM_CLASS class) at n%, 100 back to the rules
  function setFocusedOpacity(n) {
    if (Dwm.recent.length === 0) return
    focusedClass.exec(["xprop", "-id", String(Dwm.recent[0]), "WM_CLASS"])
    focusedClass.percent = n
  }
  Process {
    id: focusedClass
    property int percent: 100
    stdout: StdioCollector {
      onStreamFinished: {
        const c = text.match(/"[^"]*", "([^"]+)"/)?.[1]
        if (!c) return
        const o = Object.assign({}, root.s.appOpacity)
        if (focusedClass.percent === 100) delete o[c]
        else o[c] = focusedClass.percent
        root.s.appOpacity = o
      }
    }
  }

  // tests/shell.test.js runs loom-display with a fake xrandr
  function applyDisplay() { if (s.displayArgs.length > 0) bin("loom-display", ...s.displayArgs) }

  // ~/.local/bin/screenshot and recorder are started by dwm, not the shell: they read this file,
  // key=value a line, matched by name, so nothing in it is ever run
  readonly property var capture: ({
    shot_dir: s.screenshotDir, shot_name: s.screenshotName, shot_format: s.screenshotFormat, shot_delay: s.screenshotDelay,
    shot_cursor: s.screenshotCursor, shot_clipboard: s.screenshotClipboard, shot_notify: s.screenshotNotify,
    rec_dir: s.recordDir, rec_name: s.recordName, rec_what: s.recordWhat, rec_audio: s.recordAudio, rec_fps: s.recordFps,
    rec_quality: s.recordQuality, rec_cursor: s.recordCursor
  })
  onCaptureChanged: later(captureTimer)
  function applyCapture() {
    const lines = Object.keys(capture).map(k => k + "=" + String(capture[k]).replace(/\n/g, " "))
    sh('f="$HOME/.local/state/loom-shell/capture"; mkdir -p "${f%/*}"; printf "%s\\n" "$@" > "$f"', ...lines)
  }

  // loom-term reads the chosen terminal from here; slock its look from xrdb
  function applyTerminal() { sh('f="$HOME/.local/state/loom-shell/terminal"; mkdir -p "${f%/*}"; printf "%s\\n" "$1" > "$f"', s.terminal) }
  function applyLock() {
    xrdb("slock.blur: " + s.lockBlur, "slock.dim: " + s.lockDim, "slock.clock: " + (s.lockClock ? 1 : 0), "slock.message: " + s.lockMessage.replace(/\n/g, " "))
  }

  function applyAll() {
    applyDisplay(); applyInput(); applyLayout(); applyPower(); applyDpi(); applyCursor(); applyPicom(true); applyCapture()
    applyTerminal(); applyLock()
    applied = true
  }

  Connections {
    target: Settings
    function onLoadedChanged() { if (Settings.loaded) root.applyAll() }
  }
  Component.onCompleted: if (Settings.loaded) applyAll()

  // each group of settings waits for its Timer; what loads at startup is applyAll's
  property bool applied: false
  function later(timer) { if (applied) timer.restart() }
  Timer { id: input; interval: 400; onTriggered: root.applyInput() }
  // X brings a new pointer or keyboard up with its defaults, and pacman's udev trigger re-adds every one: apply again
  Process {
    running: true
    command: ["udevadm", "monitor", "--udev", "--subsystem-match=input"]
    stdout: SplitParser { onRead: line => { if (line.includes(" add ")) input.restart() } }
  }
  Timer { id: layout; interval: 400; onTriggered: root.applyLayout() }
  Timer { id: power; interval: 400; onTriggered: root.applyPower() }
  Timer { id: look; interval: 400; onTriggered: { root.applyCursor(); root.applyGtk() } }
  Timer { id: picom; interval: 600; onTriggered: root.applyPicom(false) }
  Timer { id: captureTimer; interval: 400; onTriggered: root.applyCapture() }
  Timer { id: lock; interval: 400; onTriggered: root.applyLock() }

  readonly property var inputKeys: [s.repeatDelay, s.repeatRate, s.kbLayout, s.kbOptions, s.pointerSpeed, s.pointerFlat, s.leftHanded,
    s.touchpadSpeed, s.naturalScroll, s.tapToClick, s.tapDrag, s.typingOff, s.clickFingers, s.edgeScroll]
  onInputKeysChanged: later(input)
  readonly property var layoutKeys: [s.mfact, s.nmaster, s.gapInner, s.gapOuter, s.borderPx]
  onLayoutKeysChanged: later(layout)
  readonly property var powerKeys: [s.blankMinutes, s.screenOffMinutes]
  onPowerKeysChanged: later(power)
  readonly property var lookKeys: [s.iconTheme, s.cursorTheme, s.cursorSize, s.font, s.fontSize]
  onLookKeysChanged: later(look)
  readonly property var picomKeys: [s.picomEnabled, s.activeOpacity, s.inactiveOpacity, s.shadows, s.blur, s.fading, s.cornerRadius, s.appOpacity]
  onPicomKeysChanged: later(picom)
  readonly property var lockKeys: [s.lockBlur, s.lockDim, s.lockClock, s.lockMessage]
  onLockKeysChanged: later(lock)
  Connections {
    target: Settings.s
    function onTerminalChanged() { root.applyTerminal() }
    function onDpiChanged() { root.applyDpi() }
  }
}
