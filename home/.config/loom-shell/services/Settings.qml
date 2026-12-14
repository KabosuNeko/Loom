pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Every user setting, saved as JSON in ~/.local/state (not in the stowed repo).
// Pages write `Settings.s.<key> = v`; the adapter saves on change and Session applies it.
Singleton {
  id: root

  readonly property alias s: adapter
  property bool loaded: false

  // only a file that parsed: one that does not (a comma typed by hand) still "loads", with every value left at its
  // default, and saving then would overwrite every setting with the defaults
  Timer { id: save; interval: 300; onTriggered: if (root.loaded) file.writeAdapter() }
  // a change still waiting when the shell quits is written now
  Component.onDestruction: if (save.running && root.loaded) file.writeAdapter()

  FileView {
    id: file
    path: Quickshell.env("HOME") + "/.local/state/loom-shell/settings.json"
    watchChanges: true
    onFileChanged: reload()
    // a slider drag changes the adapter many times a second: write once it settles
    onAdapterUpdated: save.restart()
    onLoaded: {
      let ok = true
      try { JSON.parse(text()) } catch (e) { ok = false }
      root.loaded = ok
      if (!ok) Quickshell.execDetached(["notify-send", "-u", "critical", "Settings not loaded",
        path + " has an error: Settings shows the defaults and saves nothing until it is fixed"])
    }
    // first run: no file yet, write the defaults
    onLoadFailed: err => { if (err === FileViewError.FileNotFound) writeAdapter(); root.loaded = true }

    JsonAdapter {
      id: adapter

      // appearance
      property string wallpaper: ""
      property string wallpaperDir: "~/Pictures/Wallpapers"
      property string wallpaperFit: "fill"
      property string font: "Maple Mono NF"
      property int fontSize: 12
      property string gtkTheme: ""
      property string iconTheme: ""
      property string cursorTheme: ""
      property int cursorSize: 24
      property bool reduceMotion: false
      // "" for the wallpaper's colours, else a name from palette.js themes
      property string theme: ""
      // bar widgets, by name: layout battery weather visualizer media tray notifications clipboard
      // network bluetooth volume brightness awake recorder updates
      property var barHidden: []
      // the bar's clock, in Qt's date format (hh:mm 24h, h:mm AP 12h, ss seconds)
      property string clockFormat: "MMM dd hh:mm"
      // every dwm tag on the bar, not only the viewed and occupied ones
      property bool showEmptyTags: false
      // how the bar names tags: numbers, squares, dots or kanji
      property string tagStyle: "numbers"
      // launcher: per desktop entry id (or loom: tool), [score, last picked in unix seconds] for frecency (lib/rank.js)
      property var appUses: ({})
      // clipboard history for the picker; 0 keeps entries until the shell restarts
      property bool clipboardHistory: true
      property int clipboardForgetMinutes: 0
      property int barHeight: 34
      // islands, or flush (one strip); outline: the islands' accent edge
      property string barStyle: "islands"
      property bool barOutline: true
      // "" follows the wallpaper; else a #rrggbb for the shell, slock and kitty's selection
      property string accentColor: ""
      // dwm's focused window border: "" the palette's grey (color8), "accent", or a #rrggbb
      property string borderColor: ""
      // launcher: the mode Super+D opens, its width, app icons, and the page `?` searches ("" Firefox's engine)
      property string launcherMode: "apps"
      property int launcherWidth: 820
      property bool launcherIcons: true
      property string searchUrl: ""
      // the loudest the bar and sliders go, in percent (100, or 150 to amplify)
      property int volumeMax: 150
      // a random wallpaper from the folder every this many minutes; 0: never
      property int wallpaperMinutes: 0
      // notification toasts shown at once, and their width
      property int popupMax: 4
      property int popupWidth: 340
      // the lock screen (slock reads them from xrdb): blur radius, darkening in percent, the clock, a line of text
      property int lockBlur: 18
      property int lockDim: 45
      property bool lockClock: true
      property string lockMessage: ""
      // the terminal Super+Return, the scratchpad and the shell open (loom-term): kitty, alacritty, wezterm, st, xterm
      property string terminal: "kitty"
      // control center Home: its toggles, in this order
      property var homeTiles: ["wifi", "bluetooth", "screenshot", "night", "silent", "boost"]
      property real barScale: 1
      // how much of the desktop the bar, panels and popups hide (1: solid)
      property real panelOpacity: 0.9
      // ~/.local/bin/screenshot (maim): folder ("" for ~/Pictures/Screenshots), strftime file name, format,
      // delay in seconds, cursor in the picture, clipboard copy, notification
      property string screenshotDir: ""
      property string screenshotName: "%Y%m%d_%H%M%S"
      property string screenshotFormat: "png"
      property int screenshotDelay: 0
      property bool screenshotCursor: false
      property bool screenshotClipboard: true
      property bool screenshotNotify: true
      // ~/.local/bin/recorder (gpu-screen-recorder): folder ("" for ~/Videos), strftime file name, what to record
      // (screen: every monitor, a monitor name, region, focused), audio (system, mic, both, none or a device name),
      // frame rate, quality, video codec, container, audio codec, cursor
      property string recordDir: ""
      property string recordName: "screencast_%F_%H-%M-%S"
      property string recordWhat: "screen"
      property string recordAudio: "system"
      property int recordFps: 60
      property string recordQuality: "very_high"
      property string recordCodec: "h264"
      property string recordContainer: "mp4"
      property string recordAudioCodec: "aac"
      property bool recordCursor: true

      // notifications
      property bool dnd: false
      property int popupSeconds: 5
      // top-right, top-left, bottom-right or bottom-left
      property string popupPosition: "top-right"
      property bool notifySound: false
      // app names (as they send them) whose notifications skip the popup and only land in the history
      property var mutedApps: []

      // night light and weather; an empty location lets wttr.in place you by IP
      property bool nightLight: true
      property int nightTemperature: 4500
      // sun: sunset to sunrise at the weather location; hours: nightStart to nightEnd (HH:MM); always
      property string nightSchedule: "sun"
      property string nightStart: "19:00"
      property string nightEnd: "06:30"
      // Xft.dpi for apps started after a change: 96 is 100%
      property int dpi: 96
      property string weatherLocation: "Ho Chi Minh City"
      property string weatherUnit: "C"
      property int weatherMinutes: 60

      // display: the xrandr arguments last kept, replayed at login
      property var displayArgs: []

      // input
      property int repeatDelay: 200
      property int repeatRate: 35
      property string kbLayout: "us"
      property string kbOptions: ""
      property real pointerSpeed: 0
      // a mouse's flat acceleration profile: the pointer moves as far as the hand, at any speed
      property bool pointerFlat: false
      property bool naturalScroll: false
      property bool tapToClick: true
      property bool leftHanded: false
      // touchpad only
      property real touchpadSpeed: 0
      property bool tapDrag: true
      property bool typingOff: true
      property bool clickFingers: false
      property bool edgeScroll: false

      // dwm layout (through xrdb)
      property real mfact: 0.55
      property int nmaster: 1
      property int gapInner: 10
      property int gapOuter: 10
      property int borderPx: 1

      // compositor
      property bool picomEnabled: true
      property real activeOpacity: 1.0
      property real inactiveOpacity: 0.85
      property bool shadows: true
      property bool blur: true
      property bool fading: true
      property int cornerRadius: 0
      // WM_CLASS class -> opacity in percent, over the focused and unfocused opacity
      property var appOpacity: ({})

      // power: minutes, 0 = never
      property int blankMinutes: 10
      property int screenOffMinutes: 15
      // after the screen locked (loom-lock reads it from this file)
      property int suspendMinutes: 0
      // battery levels warned about, and what happens at the critical one: none, suspend or poweroff
      property int batteryLow: 15
      property int batteryCritical: 5
      property string batteryAction: "suspend"
    }
  }

  function shown(widget) { return !adapter.barHidden.includes(widget) }
  function setShown(widget, on) {
    adapter.barHidden = on ? adapter.barHidden.filter(w => w !== widget) : adapter.barHidden.concat([widget])
  }
  function home(path) { return path.replace(/^~(?=\/|$)/, Quickshell.env("HOME")) }
}
