#!/bin/sh
# sh tests/settings.test.sh: a settings.json that does not parse is never overwritten; a good one keeps its values
set -eu
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir -p "$t/cfg" "$t/home/.local/state/loom-shell" "$t/bin"
cp -R home/.config/loom-shell/services home/.config/loom-shell/lib "$t/cfg/"
printf '#!/bin/sh\necho "$*" >> "%s/notes"\n' "$t" > "$t/bin/notify-send"; chmod +x "$t/bin/notify-send"
# the singleton loads when first used: read it, change a setting, quit once the save has run
cat > "$t/cfg/shell.qml" <<'QML'
import QtQuick
import Quickshell
import qs.services
ShellRoot {
  Timer { interval: 500; running: true; onTriggered: Settings.s.popupSeconds = 7 }
  Timer { interval: 2000; running: true; onTriggered: Qt.quit() }
}
QML
f="$t/home/.local/state/loom-shell/settings.json"
run() { HOME="$t/home" PATH="$t/bin:$PATH" QT_QPA_PLATFORM=offscreen timeout 20 qs -p "$t/cfg" >/dev/null 2>&1 || true; }
fail() { echo "settings: $1"; exit 1; }

printf '{\n  "barHeight": 40,\n}\n' > "$f"
run
{ grep -q '"barHeight": 40,$' "$f" && [ "$(wc -l < "$f")" -eq 3 ]; } || fail "a file that does not parse was overwritten"
grep -q "Settings not loaded" "$t/notes" || fail "no notification for a file that does not parse"

printf '{\n  "barHeight": 40\n}\n' > "$f"
run
{ grep -q '"barHeight": 40' "$f" && grep -q '"popupSeconds": 7' "$f"; } || fail "a good file lost a value or a change"
echo "settings: ok"
