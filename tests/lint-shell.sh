#!/bin/sh
# Fails on QML that a running shell would silently refuse to reload:
# syntax errors (qmlformat) and duplicate property bindings (qmllint).
set -u
dir=$(dirname "$0")/../home/.config/loom-shell
bin=/usr/lib/qt6/bin
fail=0
for f in "$dir"/*.qml; do
    "$bin/qmlformat" "$f" >/dev/null 2>&1 || { echo "syntax: $f" >&2; fail=1; }
done
if "$bin/qmllint" "$dir"/*.qml 2>&1 | grep "duplicate-property-binding" >&2; then fail=1; fi
[ "$fail" = 0 ] && echo "loom-shell: lint ok"
exit "$fail"
