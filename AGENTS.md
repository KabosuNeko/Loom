# AGENTS.md

Loom is an Arch Linux desktop: dwm 6.8 (patched) on X11 (XLibre), slock, and loom-shell, a Quickshell (QML)
shell for the bar, panels, launcher and settings. The shell runs on dux-qt-runtime, a Quickshell fork with the same
QML and IPC; that is only a library, so `loom-link` builds the command everything calls, `~/.local/bin/qs`.
Read this before changing anything; README.md says what the parts do for a user.

## The rule

The best code is the code never written. Solve the whole task with the least new code:

1. Does it need to exist? Skip options and flexibility nobody asked for.
2. Already in the repo? Use it the way the surrounding code does (a component, a service, a lib function).
3. A platform feature, Qt/Quickshell type or installed tool? Use it. No new dependency for a few lines.
4. Otherwise the minimum that works, finished everywhere it reaches (callers, tests, README).

Delete dead code, stale comments and files you make obsolete in the same change. A deliberate limit gets a
`shortcut: <the limit>, <when to upgrade>` comment; `git grep "shortcut:"` lists them.

## Layout

```
home/                 stowed into ~ (stow --restow --no-folding -t ~ home); ~/.config/loom-shell is one
                      folder link here, made by loom-link, which also copies the files Settings
                      writes to; stow skips them all (home/.stow-local-ignore)
  .config/loom-shell/ the shell; QML imports a folder as `import qs.<folder>`
    shell.qml         the bar per screen, panel loaders, every IPC target
    services/         singletons, no UI (Settings, Theme, Scheme, Session, Panels, Dwm, ...)
    components/       shared controls (T, Button, Toggle, Slider, Range, Select, Field, Setting, Rail, Press, Overlay, ...)
    bar/ windows/     the bar; top-level panels and popups
    controlcenter/    Cc<Name>.qml pages, loaded by file name (some reused in Settings)
    settings/         Set<Name>.qml pages, loaded by file name
    lib/              pure JS, no QML: tested with node
  .local/bin/         loom-* helpers, screenshot, recorder (POSIX sh)
  .xinitrc            the session: env, picom, the shell, autostart, xss-lock, dwm
Suckless/dwm, slock   C sources; patches/*.diff are regenerated from the tree (tests/patches.test.sh checks)
firefox/              userChrome.css, userContent.css, user.js; install.sh links them into every profile
install.sh pkg.txt    first install; loom-update for later updates
tests/                run by CI (.github/workflows/tests.yml) on every pull request and push to main
```

Where a change goes:

- A user setting: a property in `services/Settings.qml`, the control on its `settings/Set<Name>.qml` page,
  and the code that applies it in `services/Session.qml` (debounced, one idempotent command).
- A page: its `{ id, icon, name }` in the `pages` list of `windows/ControlCenter.qml` or `windows/SettingsWindow.qml`
  and a `Cc<Name>.qml` / `Set<Name>.qml` file; tests check that every page and IPC call named anywhere exists.
- A shortcut: dwm's `config.def.h` calls the shell with `LOOM("<target>", "<fn>")`, the target's function
  lives in `shell.qml`. Touchpad gestures (`home/.config/touchegg/touchegg.conf`) call the same IPC.
- Colours: `services/Scheme.qml` picks them, `loom-colors` is the only writer (xrdb, kitty, fish, pywal16 templates, pywalfox).
- Shell longer than a line or two goes in a `.local/bin/loom-*` script, where shellcheck and tests see it, not in a QML string.
- Logic worth testing goes in `lib/*.js` as plain functions, with asserts in `tests/*.test.js`.

## Checks

Run from the repo root before saying something is done:

```
sh tests/all.sh        # every check CI runs, except building dwm and slock; stops at the first failure
```

A new test goes in `tests/all.sh`, which is the only list: CI calls it too.

After changing QML, lint it too, from the repo root:

```
~/.agents/skills/quickshell/scripts/quickshell-qmllint --root "$PWD/home/.config/loom-shell"
```

The script belongs to omochi's quickshell skill, which CI does not have, so it stays out of `tests/all.sh`. On a
machine without it, skip it and say it was not run. It always exits non-zero for now: about 288 old warnings remain,
mostly `[unqualified]`. Ignore the exit code, compare the output before and after your change, and fix only new
warnings in files you touched. "PanelWindow is not creatable" and "Type margins ... not resolved" are false alarms.

The live shell hot-reloads every saved file (~/.config/loom-shell is this folder). After a change, read its log
(`/run/user/$(id -u)/quickshell/by-pid/$(pgrep -x qs | head -1)/log.log`; not the newest log, which an offscreen test run may own) for ERROR lines, and look at UI changes:
open panels with `qs ipc -p ~/.config/loom-shell call <target> <fn>` (`qs ipc ... show` lists them) and
screenshot with `import -window root`. On a reload error Quickshell keeps the previous config running.

## Working on a live session

This repo is usually edited on the machine running it. Do not break the user's session:

- No synthetic input into the real display (xdotool key/click/type). Use IPC, xprop root properties
  (`_DWM_VIEW`, `_DWM_SETLAYOUT`, `_DWM_ACTIVATE`) or an offscreen test (`QT_QPA_PLATFORM=offscreen`,
  `/usr/lib/qt6/bin/qmltestrunner`) instead.
- Never `pkill -USR1 st`: it kills st. kitty reloads its config on USR1, st does not.
- Restarting the shell: check `loginctl show-session <id> -p LockedHint` is `no` first, stop it with
  `pkill -x qs` (never `pkill -f` with a pattern your own command line contains), start it again from ~
  with dwm's environment, not your own terminal's (apps opened from the shell inherit it, `SHELL` included):
  `xargs -0 -a /proc/$(pgrep -xo dwm)/environ sh -c 'exec env -i "$@" setsid -f qs -n -d -p "$HOME/.config/loom-shell"' sh </dev/null >/dev/null 2>&1`.
- Do not restart dwm or kill user apps (Firefox). dwm applies its own rebuild with Super+Escape (`loom-dwm-apply`).
- slock is setuid root: building is fine, installing needs the user's `sudo make install`. Never run slock
  to test it: it locks the screen. Render its drawing off-screen instead.
- Commit only when asked; never push without being asked.

## Style

- QML: 2 spaces, bindings over imperative updates, `Settings.s.<key>` for settings, `Theme.*` for every colour and size.
  Shared controls take keyboard focus through `Press`/`FocusRing`; keep pages reachable by keys (`lib/nav.js`).
- Shell scripts: POSIX sh unless bash is needed, `set -u`, quote everything, pass values to `sh -c` as arguments.
- Comments say why, in one line where possible. No banners, no history ("used to", "old ..."), no restating code.
- ASCII punctuation in code and docs; Nerd Font glyphs only where the UI shows them.
- No images, videos or other binaries in git: every clone carries them forever. README media are
  dragged into a GitHub issue or the web editor and linked by their `user-attachments` URL.
- User data stays private: no personal names, emails or paths in code; settings live in ~/.local/state, not the repo.
