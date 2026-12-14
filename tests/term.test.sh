#!/bin/sh
# sh tests/term.test.sh: loom-term gives each terminal its own flags, and falls back to kitty
set -eu
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir -p "$t/bin" "$t/home/.local/state/loom-shell"
for b in kitty alacritty wezterm st xterm foot; do printf '#!/bin/sh\nprintf "%%s|" %s "$@"\n' "$b" > "$t/bin/$b"; chmod +x "$t/bin/$b"; done
run() { printf %s "$1" > "$t/home/.local/state/loom-shell/terminal"; shift; HOME="$t/home" PATH="$t/bin:/usr/bin:/bin" sh home/.local/bin/loom-term "$@"; }
check() { [ "$1" = "$2" ] || { echo "got $1, want $2"; exit 1; }; }
check "$(run kitty)" "kitty|-1|"
check "$(run kitty -t "my pad" htop -d 5)" "kitty|-1|--title|my pad|htop|-d|5|"
check "$(run kitty -c anpan anpan -- url)" "kitty|--class|anpan|anpan|--|url|"
check "$(run alacritty -t T htop)" "alacritty|--title|T|-e|htop|"
check "$(run wezterm -c C htop)" "wezterm|start|--class|C|--|htop|"
check "$(run st -t T)" "kitty|-1|--title|T|"
check "$(run xterm -c C sh -c 'a b')" "xterm|-class|C|-e|sh|-c|a b|"
check "$(run no-such-term htop)" "kitty|-1|htop|"
check "$(run foot htop)" "kitty|-1|htop|"
echo "loom-term: ok"
