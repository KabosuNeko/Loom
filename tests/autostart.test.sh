#!/bin/sh
# sh tests/autostart.test.sh: loom-autostart's override, Hidden and OnlyShowIn rules
set -eu
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir -p "$t/sys" "$t/user/autostart"
d() { printf '[Desktop Entry]\nName=%s\nExec=%s\n%s\n' "$2" "$3" "${4:-}" > "$1"; }
d "$t/sys/a.desktop" A "touch $t/ran-a %U"
d "$t/sys/b.desktop" B "touch $t/ran-b" "Hidden=false"
d "$t/user/autostart/b.desktop" B "touch $t/ran-b" "Hidden=true"
d "$t/sys/c.desktop" C "touch $t/ran-c" "OnlyShowIn=GNOME;"
d "$t/sys/e.desktop" E "touch $t/ran-e" "OnlyShowIn=GNOME;LOOM;"
d "$t/sys/d.desktop" D "touch $t/ran-d" "TryExec=no-such-tool-xyz"
d "$t/sys/picom.desktop" Picom "touch $t/ran-picom"
d "$t/sys/f.desktop" F "touch $t/ran-f-100%% %F"
run() { XDG_CONFIG_HOME="$t/user" LOOM_XDG_AUTOSTART="$t/sys" sh home/.local/bin/loom-autostart "$@"; }
list=$(run --list | sort)
[ "$list" = "$(printf 'a.desktop\tA\ttrue\nb.desktop\tB\tfalse\nd.desktop\tD\ttrue\ne.desktop\tE\ttrue\nf.desktop\tF\ttrue')" ] || { echo "bad list: $list"; exit 1; }
run; sleep 0.3
[ -f "$t/ran-a" ] && [ -f "$t/ran-e" ] && [ -f "$t/ran-f-100%" ] && [ ! -e "$t/ran-b" ] && [ ! -e "$t/ran-c" ] && [ ! -e "$t/ran-d" ] && [ ! -e "$t/ran-picom" ] || { ls "$t"; exit 1; }
echo "loom-autostart: ok"
