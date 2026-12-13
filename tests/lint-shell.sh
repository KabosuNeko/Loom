#!/bin/sh
# Fails on QML that a running shell would silently refuse to reload:
# syntax errors (qmlformat), duplicate property bindings (qmllint) and duplicate signal handlers.
set -u
dir=$(dirname "$0")/../home/.config/loom-shell
bin=/usr/lib/qt6/bin
fail=0
bad=$(find "$dir" -name "*.qml" -exec sh -c '"$1" "$2" >/dev/null 2>&1 || echo "syntax: $2"' sh "$bin/qmlformat" {} \;)
[ -z "$bad" ] || { echo "$bad" >&2; fail=1; }
if find "$dir" -name "*.qml" -exec "$bin/qmllint" {} + 2>&1 | grep "duplicate-property-binding" >&2; then fail=1; fi
# a signal handler given twice in one object: qmllint lets it pass, the shell refuses the file.
# shortcut: objects told apart by the 2-space indentation, upgrade if a file is ever indented otherwise
dup=$(find "$dir" -name "*.qml" -exec awk '
  FNR == 1 { delete obj; delete seen }
  match($0, /^ */) && /\{ *$/ { obj[RLENGTH + 2] = FNR }
  match($0, /^ *((Component|Keys)\.)?on[A-Z][A-Za-z]*:/) {
    i = match($0, /[^ ]/) - 1; name = $0; sub(/^ */, "", name); sub(/:.*/, "", name)
    k = obj[i] SUBSEP name
    if (k in seen) print FILENAME ":" FNR ": " name " again (first at " seen[k] ")"; else seen[k] = FNR
  }' {} +)
[ -z "$dup" ] || { echo "$dup" >&2; fail=1; }
[ "$fail" = 0 ] && echo "loom-shell: lint ok"
exit "$fail"
