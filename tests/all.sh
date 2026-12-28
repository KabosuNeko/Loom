#!/bin/sh
# Every check, for local use and CI. Stops at the first failure.
set -eu
cd "$(dirname "$0")/.."

sh tests/lint-shell.sh        # qmlformat syntax + duplicate bindings: a live shell refuses to reload on these
node tests/shell.test.js      # lib/ JS, pages and IPC named by keys and buttons exist
node tests/dwm.test.js        # dwm.js, battery.js, layouts in sync with config.def.h
sh tests/patches.test.sh      # Suckless patches still match the tree
sh tests/autostart.test.sh
sh tests/term.test.sh         # loom-term's flags per terminal
sh tests/settings.test.sh     # a settings.json that does not parse is never overwritten (runs qs offscreen)
sh tests/display.test.sh      # leaving Settings > Display before Keep reverts; Keep saves what was applied (qs offscreen)
sh tests/pages.test.sh        # panels and Settings pages with stand-ins for the network and tools they use (qs offscreen)
bash tests/lock.test.sh       # loom-lock retries a lock a menu blocked or a kill ended, and lets suspend go on once locked
sh tests/dwm.test.sh          # a bar stays under a fullscreen window, the scratchpad shows when picked
sh tests/slock.test.sh        # slock's power buttons ask first, and never end the lock; no X error does
sh tests/link.test.sh         # the files Settings writes are copies: a picked font leaves the repo clean
bash tests/install.test.sh     # install.sh twice in a temporary home: the user's Firefox files are kept
sh tests/capture.test.sh      # screenshots and recordings never overwrite an earlier file
sh tests/apply.test.sh        # loom-picom, -pointers, -gtk, -windows, -clip-image, -thumbs and -colors, with stand-ins for what they call
shellcheck -S warning -e SC1090 install.sh home/.local/bin/* home/.xinitrc tests/*.sh
echo "all checks passed"
