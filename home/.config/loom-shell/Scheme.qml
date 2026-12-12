pragma Singleton
import QtQuick
import Quickshell
import "palette.js" as Lib

// The session palette from the wallpaper's dominant colours (no pywal), or a fixed theme (Settings.s.theme):
// the shell reads `colors`, dwm and X clients get *color0..15 (slock its slock.*) through xrdb, fish a colors.fish, kitty loom-colors.conf
Singleton {
  id: root

  property var colors: []
  property string accent: ""
  readonly property var themes: Lib.themes
  readonly property string theme: Settings.s.theme
  // a wallpaper being browsed: recolours the shell only, nothing is written for other programs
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
    if (preview !== "") return
    const res = p.map((c, i) => "*color" + i + ": " + c).concat(["*background: " + p[0], "*foreground: " + p[7],
                                                                "slock.init: " + p[0], "slock.input: " + accent, "slock.text: " + p[7]])
    const fish = p.map((c, i) => "set color" + i + " '" + c + "'").concat(["set background '" + p[0] + "'", "set foreground '" + p[7] + "'"])
    const kitty = p.map((c, i) => "color" + i + " " + c).concat(["background " + p[0], "foreground " + p[7], "cursor " + p[7],
                                                              "selection_background " + accent, "selection_foreground " + p[0]])
    // pywal's colors.json, so pywalfox (and other pywal readers) follow the scheme
    const wal = JSON.stringify({ wallpaper: Wallpaper.current, alpha: "100",
                                 special: { background: p[0], foreground: p[7], cursor: p[7] },
                                 colors: p.reduce((o, c, i) => (o["color" + i] = c, o), {}) }, null, 2)
    // kitty reloads its config on USR1 (safely, unlike st); only when the colours changed
    // xrdb only when it lacks one of these lines: every merge makes dwm reload its colours (and refocus)
    Quickshell.execDetached(["sh", "-c", 'mkdir -p ~/.cache/loom; x="$HOME/.cache/loom/xrdb"; printf "%s\\n" "$1" > "$x"; '
                             + '[ "$(xrdb -query | sed "s/:\t/: /" | grep -cxFf "$x")" = "$(wc -l < "$x")" ] || xrdb -merge "$x"; '
                             + 'printf "%s\\n" "$2" > ~/.cache/loom/colors.fish; '
                             + 'k="$HOME/.config/kitty/loom-colors.conf"; if [ "$(cat "$k" 2>/dev/null)" != "$3" ]; then '
                             + 'mkdir -p "${k%/*}" && printf "%s\\n" "$3" > "$k" && pkill -USR1 -x kitty; fi; '
                             + 'w="$HOME/.cache/wal/colors.json"; if [ "$(cat "$w" 2>/dev/null)" != "$4" ]; then '
                             + 'mkdir -p "${w%/*}" && printf "%s\n" "$4" > "$w" && { ! command -v pywalfox >/dev/null || pywalfox update; }; fi',
                             "sh", res.join("\n"), fish.join("\n"), kitty.join("\n"), wal])
  }
}
