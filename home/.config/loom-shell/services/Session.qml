pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Puts the X session in the state Settings describes: at startup and after every change
// (debounced, so a slider drag runs each tool once). Each part is one idempotent command.
Singleton {
  id: root

  readonly property var s: Settings.s
  readonly property string picomState: Quickshell.env("HOME") + "/.local/state/loom-shell/picom.conf"

  function sh(script, ...args) { Quickshell.execDetached(["sh", "-c", script, "sh"].concat(args.map(String))) }

  function applyInput() {
    sh('xset r rate "$1" "$2"; setxkbmap -layout "$3" -option "" ${4:+-option "$4"}', s.repeatDelay, s.repeatRate, s.kbLayout, s.kbOptions)
    // libinput properties on every pointer; a device without one just refuses it.
    // Touchpads (they alone have Tapping) get the touchpad settings; a mouse wheel keeps its usual direction.
    // $8 and $9 are two and three values, split on purpose: "1 0" bottom areas, "0 1" fingers; "1 0 0" two fingers, "0 1 0" edge
    sh('command -v xinput >/dev/null || exit 0; xinput list --id-only | while read -r id; do '
       + 'if xinput list-props "$id" | grep -q "libinput Tapping Enabled ("; then '
       + 'xinput set-prop "$id" "libinput Accel Speed" "$5"; xinput set-prop "$id" "libinput Natural Scrolling Enabled" "$2"; '
       + 'xinput set-prop "$id" "libinput Tapping Enabled" "$3"; xinput set-prop "$id" "libinput Tapping Drag Enabled" "$6"; '
       + 'xinput set-prop "$id" "libinput Disable While Typing Enabled" "$7"; '
       + 'xinput set-prop "$id" "libinput Click Method Enabled" $8; xinput set-prop "$id" "libinput Scroll Method Enabled" $9; '
       + 'else xinput set-prop "$id" "libinput Accel Speed" "$1"; xinput set-prop "$id" "libinput Natural Scrolling Enabled" 0; '
       // adaptive, flat (and custom on newer libinput): three values, or the older two
       + 'xinput set-prop "$id" "libinput Accel Profile Enabled" ${10} || xinput set-prop "$id" "libinput Accel Profile Enabled" ${10% 0}; fi; '
       + 'xinput set-prop "$id" "libinput Left Handed Enabled" "$4"; done 2>/dev/null',
       s.pointerSpeed.toFixed(2), s.naturalScroll ? 1 : 0, s.tapToClick ? 1 : 0, s.leftHanded ? 1 : 0,
       s.touchpadSpeed.toFixed(2), s.tapDrag ? 1 : 0, s.typingOff ? 1 : 0, s.clickFingers ? "0 1" : "1 0", s.edgeScroll ? "0 1 0" : "1 0 0",
       s.pointerFlat ? "0 1 0" : "1 0 0")
  }

  function applyLayout() {
    sh('printf "%s\\n" "$@" | xrdb -merge', "dwm.mfact: " + s.mfact.toFixed(2), "dwm.nmaster: " + s.nmaster,
       "dwm.gapinner: " + s.gapInner, "dwm.gapouter: " + s.gapOuter, "dwm.borderpx: " + s.borderPx)
  }

  function applyPower() {
    if (KeepAwake.on) return  // it calls this when turned off
    const blank = s.blankMinutes * 60, off = s.screenOffMinutes * 60
    // blanking is what xss-lock locks on
    sh(blank > 0 ? 'xset s "$1" "$1"' : "xset s off", blank)
    sh(off > 0 ? 'xset +dpms dpms "$1" "$1" "$1"' : "xset -dpms", off)
  }

  function applyDpi() { sh('printf "Xft.dpi: %s\\n" "$1" | xrdb -merge', s.dpi) }

  function applyCursor() {
    // no theme picked: .Xresources' own stands
    sh('printf "%s\\n" "Xcursor.size: $1" ${2:+"Xcursor.theme: $2"} | xrdb -merge', s.cursorSize, s.cursorTheme)
  }

  // GTK reads settings.ini at start: new apps get the icons, cursor and font. Only on a change in
  // Settings, never at startup: until one is picked, the file's own values stand
  function applyGtk() {
    const keys = { "gtk-icon-theme-name": s.iconTheme, "gtk-cursor-theme-name": s.cursorTheme, "gtk-cursor-theme-size": s.cursorSize,
                   "gtk-font-name": s.font === "" ? "" : s.font + " " + s.fontSize }
    const pairs = []
    for (const k in keys)
      if (keys[k] !== "") pairs.push(k, keys[k])
    // one process editing both files in turn: parallel sed -i on one file loses writes
    sh('edit() { f="$HOME/.config/$1/settings.ini"; shift; mkdir -p "${f%/*}"; [ -f "$f" ] || printf "[Settings]\\n" > "$f"; '
       + 'while [ $# -ge 2 ]; do if grep -q "^$1=" "$f"; then sed -i --follow-symlinks "s|^$1=.*|$1=$2|" "$f"; '
       + 'else printf "%s=%s\\n" "$1" "$2" >> "$f"; fi; shift 2; done; }; edit gtk-3.0 "$@"; edit gtk-4.0 "$@"', ...pairs)
    // Qt apps and the launcher's app icons take the icon theme from qt6ct; the one Scheme publishes would win over settings.ini
    if (s.iconTheme !== "")
      sh('sed -i --follow-symlinks "s|^icon_theme=.*|icon_theme=$1|" "$HOME/.config/qt6ct/qt6ct.conf"; '
         + 'sed -i "/IconThemeName/d" "$HOME/.cache/loom/xsettingsd" && pkill -HUP -x xsettingsd', s.iconTheme)
  }

  // the stowed picom.conf with the Settings values swapped in, written to the state dir;
  // .xinitrc starts picom from that copy when it exists
  // atStart: only when disabled, or when the stowed picom.conf is newer than the copy.
  // A picom already on the copy rereads it on SIGUSR1: a shorter blank than a restart (~170 ms against ~230)
  function applyPicom(atStart) {
    const b = v => v ? "true" : "false"
    sh('if [ "$9" = start ] && [ "$1" = true ] && [ "$8" -nt "$HOME/.config/picom/picom.conf" ]; then exit 0; fi; '
       + 'if [ "$1" != true ]; then pkill -x picom; exit 0; fi; mkdir -p "${8%/*}"; sed '
       + '-e "s/^shadow = .*/shadow = $2;/" -e "s/^blur-background = .*/blur-background = $3;/" -e "s/^fading = .*/fading = $4;/" '
       + '-e "s/^corner-radius = .*/corner-radius = $5;/" '
       + '-e "s/match = \\"focused\\"; opacity = [0-9.]*/match = \\"focused\\"; opacity = $6/" '
       + '-e "s/match = \\"!focused\\"; opacity = [0-9.]*/match = \\"!focused\\"; opacity = $7/" '
       + '"$HOME/.config/picom/picom.conf" | awk -v r="${10}" \'{ print } /per-app opacity from Settings/ { printf "%s", r }\' > "$8" || exit 1; '
       + 'p=$(pgrep -x picom | head -n1); if [ -n "$p" ] && tr "\\0" " " < "/proc/$p/cmdline" | grep -qF -- "--config $8"; then kill -USR1 "$p"; exit 0; fi; '
       + 'pkill -x picom; sleep 0.3; exec picom --config "$8"',
       b(s.picomEnabled), b(s.shadows), b(s.blur), b(s.fading), s.cornerRadius, s.activeOpacity.toFixed(2), s.inactiveOpacity.toFixed(2), picomState,
       atStart ? "start" : "", Object.keys(s.appOpacity).filter(c => /^[\w. -]+$/.test(c))
         .map(c => "    { match = \"class_g = '" + c + "'\"; opacity = " + (s.appOpacity[c] / 100).toFixed(2) + "; },\n").join(""))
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

  // the saved layout only while every output it turns on is plugged in: one saved docked, with the laptop panel off,
  // would otherwise leave no screen on at an undocked login. An output it turns off may be missing.
  // tests/shell.test.js runs it with a fake xrandr
  readonly property string replayDisplay: 'q=$(xrandr --query) || exit 0; on() { printf "%s\\n" "$q" | grep -q "^$1 connected"; }; n=; o=; for a; do '
    + 'if [ -n "$o" ]; then [ "$a" = --off ] || on "$o" || exit 0; o=; fi; '
    + '[ -n "$n" ] && o=$a; [ "$a" = --output ] && n=1 || n=; done; '
    + '[ -z "$o" ] || on "$o" || exit 0; exec xrandr "$@"'
  function applyDisplay() { if (s.displayArgs.length > 0) sh(replayDisplay, ...s.displayArgs) }

  // ~/.local/bin/screenshot and recorder are started by dwm, not the shell: they read this file,
  // key=value a line, matched by name, so nothing in it is ever run
  readonly property var capture: ({
    shot_dir: s.screenshotDir, shot_name: s.screenshotName, shot_format: s.screenshotFormat, shot_delay: s.screenshotDelay,
    shot_cursor: s.screenshotCursor, shot_clipboard: s.screenshotClipboard, shot_notify: s.screenshotNotify,
    rec_dir: s.recordDir, rec_name: s.recordName, rec_what: s.recordWhat, rec_audio: s.recordAudio, rec_fps: s.recordFps,
    rec_quality: s.recordQuality, rec_cursor: s.recordCursor
  })
  onCaptureChanged: captureTimer.restart()
  function applyCapture() {
    const lines = Object.keys(capture).map(k => k + "=" + String(capture[k]).replace(/\n/g, " "))
    sh('f="$HOME/.local/state/loom-shell/capture"; mkdir -p "${f%/*}"; printf "%s\\n" "$@" > "$f"', ...lines)
  }

  // loom-term reads the chosen terminal from here; slock its look from xrdb (-nocpp: the message is text, not cpp input)
  function applyTerminal() { sh('f="$HOME/.local/state/loom-shell/terminal"; mkdir -p "${f%/*}"; printf "%s\\n" "$1" > "$f"', s.terminal) }
  function applyLock() {
    sh('printf "%s\\n" "$@" | xrdb -nocpp -merge', "slock.blur: " + s.lockBlur, "slock.dim: " + s.lockDim,
       "slock.clock: " + (s.lockClock ? 1 : 0), "slock.message: " + s.lockMessage.replace(/\n/g, " "))
  }

  function applyAll() {
    applyDisplay(); applyInput(); applyLayout(); applyPower(); applyDpi(); applyCursor(); applyPicom(true); applyCapture()
    applyTerminal(); applyLock()
  }

  Connections {
    target: Settings
    function onLoadedChanged() { if (Settings.loaded) root.applyAll() }
  }
  Component.onCompleted: if (Settings.loaded) applyAll()

  // per-part debounce: a Timer per group of keys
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

  Connections {
    target: Settings.s
    function onTerminalChanged() { root.applyTerminal() }
    function onLockBlurChanged() { lock.restart() }
    function onLockDimChanged() { lock.restart() }
    function onLockClockChanged() { lock.restart() }
    function onLockMessageChanged() { lock.restart() }
    function onRepeatDelayChanged() { input.restart() }
    function onRepeatRateChanged() { input.restart() }
    function onKbLayoutChanged() { input.restart() }
    function onKbOptionsChanged() { input.restart() }
    function onPointerSpeedChanged() { input.restart() }
    function onPointerFlatChanged() { input.restart() }
    function onNaturalScrollChanged() { input.restart() }
    function onTapToClickChanged() { input.restart() }
    function onLeftHandedChanged() { input.restart() }
    function onTouchpadSpeedChanged() { input.restart() }
    function onTapDragChanged() { input.restart() }
    function onTypingOffChanged() { input.restart() }
    function onClickFingersChanged() { input.restart() }
    function onEdgeScrollChanged() { input.restart() }
    function onMfactChanged() { layout.restart() }
    function onNmasterChanged() { layout.restart() }
    function onGapInnerChanged() { layout.restart() }
    function onGapOuterChanged() { layout.restart() }
    function onBorderPxChanged() { layout.restart() }
    function onBlankMinutesChanged() { power.restart() }
    function onScreenOffMinutesChanged() { power.restart() }
    function onIconThemeChanged() { look.restart() }
    function onCursorThemeChanged() { look.restart() }
    function onCursorSizeChanged() { look.restart() }
    function onFontChanged() { look.restart() }
    function onFontSizeChanged() { look.restart() }
    function onDpiChanged() { root.applyDpi() }
    function onPicomEnabledChanged() { picom.restart() }
    function onActiveOpacityChanged() { picom.restart() }
    function onInactiveOpacityChanged() { picom.restart() }
    function onShadowsChanged() { picom.restart() }
    function onBlurChanged() { picom.restart() }
    function onFadingChanged() { picom.restart() }
    function onCornerRadiusChanged() { picom.restart() }
    function onAppOpacityChanged() { picom.restart() }
  }
}
