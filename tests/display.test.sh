#!/bin/sh
# sh tests/display.test.sh: Keep saves the layout that was applied, whatever was picked since;
# leaving the Display page before Keep puts the old layout back
set -eu
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir -p "$t/cfg" "$t/home/.local/state/loom-shell" "$t/bin"
for d in services lib components settings; do cp -R "home/.config/loom-shell/$d" "$t/cfg/"; done
echo '{}' > "$t/home/.local/state/loom-shell/settings.json"
cat > "$t/bin/xrandr" <<SH
#!/bin/sh
[ "\$1" = --query ] || { echo "\$*" >> "$t/ran"; exit; }
printf 'HDMI-1 connected primary 1920x1080+0+0 (normal) 1mm x 1mm\n   1920x1080     60.00*+\n   1280x720      60.00\n'
SH
printf '#!/bin/sh\n' > "$t/bin/brightnessctl"
chmod +x "$t"/bin/*
cat > "$t/cfg/shell.qml" <<'QML'
import QtQuick
import Quickshell
import qs.components
import qs.services
ShellRoot {
  Loader { id: page; source: "settings/SetDisplay.qml" }
  function apply() { page.item.set("HDMI-1", "mode", "1280x720"); page.item.apply() }
  Timer { interval: 1000; running: true; onTriggered: { apply(); page.item.set("HDMI-1", "rotation", "left"); page.item.keep() } }
  Timer { interval: 2000; running: true; onTriggered: apply() }
  Timer { interval: 2500; running: true; onTriggered: page.source = "" }
  Timer { interval: 3500; running: true; onTriggered: Qt.quit() }
}
QML
HOME="$t/home" XDG_RUNTIME_DIR="$t" PATH="$t/bin:$PATH" QT_QPA_PLATFORM=offscreen timeout 20 qs -p "$t/cfg" > "$t/log" 2>&1 || true
fail() { echo "display: $1"; cat "$t/ran" "$t/log"; exit 1; }

tr -d ' \n' < "$t/home/.local/state/loom-shell/settings.json" | grep -q '"--mode","1280x720","--rate","60.00","--rotate","normal"' \
	|| fail "Keep did not save the layout that was applied"
[ "$(grep -c 1280x720 "$t/ran")" -eq 2 ] || fail "Apply did not run xrandr"
tail -n 1 "$t/ran" | grep -q -- "--mode 1920x1080" || fail "the old layout did not come back after the page was left"
echo "display: ok"
