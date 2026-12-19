pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../lib/palette.js" as Lib

// The session palette from pywal16's colours for the wallpaper (Lib.palette lifts them), or a fixed theme (Settings.s.theme):
// the shell reads `colors`, dwm and X clients get *color0..15 (slock its slock.*) through xrdb, fish a colors.fish, kitty loom-colors.conf
Singleton {
  id: root

  property var colors: []
  property string accent: ""
  readonly property var themes: Lib.themes
  readonly property string theme: Settings.s.theme
  // a wallpaper being browsed: recolours the shell and Firefox, nothing else is written
  property string preview: ""
  onThemeChanged: update()
  Connections {
    target: Settings.s
    function onAccentColorChanged() { root.update() }
    function onBorderColorChanged() { root.update() }
  }

  // pywal16 for the shown picture, in its own cache dir: ~/.cache/wal keeps the colours in use while previewing,
  // and pywal caches each picture's colours there. One scan at a time (a stopped sh leaves its wal writing the file):
  // a scan for a picture no longer shown is dropped, and the shown one scanned next.
  readonly property string path: preview || Settings.s.wallpaper
  property var scanned: []
  property string scanning: ""
  // Reversal's folder icons in the accent, as the icon theme "Reversal-Loom" (the rest comes from Reversal-dark);
  // written again only when the colours change: GTK rescans a theme folder whose time changed.
  // Without Reversal nothing is written, and GTK falls back to Adwaita
  readonly property string folderScript: 'a=$1; shift; t="$HOME/.local/share/icons/Reversal-Loom"; s="$*"; '
    + '[ -d "$a" ] && [ $# -gt 0 ] || exit 0; [ "$(cat "$t/shades" 2>/dev/null)" = "$s" ] && exit 0; e=; '
    + 'while [ $# -ge 2 ]; do e="$e;s/$1/$2/gi"; shift 2; done; rm -rf "$t/scalable"; mkdir -p "$t/scalable/places"; '
    + 'for f in "$a"/*.svg; do [ -e "$f" ] && sed "${e#;}" "$f" > "$t/scalable/places/${f##*/}"; done; '
    + 'printf "%s\\n" "[Icon Theme]" "Name=Reversal-Loom" "Comment=Reversal with folders in the wallpaper colours" "Inherits=Reversal-dark,Reversal,Adwaita,hicolor" '
    + '"Directories=scalable/places" "" "[scalable/places]" "Context=Places" "Size=128" "MinSize=8" "MaxSize=512" "Type=Scalable" > "$t/index.theme"; '
    + 'echo "$s" > "$t/shades"; touch "$t"'
  onPathChanged: scan.next()
  Component.onCompleted: scan.next()
  Process {
    id: scan
    // command set here, not bound: a binding on root.path would still hold the old picture when onPathChanged starts it
    function next() {
      if (running || root.path === "" || root.scanning === root.path) return
      root.scanning = root.path
      command = ["sh", "-c", 'export PYWAL_CACHE_DIR="$HOME/.cache/loom/wal-scan"; wal -i "$1" -n -s -t -e -q >/dev/null 2>&1 && cat "$PYWAL_CACHE_DIR/colors.json"',
                 "sh", root.path]
      running = true
    }
    onRunningChanged: next()
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const j = JSON.parse(text)
          if (j.wallpaper !== root.path) return
          root.scanned = Lib.palette([...Array(16).keys()].map(i => j.colors["color" + i]))
        } catch (e) { return }
        root.update()
      }
    }
  }

  function update() {
    const t = Lib.themes[theme]
    const p = t ? t.colors : scanned
    if (p.length !== 16) return
    colors = p
    const own = Settings.s.accentColor
    accent = /^#[0-9a-f]{6}$/i.test(own) ? own : t ? t.accent : p[1]
    const bc = Settings.s.borderColor
    // a pywal colour file: pywal16 (when installed) renders its templates from it (GTK, qt6ct, nvim, vesktop, btop...)
    // and writes ~/.cache/wal/colors.json, which pywalfox reads; -n -s -t -e: no wallpaper, terminals, tty or xrdb
    const wal = JSON.stringify({ wallpaper: Wallpaper.current, alpha: "100",
                                 special: { background: p[0], foreground: p[7], cursor: p[7] },
                                 colors: p.reduce((o, c, i) => (o["color" + i] = c, o), {}) }, null, 2)
    // previewing: only Firefox follows (pywalfox reads one file); dropping wal.json makes the next real update
    // render everything again, which puts the saved colours back after Esc
    if (preview !== "") {
      Quickshell.execDetached(["sh", "-c", 'command -v pywalfox >/dev/null || exit 0; rm -f ~/.cache/loom/wal.json; '
                               + 'mkdir -p ~/.cache/wal && printf "%s\\n" "$1" > ~/.cache/wal/colors.json && pywalfox update', "sh", wal])
      return
    }
    Quickshell.execDetached(["sh", "-c", folderScript, "sh", "/usr/share/icons/Reversal/places/scalable"].concat(Lib.folderShades(accent)))
    const res = p.map((c, i) => "*color" + i + ": " + c).concat(["*background: " + p[0], "*foreground: " + p[7],
                                                                "slock.init: " + p[0], "slock.input: " + accent, "slock.text: " + p[7],
                                                                // always written: a merge never drops an older value
                                                                "dwm.selbordercolor: " + (bc === "accent" ? accent : /^#[0-9a-f]{6}$/i.test(bc) ? bc : p[8])])
    const fish = p.map((c, i) => "set color" + i + " '" + c + "'").concat(["set background '" + p[0] + "'", "set foreground '" + p[7] + "'"])
    const kitty = p.map((c, i) => "color" + i + " " + c).concat(["background " + p[0], "foreground " + p[7], "cursor " + p[7],
                                                              "selection_background " + accent, "selection_foreground " + p[0]])
    // kitty reloads its config on USR1 (safely, unlike st); only when the colours changed
    // xrdb only when it lacks one of these lines: every merge makes dwm reload its colours (and refocus)
    Quickshell.execDetached(["sh", "-c", 'mkdir -p ~/.cache/loom; x="$HOME/.cache/loom/xrdb"; printf "%s\\n" "$1" > "$x"; '
                             + '[ "$(xrdb -query | sed "s/:\t/: /" | grep -cxFf "$x")" = "$(wc -l < "$x")" ] || xrdb -merge "$x"; '
                             + 'printf "%s\\n" "$2" > ~/.cache/loom/colors.fish; printf "@define-color accent_color %s;\\n" "$5" > ~/.cache/loom/gtk-accent.css; '
                             + 'k="$HOME/.config/kitty/loom-colors.conf"; if [ "$(cat "$k" 2>/dev/null)" != "$3" ]; then '
                             + 'mkdir -p "${k%/*}" && printf "%s\\n" "$3" > "$k" && pkill -USR1 -x kitty; fi; '
                             + 'w="$HOME/.cache/loom/wal.json"; if [ "$(cat "$w" 2>/dev/null)" != "$4" ]; then printf "%s\n" "$4" > "$w"; '
                             + 'if command -v wal >/dev/null; then wal -f "$w" -n -s -t -e -q; '
                             // apps that read a theme only from their own folder, linked when the app is set up
                             + 'for l in vesktop/themes/pywal-vencord.theme.css btop/themes/btopwal.theme; do d="$HOME/.config/${l%/*}"; '
                             + '[ ! -d "${d%/*}" ] || { mkdir -p "$d" && ln -sf ~/.cache/wal/"${l##*/}" "$d/"; }; done; else mkdir -p ~/.cache/wal && cp "$w" ~/.cache/wal/colors.json; fi; '
                             + '! command -v pywalfox >/dev/null || pywalfox update; fi',
                             "sh", res.join("\n"), fish.join("\n"), kitty.join("\n"), wal, accent])
  }
}
