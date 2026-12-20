#!/bin/bash
# bash tests/lock.test.sh: loom-lock tries again when slock could not lock, and holds suspend back only until it has
set -eu
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir "$t/bin"
# gives up once, as with a menu open, then locks for 3 s
printf '#!/bin/sh\necho x >> "%s/tries"\n[ "$(wc -l < "%s/tries")" -gt 1 ] || exit 1\nsleep 3\n' "$t" "$t" > "$t/bin/slock"
printf '#!/bin/sh\n' > "$t/bin/xset"
chmod +x "$t"/bin/*
start=$SECONDS
mkfifo "$t/held"
(exec {fd}>"$t/held"; HOME="$t" XSS_SLEEP_LOCK_FD=$fd PATH="$t/bin:$PATH" exec home/.local/bin/loom-lock) &
# ends once nothing holds the other side
cat "$t/held"
held=$((SECONDS - start))
wait $!
{ [ "$held" -ge 1 ] && [ "$held" -le 2 ]; } || { echo "lock: suspend held back for $held s"; exit 1; }
[ "$(wc -l < "$t/tries")" -eq 2 ] || { echo "lock: slock ran $(wc -l < "$t/tries") times, not 2"; exit 1; }
[ $((SECONDS - start)) -ge 4 ] || { echo "lock: ended before slock did"; exit 1; }
echo "lock: ok"
