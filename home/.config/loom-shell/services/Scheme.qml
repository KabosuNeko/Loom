pragma Singleton
import QtQuick
import Quickshell
import "../lib/palette.js" as Lib

// The session palette from the wallpaper's dominant colours (ColorQuantizer), or a fixed theme (Settings.s.theme):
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

  ColorQuantizer {
    id: quantizer
    readonly property string path: root.preview || Settings.s.wallpaper
    source: path !== "" ? Qt.url("file://" + path.split("/").map(encodeURIComponent).join("/")) : ""
    depth: 4
    rescaleSize: 128
    onColorsChanged: root.update()
  }

  function update() {
    const t = Lib.themes[theme]
    const p = t ? t.colors : Lib.palette(quantizer.colors.map(c => ({ r: c.r, g: c.g, b: c.b })))
    if (p.length !== 16) return
    colors = p
    accent = t ? t.accent : p[1]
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
    const res = p.map((c, i) => "*color" + i + ": " + c).concat(["*background: " + p[0], "*foreground: " + p[7],
                                                                "slock.init: " + p[0], "slock.input: " + accent, "slock.text: " + p[7]])
    const fish = p.map((c, i) => "set color" + i + " '" + c + "'").concat(["set background '" + p[0] + "'", "set foreground '" + p[7] + "'"])
    const kitty = p.map((c, i) => "color" + i + " " + c).concat(["background " + p[0], "foreground " + p[7], "cursor " + p[7],
                                                              "selection_background " + accent, "selection_foreground " + p[0]])
    // kitty reloads its config on USR1 (safely, unlike st); only when the colours changed
    // xrdb only when it lacks one of these lines: every merge makes dwm reload its colours (and refocus)
    Quickshell.execDetached(["sh", "-c", 'mkdir -p ~/.cache/loom; x="$HOME/.cache/loom/xrdb"; printf "%s\\n" "$1" > "$x"; '
                             + '[ "$(xrdb -query | sed "s/:\t/: /" | grep -cxFf "$x")" = "$(wc -l < "$x")" ] || xrdb -merge "$x"; '
                             + 'printf "%s\\n" "$2" > ~/.cache/loom/colors.fish; '
                             + 'k="$HOME/.config/kitty/loom-colors.conf"; if [ "$(cat "$k" 2>/dev/null)" != "$3" ]; then '
                             + 'mkdir -p "${k%/*}" && printf "%s\\n" "$3" > "$k" && pkill -USR1 -x kitty; fi; '
                             + 'w="$HOME/.cache/loom/wal.json"; if [ "$(cat "$w" 2>/dev/null)" != "$4" ]; then printf "%s\n" "$4" > "$w"; '
                             + 'if command -v wal >/dev/null; then wal -f "$w" -n -s -t -e -q; '
                             // apps that read a theme only from their own folder, linked when the app is set up
                             + 'for l in vesktop/themes/pywal-vencord.theme.css btop/themes/btopwal.theme; do d="$HOME/.config/${l%/*}"; '
                             + '[ ! -d "${d%/*}" ] || { mkdir -p "$d" && ln -sf ~/.cache/wal/"${l##*/}" "$d/"; }; done; else mkdir -p ~/.cache/wal && cp "$w" ~/.cache/wal/colors.json; fi; '
                             + '! command -v pywalfox >/dev/null || pywalfox update; fi',
                             "sh", res.join("\n"), fish.join("\n"), kitty.join("\n"), wal])
  }
}
