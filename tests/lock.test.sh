#!/bin/bash
# bash tests/lock.test.sh: loom-lock tries again when slock could not lock or was killed, and holds suspend back only until it has
set -eu
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir "$t/bin"
# gives up once, is killed once, then takes 1 s to lock, runs its command as slock does, and unlocks 3 s later
cat > "$t/bin/slock" <<SH
#!/bin/sh
echo x >> "$t/tries"
case \$(wc -l < "$t/tries") in
    1) exit 1 ;;
    2) kill -KILL \$\$ ;;
esac
sleep 1
"\$@"
sleep 3
SH
printf '#!/bin/sh\n' > "$t/bin/xset"
chmod +x "$t"/bin/*
start=$SECONDS
mkfifo "$t/held"
(exec {fd}>"$t/held"; HOME="$t" XSS_SLEEP_LOCK_FD=$fd PATH="$t/bin:$PATH" exec home/.local/bin/loom-lock) &
# ends once nothing holds the other side
cat "$t/held"
held=$((SECONDS - start))
wait $!
{ [ "$held" -ge 4 ] && [ "$held" -le 5 ]; } || { echo "lock: suspend held back for $held s"; exit 1; }
[ "$(wc -l < "$t/tries")" -eq 3 ] || { echo "lock: slock ran $(wc -l < "$t/tries") times, not 3"; exit 1; }
[ $((SECONDS - start)) -ge 6 ] || { echo "lock: ended before slock did"; exit 1; }

# no slock to run, or no X left: once, then done
once() {
    : > "$t/tries"
    printf '#!/bin/sh\necho x >> "%s/tries"\n%s\n' "$t" "$1" > "$t/bin/slock"
    HOME="$t" PATH="$t/bin:$PATH" timeout 5 home/.local/bin/loom-lock || { echo "lock: did not end after '$1'"; exit 1; }
    [ "$(wc -l < "$t/tries")" -eq 1 ] || { echo "lock: tried again after '$1'"; exit 1; }
}
once "exit 126"
once "exit 127"
printf '#!/bin/sh\nexit 1\n' > "$t/bin/xset"
once 'kill -KILL $$'
echo "lock: ok"
