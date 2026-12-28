#!/bin/sh
# sh tests/capture.test.sh: a file name without a time in it never overwrites an earlier screenshot or recording; a failed
# screenshot says so
set -eu
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir -p "$t/home/.local/state/loom-shell" "$t/bin"
printf 'shot_name=same\nshot_clipboard=false\nrec_name=same\n' > "$t/home/.local/state/loom-shell/capture"
# both write the file named last
for c in maim gpu-screen-recorder; do printf '#!/bin/sh\nfor f; do :; done\necho "$$" > "$f"\n' > "$t/bin/$c"; done
for c in xclip notify-send; do printf '#!/bin/sh\n' > "$t/bin/$c"; done
chmod +x "$t"/bin/*
run() { script=$1; shift; HOME="$t/home" XDG_RUNTIME_DIR="$t" PATH="$t/bin:$PATH" sh "home/.local/bin/$script" "$@" >/dev/null 2>&1 || true; }

run screenshot full; run screenshot full; run screenshot full
run recorder; run recorder
[ "$(cd "$t/home/Pictures/Screenshots" && echo *)" = "same-2.png same-3.png same.png" ] || { echo "capture: a screenshot was overwritten"; exit 1; }
[ "$(cd "$t/home/Videos" && echo *)" = "same-2.mp4 same.mp4" ] || { echo "capture: a recording was overwritten"; exit 1; }

printf 'shot_dir=~\nshot_name=home\nshot_clipboard=false\n' > "$t/home/.local/state/loom-shell/capture"
repo=$PWD
(cd "$t/home" && HOME="$t/home" XDG_RUNTIME_DIR="$t" PATH="$t/bin:$PATH" sh "$repo/home/.local/bin/screenshot" full >/dev/null 2>&1) || true
[ -f "$t/home/home.png" ] || { echo "capture: the folder ~ is not the home folder"; exit 1; }

# without anpan a magnet link says what is missing, not that there is no link
printf '#!/bin/sh\necho "$*" >> "%s/notes"\n' "$t" > "$t/bin/notify-send"
PATH="$t/bin" /bin/sh home/.local/bin/loom-grab link "magnet:?xt=1" >/dev/null 2>&1 || true
grep -q "anpan is not installed" "$t/notes" || { echo "capture: a magnet link: $(cat "$t/notes")"; exit 1; }

printf '#!/bin/sh\necho "$*" >> "%s/notes"\n' "$t" > "$t/bin/notify-send"
echo 'shot_dir=/dev/null/no' > "$t/home/.local/state/loom-shell/capture"
run screenshot full
grep -q "Screenshot failed" "$t/notes" || { echo "capture: a failed screenshot says nothing"; exit 1; }
echo "capture: ok"
