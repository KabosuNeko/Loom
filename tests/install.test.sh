#!/bin/bash
# bash tests/install.test.sh: install.sh run twice in a temporary home keeps every userChrome.css it finds, and gets
# past the laptop extras on a machine without a battery
set -eu
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
prof="$t/.mozilla/firefox/p"
mkdir -p "$t/bin" "$prof/chrome"
printf '[Profile0]\nPath=p\n' > "$t/.mozilla/firefox/profiles.ini"
# nothing here may reach the system: every question but those two is answered no
for c in sudo yay curl make pacman systemctl gsettings xfconf-query pywalfox; do printf '#!/bin/sh\necho "install: %s was called" >&2\nexit 1\n' "$c" > "$t/bin/$c"; done
printf '#!/bin/sh\ncase "$*" in *BAT*) exit 2 ;; esac\nexec /usr/bin/ls "$@"\n' > "$t/bin/ls"
chmod +x "$t"/bin/*
# read prints no question without a terminal: the answers go by a bash function in its place
run() {
    # shellcheck disable=SC2016
    HOME="$t" PATH="$t/bin:/usr/bin:/bin" bash -c '
        read() {
            [ "$2" = -p ] || { builtin read "$@"; return; }
            case $3 in *"laptop extras"*|*"Firefox theme"*) a=y ;; *) a=n ;; esac
        }
        . "$1"' ./install.sh "$PWD/install.sh" >"$t/log" 2>&1 || { cat "$t/log"; echo "install: stopped early"; exit 1; }
}
echo first > "$prof/chrome/userChrome.css"
run
[ -L "$prof/chrome/userChrome.css" ] || { echo "install: the theme was not linked"; exit 1; }
rm "$prof/chrome/userChrome.css"
echo second > "$prof/chrome/userChrome.css"
run
[ "$(cat "$prof"/chrome/userChrome.css.bak* | sort | tr '\n' ' ')" = "first second " ] || { echo "install: a kept userChrome.css was overwritten"; exit 1; }
echo "install: ok"
