pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// One-shot session checks for the System page: failed units, full disks, missing tools,
// the helpers that should be running. Rows: { level: ok|warn|bad, name, detail }.
Singleton {
  id: root

  property var rows: []
  readonly property bool running: proc.running

  function refresh() { if (!proc.running) proc.running = true }

  Process {
    id: proc
    command: ["sh", "-c", `
      row() { printf '%s\\t%s\\t%s\\n' "$1" "$2" "$3"; }
      f=$(systemctl --failed --no-legend --plain 2>/dev/null | awk '{print $1}' | tr '\\n' ' ')
      [ -n "$f" ] && row bad "Failed system services" "$f" || row ok "System services" "none failed"
      f=$(systemctl --user --failed --no-legend --plain 2>/dev/null | awk '{print $1}' | tr '\\n' ' ')
      [ -n "$f" ] && row bad "Failed user services" "$f" || row ok "User services" "none failed"
      df -P / "$HOME" 2>/dev/null | awk 'NR>1 && !seen[$6]++ { u=$5+0; printf "%s\\tDisk %s\\t%s used, %s KiB free\\n", (u>=95?"bad":u>=85?"warn":"ok"), $6, $5, $4 }'
      for t in qs xprop xrdb xset xrandr setxkbmap xinput feh picom xss-lock slock redshift brightnessctl notify-send xclip import maim slop wal gpu-screen-recorder kitty cava checkupdates yay stow; do
        command -v "$t" >/dev/null 2>&1 || miss="$miss $t"
      done
      [ -n "$miss" ] && row warn "Missing tools" "$miss" || row ok "Tools" "all present"
      for p in "$@"; do
        pgrep -x "$p" >/dev/null && row ok "$p" "running" || row warn "$p" "not running"
      done
      pgrep -f 'polkit-(gnome-authentication-agent|kde-authentication-agent|mate-authentication-agent)|lxqt-policykit-agent' >/dev/null \\
        && row ok "Polkit agent" "running" || row bad "Polkit agent" "not running: apps cannot ask for admin rights"
      [ -n "$(swapon --show --noheadings 2>/dev/null)" ] && row ok "Swap" "$(swapon --show=NAME,SIZE --noheadings | tr -s ' ' | tr '\\n' ' ')" \\
        || row warn "Swap" "none: memory running out kills apps instead of slowing down"
      [ "$(timedatectl show -p NTPSynchronized --value 2>/dev/null)" = yes ] && row ok "Clock" "synchronized" \\
        || row warn "Clock" "not synchronized: turn on Set time automatically above"
      # every boot logs some (Xorg's banner, driver chatter): a count, by source, to read with journalctl, not a warning;
      # failed services above are the real trouble
      top=$(journalctl -p 3 -b -q --no-pager -o short-iso 2>/dev/null | awk '/^[0-9][0-9][0-9][0-9]-/ { i = $3; sub(/\\[.*/, "", i); sub(/:$/, "", i); if (i != "") c[i]++ }
        END { for (k in c) printf "%d %s\\n", c[k], k }' | sort -rn | head -n 4 | awk '{ printf "%s%s %s", (NR > 1 ? ", " : ""), $2, $1 }')
      [ -n "$top" ] && row ok "Journal" "errors this boot from $top (journalctl -p 3 -b)" || row ok "Journal" "no errors this boot"
    `, "sh", "picom", "xss-lock", "fcitx5"].concat(Settings.s.nightLight ? ["redshift"] : [])  // redshift runs only while the night light is on
    stdout: StdioCollector {
      onStreamFinished: root.rows = text.split("\n").map(l => l.split("\t")).filter(f => f.length === 3)
        .map(f => ({ level: f[0], name: f[1], detail: f[2].trim() }))
    }
  }
}
