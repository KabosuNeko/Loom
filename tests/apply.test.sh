#!/bin/sh
# sh tests/apply.test.sh: loom-picom puts the values of Settings in a copy of picom.conf, loom-pointers tells a touchpad from
# a mouse, loom-gtk edits settings.ini, loom-windows prints what lib/dwm.js reads,
# loom-clip-image and loom-thumbs name files by md5, loom-colors tells an app only about colours that changed
set -eu
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir -p "$t/bin" "$t/home/.config/picom" "$t/home/.config/gtk-3.0" "$t/home/.local/share/themes" "$t/home/.local/share/icons"
fail() { echo "apply: $1"; exit 1; }
run() { script=$1; shift; HOME="$t/home" PATH="$t/bin:/usr/bin:/bin" "home/.local/bin/$script" "$@"; }
# each stand-in logs its call
for c in picom pkill pgrep fish pywalfox wal; do printf '#!/bin/sh\necho "%s $*" >> "%s/ran"\n' "$c" "$t" > "$t/bin/$c"; done
printf '#!/bin/sh\n[ "$1" = -query ] || echo "xrdb $*" >> "%s/ran"\n' "$t" > "$t/bin/xrdb"
cat > "$t/bin/xinput" <<SH
#!/bin/sh
case \$1 in
    list) printf '4\n5\n' ;;
    list-props) [ "\$2" = 4 ] || echo 'libinput Tapping Enabled (300): 1' ;;
    # an older libinput: two values for the profile
    set-prop) echo "\$*" >> "$t/ran"; case "\$*" in *"Accel Profile Enabled 0 1 0") exit 1 ;; esac ;;
esac
SH
cat > "$t/bin/xprop" <<'SH'
#!/bin/sh
[ "$1" = -root ] && { echo '_NET_CLIENT_LIST(WINDOW): window id # 0x1a, 0x2b'; exit; }
[ "$2" = 0x1a ] && printf '_NET_WM_DESKTOP(CARDINAL) = 2\nWM_CLASS(STRING) = "kitty", "kitty"\n_NET_WM_NAME(UTF8_STRING) = "a = "b""\nWM_NAME(STRING) = "x"\n'
[ "$2" = 0x2b ] && printf '_NET_WM_DESKTOP:  not found.\nWM_CLASS(STRING) = "a", "B"\nWM_NAME(STRING) = "old"\n'
SH
chmod +x "$t"/bin/*
: > "$t/ran"

cp home/.config/picom/picom.conf "$t/home/.config/picom/"
copy="$t/home/.local/state/loom-shell/picom.conf"
run loom-picom true false true false 7 0.95 0.80 "    { match = \"class_g = 'mpv'\"; opacity = 0.50; },
"
for l in 'shadow = false;' 'blur-background = true;' 'fading = false;' 'corner-radius = 7;'; do grep -qx "$l" "$copy" || fail "picom.conf lacks $l"; done
grep -q 'match = "focused"; opacity = 0.95;' "$copy" || fail "focused opacity"
grep -q 'match = "!focused"; opacity = 0.80;' "$copy" || fail "other windows' opacity"
grep -A1 'per-app opacity' "$copy" | grep -q "'mpv'" || fail "an app's own opacity"
grep -qxF "picom --config $copy" "$t/ran" || fail "picom was not started"
# last, so no opacity from Settings shows the windows behind the lock
grep 'match = ' "$copy" | tail -n1 | grep -q "class_g = 'slock'.*opacity = 1.0" || fail "the lock screen is see-through"
: > "$t/ran"
run loom-picom true true true true 0 1 1 "" start
[ ! -s "$t/ran" ] || fail "a login with a fresh copy restarted picom"
run loom-picom false true true true 0 1 1 ""
grep -qx "pkill -x picom" "$t/ran" || fail "off did not stop picom"

: > "$t/ran"
run loom-pointers speed=0.5 "flat=0 1 0" pad_speed=0.2 natural=1 "click=0 1"
grep -qx "set-prop 4 libinput Accel Speed 0.5" "$t/ran" || fail "mouse speed"
grep -qx "set-prop 4 libinput Natural Scrolling Enabled 0" "$t/ran" || fail "a mouse wheel was turned round"
grep -qx "set-prop 4 libinput Accel Profile Enabled 0 1" "$t/ran" || fail "two-value profile"
grep -qx "set-prop 5 libinput Accel Speed 0.2" "$t/ran" || fail "touchpad speed"
grep -qx "set-prop 5 libinput Natural Scrolling Enabled 1" "$t/ran" || fail "touchpad scrolling"
grep -qx "set-prop 5 libinput Click Method Enabled 0 1" "$t/ran" || fail "click method"
run loom-pointers touchpad || fail "the touchpad was not found"

ini="$t/home/.config/gtk-3.0/settings.ini"
printf '[Settings]\ngtk-font-name=Old 10\n' > "$ini"
run loom-gtk "" gtk-font-name "New 12" gtk-cursor-theme-size 32
[ "$(cat "$ini")" = "$(printf '[Settings]\ngtk-font-name=New 12\ngtk-cursor-theme-size=32')" ] || fail "settings.ini: $(cat "$ini")"
grep -qx "gtk-font-name=New 12" "$t/home/.config/gtk-4.0/settings.ini" || fail "GTK 4 was left out"

[ "$(run loom-windows)" = "$(printf '0x1a\t2\tkitty\ta = "b"\n0x2b\t\tB\told')" ] || fail "window list: $(run loom-windows)"

# a clipboard with $t/clip, a png
cat > "$t/bin/xclip" <<SH
#!/bin/sh
case \$* in *TARGETS) printf 'TIMESTAMP\nimage/bmp\nimage/png\n' ;; *image/png) cat "$t/clip" ;; *) exit 1 ;; esac
SH
printf '#!/bin/sh\necho "$1" >> "%s/ran"\nfor f; do :; done\necho jpg > "$f"\n' "$t" > "$t/bin/magick"
chmod +x "$t/bin/xclip" "$t/bin/magick"
echo picture > "$t/clip"
for _ in 1 2; do [ "$(run loom-clip-image "$t/pics")" = "$t/pics/$(md5sum < "$t/clip" | cut -d' ' -f1).png" ] || fail "the clipboard's picture"; done
[ "$(stat -c %a "$t/pics")" = 700 ] || fail "others can read the clipboard's pictures"
: > "$t/clip"
[ -z "$(run loom-clip-image "$t/pics")" ] || fail "an empty picture was kept"
[ "$(ls "$t/pics" | wc -l)" = 1 ] || fail "a copied picture left files behind: $(ls "$t/pics")"
printf '#!/bin/sh\necho UTF8_STRING\n' > "$t/bin/xclip"
[ -z "$(run loom-clip-image "$t/pics" || echo failed)" ] || fail "a clipboard without a picture"

mkdir "$t/walls"; : > "$t/walls/a b.JPG"; : > "$t/walls/c.webp"; : > "$t/walls/notes.txt"
thumbs() { : > "$t/ran"; sleep 0.05; run loom-thumbs "$t/thumbs" "$t/walls"; sort "$t/ran"; }
[ "$(thumbs)" = "$(printf '%s\n' "$t/walls/a b.JPG[0]" "$t/walls/c.webp[0]")" ] || fail "thumbnails: $(cat "$t/ran")"
[ -s "$t/thumbs/$(printf %s "$t/walls/c.webp" | md5sum | cut -d' ' -f1).jpg" ] || fail "a thumbnail's name"
[ -z "$(thumbs)" ] || fail "thumbnails were made again"
echo new > "$t/new"; touch -d @1 "$t/new"; mv "$t/new" "$t/walls/c.webp"
[ "$(thumbs)" = "$t/walls/c.webp[0]" ] || fail "a replaced picture kept its old thumbnail"

apply() { : > "$t/ran"; run loom-colors apply "dwm.x: 1" "$1" '{"c": 1}' "#aabbcc"; }
mkdir -p "$t/home/.cache/wal"; : > "$t/home/.cache/wal/colors.fish"; : > "$t/home/.config/gtk-3.0/settings.ini"
apply "color0 #000000"
for c in xrdb wal fish pywalfox "pkill -USR1 -x kitty" "pkill -HUP -x xsettingsd"; do grep -q "^$c" "$t/ran" || fail "$c did not hear of new colours"; done
grep -qx "color0 #000000" "$t/home/.config/kitty/loom-colors.conf" || fail "kitty's colours"
apply "color0 #000000"
grep -qE '^(wal|fish|pywalfox|pkill)' "$t/ran" && fail "the same colours were handed out again"
apply "color0 #111111"
grep -q "USR1 -x kitty" "$t/ran" || fail "kitty did not hear of a change"

# at login the shell's merges and loom-colors' run at once: each reads the whole database and writes it back
merge=$(sed -n "s/^  function xrdb(.*{ sh('\\(.*\\)', .*/\\1/p" home/.config/loom-shell/services/Session.qml | sed 's/\\\\n/\\n/')
[ -n "$merge" ] || fail "Session.qml's xrdb command was not found"
cat > "$t/bin/xrdb" <<SH
#!/bin/sh
[ "\$1" = -query ] && exec cat "$t/db"
for f; do :; done
[ -f "\$f" ] || f=-
new=\$(cat "$t/db" "\$f"); sleep 0.1; echo "\$new" > "$t/db"
SH
: > "$t/db"
for l in "Xft.dpi: 96" "slock.blur: 3" "dwm.mfact: 0.5"; do HOME="$t/home" PATH="$t/bin:/usr/bin:/bin" sh -c "$merge" sh "$l" & done
apply "color0 #111111"
wait
[ "$(grep -c : "$t/db")" = 4 ] || fail "merges at once lost some: $(cat "$t/db")"
echo "apply: ok"
