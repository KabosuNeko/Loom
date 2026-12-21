pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../lib/palette.js" as Lib

// The session palette from pywal16's colours for the wallpaper (Lib.palette lifts them), or a fixed theme (Settings.s.theme):
// the shell reads `colors`, dwm and X clients get *color0..15 (slock its slock.*) through xrdb, kitty loom-colors.conf, fish pywal16's colors.fish
Singleton {
  id: root

  property var colors: []
  property string accent: ""
  readonly property var themes: Lib.themes
  readonly property string theme: Settings.s.theme
  onThemeChanged: update()
  Connections {
    target: Settings.s
    function onAccentColorChanged() { root.update() }
    function onBorderColorChanged() { root.update() }
  }

  // pywal16 for the wallpaper, in its own cache dir: a scan renders templates too, and only update() writes the ones apps read;
  // pywal caches each picture's colours there. One scan at a time (a stopped sh leaves its wal writing the file):
  // a scan for a picture no longer the wallpaper is dropped, and the current one scanned next.
  readonly property string path: Settings.s.wallpaper
  property var scanned: []
  property string scanning: ""
  // pywal's answer is cached for the last picture: a login reuses it while the picture is unchanged
  readonly property string scanScript: 'f="$HOME/.cache/loom/scan.json"; mkdir -p "${f%/*}"; '
    + 'if [ -s "$f" ] && [ "$(head -n1 "$f")" = "$1" ] && [ -z "$(find "$1" -cnewer "$f")" ]; then tail -n +2 "$f"; exit 0; fi; '
    + 'export PYWAL_CACHE_DIR="$HOME/.cache/loom/wal-scan"; '
    + 'wal -i "$1" -n -s -t -e -q >/dev/null 2>&1 || exit 0; '
    + '{ printf "%s\\n" "$1"; cat "$PYWAL_CACHE_DIR/colors.json"; } > "$f.tmp" && mv "$f.tmp" "$f" && tail -n +2 "$f"'
  // Reversal's folder icons in the accent, as the icon theme "Reversal-Loom" (the rest comes from Reversal-dark);
  // written again only when the colours change.
  // Without Reversal the theme is only its index: it hands every icon to Adwaita
  readonly property string folderScript: 'a=$1; shift; t="$HOME/.local/share/icons/Reversal-Loom"; s="$*"; '
    + '[ -d "$a" ] || s=none; [ "$(cat "$t/shades" 2>/dev/null)" = "$s" ] && exit 0; e=; '
    + 'while [ $# -ge 2 ]; do e="$e;s/$1/$2/gi"; shift 2; done; rm -rf "$t/scalable"; mkdir -p "$t/scalable/places"; '
    + 'if [ -n "$e" ]; then for f in "$a"/*.svg; do [ -e "$f" ] && sed "${e#;}" "$f" > "$t/scalable/places/${f##*/}"; done; fi; '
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
      command = ["sh", "-c", root.scanScript, "sh", root.path]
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
    const res = p.map((c, i) => "*color" + i + ": " + c).concat(["*background: " + p[0], "*foreground: " + p[7],
                                                                "slock.init: " + p[0], "slock.input: " + accent, "slock.text: " + p[7],
                                                                // always written: a merge never drops an older value
                                                                "dwm.selbordercolor: " + (bc === "accent" ? accent : /^#[0-9a-f]{6}$/i.test(bc) ? bc : p[8])])
    const kitty = p.map((c, i) => "color" + i + " " + c).concat(["background " + p[0], "foreground " + p[7], "cursor " + p[7],
                                                              "selection_background " + accent, "selection_foreground " + p[0]])
    // kitty reloads its config on USR1 (safely, unlike st); only when the colours changed
    // xrdb only when it lacks one of these lines: every merge makes dwm reload its colours (and refocus)
    Quickshell.execDetached(["sh", "-c", 'mkdir -p ~/.cache/loom; '
                             // one at a time: browsing wallpapers starts the next before this one ends
                             + 'exec 9> ~/.cache/loom/lock; flock 9; (shift 4; f=$1; shift; exec sh -c "$f" sh "$@") & '
                             + 'x="$HOME/.cache/loom/xrdb"; printf "%s\\n" "$1" > "$x"; '
                             + '[ "$(xrdb -query | sed "s/:\t/: /" | grep -cxFf "$x")" = "$(wc -l < "$x")" ] || xrdb -merge "$x"; '
                             + 'a="$HOME/.cache/loom/gtk-accent.css"; g=; [ "$(cat "$a" 2>/dev/null)" = "@define-color accent_color $4;" ] || { printf "@define-color accent_color %s;\\n" "$4" > "$a"; g=1; }; '
                             + 'k="$HOME/.config/kitty/loom-colors.conf"; if [ "$(cat "$k" 2>/dev/null)" != "$2" ]; then '
                             + 'mkdir -p "${k%/*}" && printf "%s\\n" "$2" > "$k" && pkill -USR1 -x kitty; fi; '
                             + 'w="$HOME/.cache/loom/wal.json"; if [ "$(cat "$w" 2>/dev/null)" != "$3" ]; then printf "%s\n" "$3" > "$w"; g=1; '
                             + 'if command -v wal >/dev/null; then wal -f "$w" -n -s -t -e -q; '
                             // pywal16's fish colours as universal variables: fish hands them to every open fish
                             + '! command -v fish >/dev/null || fish -c "string replace \\"set \\" \\"set -U \\" < ~/.cache/wal/colors.fish | source"; '
                             // apps that read a theme only from their own folder, once the app is set up; copied, not linked:
                             // vesktop reloads a theme when its themes folder changes, and a link's target changes elsewhere
                             + 'for l in vesktop/themes/pywal-vencord.theme.css btop/themes/btopwal.theme; do d="$HOME/.config/${l%/*}"; '
                             + '[ ! -d "${d%/*}" ] || { mkdir -p "$d" && cp --remove-destination ~/.cache/wal/"${l##*/}" "$d/"; }; done; else mkdir -p ~/.cache/wal && cp "$w" ~/.cache/wal/colors.json; fi; '
                             + '! command -v pywalfox >/dev/null || pywalfox update; fi; '
                             // GTK rereads a theme, and icons sooner than 5 s, only when its name changes: open apps (Thunar)
                             // recolour when xsettingsd switches between two names for the same theme, the folders written by then
                             + 'wait; [ -z "$g" ] || { d="$HOME/.local/share"; ln -sfn Loom "$d/themes/Loom-b"; ln -sfn Reversal-Loom "$d/icons/Reversal-Loom-b"; '
                             + 'x="$HOME/.cache/loom/xsettingsd"; grep -q Loom-b "$x" 2>/dev/null && b= || b=-b; { echo "Net/ThemeName \\"Loom$b\\""; '
                             + '! grep -qx "gtk-icon-theme-name=Reversal-Loom" "$HOME/.config/gtk-3.0/settings.ini" || echo "Net/IconThemeName \\"Reversal-Loom$b\\""; } > "$x"; '
                             + 'pkill -HUP -x xsettingsd; }',
                             "sh", res.join("\n"), kitty.join("\n"), wal, accent, folderScript, "/usr/share/icons/Reversal/places/scalable"].concat(Lib.folderShades(accent)))
  }
}
