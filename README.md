# Loom

<p><br/></p>
<p align="center">
  <img src="https://github.com/user-attachments/assets/23a0ea7d-eb38-4402-b57d-e5ea6f492a1a" alt="Kumin Logo" style="width: 192px" />
</p>
<p><br/></p>

**A suckless setup that isn't suckmore.**

My personal suckless builds and dwm dots files. This setup is built around **dwm** (dynamic window manager), focusing on minimalism, performance, and a cozy aesthetic.

The bar, control center, notifications, launcher and Settings come from `loom-shell` (`home/.config/loom-shell`), a pure-QML Quickshell config started by `.xinitrc`; dwm here has no bar of its own. Its IPC: `qs ipc -p ~/.config/loom-shell call cc toggle`.

What the shell does without extra daemons:

- **Firefox theme** (`firefox/`): a compact, translucent `userChrome.css` whose colours follow the wallpaper live through pywalfox, and the `user.js` prefs it needs; `install.sh` links them into every Firefox profile.
- **Touchpad gestures** (touchegg, `~/.config/touchegg/touchegg.conf`): three fingers left/right step through tags, up opens the launcher, down the control center; four fingers left/right change the layout.
- **Keyboard** in the control center and Settings: Up/Down pick a page, Right (or Tab, Enter) goes into it, then Up/Down/Tab walk its controls, Enter/Space press them, Left/Right move sliders, and Left or Esc come back.
- **Settings** (`Super+Shift+S`): appearance (wallpaper, fit, colour theme from the wallpaper or a preset, panel opacity, font, GTK/icon/cursor theme), bar widgets, size and scale, notifications, displays (xrandr, kept or reverted after 15 s, replayed at login), keyboard, mouse and touchpad (speed, scrolling, tap, tap-and-drag, right click, off while typing, gestures), dwm layout (master size, gaps, border), compositor (picom opacity, shadows, blur, fading, corners), screen locking and DPMS, default apps (`mimeapps.list`), startup apps (XDG autostart), audio devices and app volumes, network, Bluetooth, night light, updates, time zone, hostname and health checks. Saved in `~/.local/state/loom-shell/settings.json`.
- **Palette** from the wallpaper's dominant colours (Quickshell's `ColorQuantizer`, computed by the shell, not pywal's backends) or a preset theme: the shell, dwm's borders (`*color0..15` through xrdb), slock (`slock.init`, `slock.input`), kitty (`~/.config/kitty/loom-colors.conf`), fish (`~/.cache/loom/colors.fish`), and through pywal16 (its templates, rendered from the shell's palette) GTK, Qt (qt6ct), nvim, vesktop, btop and Firefox (pywalfox).
- **Launcher** (`Super+D`): apps, windows, clipboard, repos, tmux and keybinds; `Tab` / `Shift+Tab` switch between them. Fuzzy matching (`ff` finds Firefox), the apps you open most listed first.
- **Wallpaper picker** (`Super+Ctrl+W`): a strip along the bottom; the arrows preview each picture on the desktop and recolour the shell, `Enter` keeps it (and only then rewrites the palette for other programs), `Esc` puts the old one back.
- **Updates**: `checkupdates`, `yay -Qua` and Loom's own git remote, every 3 hours; updating opens a terminal (`yay -Syu`, or `loom-update`: pull, restow, rebuild).
- **Session helpers** in `home/.local/bin`: `loom-polkit` (first installed polkit agent), `loom-autostart` (XDG autostart runner), `loom-update`.

## Preview

| <img width="1920" height="1080" alt="screenshot_1" src="https://github.com/user-attachments/assets/3c77d4fe-aa25-4cb8-a883-68528fc93283" /> | <img width="1920" height="1080" alt="screenshot_2" src="https://github.com/user-attachments/assets/fe898bd1-e3b4-489e-a8cf-27a260b878dc" /> |
|---|---|
| <img width="1920" height="1080" alt="screenshot_3" src="https://github.com/user-attachments/assets/3b6d1957-cb4f-4a1c-9e7e-42a94f31952f" /> | <img width="1920" height="1080" alt="screenshot_4" src="https://github.com/user-attachments/assets/b16c5490-fed3-428e-9644-bac13d5c976c" /> |

## Quick Start

```bash
# Clone the repo
git clone https://github.com/KabosuNeko/Loom.git
cd ~/Loom

# Run the installer (reads pkg.txt for dependencies)
chmod +x install.sh
./install.sh
```

The script automates everything:
1. Installs xlibre and all dependencies from `pkg.txt` (official repo + AUR via yay)
2. On a laptop (asked, the default from the machine): touchpad gestures (touchegg), charging stopped at 80% where the battery supports it, and on an ASUS asusctl (from the AUR)
3. Deploys dotfiles via GNU Stow (symlinks into `~/.config`, `~/.local/bin`, etc.)
4. Builds and installs `dwm` and `slock` from source; the terminal is kitty (`~/.config/kitty`, colours from the shell)

Start your session with `startx` to launch dwm. `.xinitrc` runs `~/.local/bin/dwm` (installed there by `install.sh` and rebuilt by `loom-dwm-apply`, Super+Escape), else `/usr/local/bin/dwm`.

## Manual Setup

If you prefer to install step by step:

## XLibre (Official Repository)

XLibre provides additional packages used in this setup.

```bash
# Download and add the signing key
curl -O https://xlibre-arch.github.io/xlibre-archlinux.asc
sudo pacman-key --add xlibre-archlinux.asc
sudo pacman-key --finger B97F7C613F359424
sudo pacman-key --lsign-key B97F7C613F359424

# Add repository entry to /etc/pacman.conf
# Append the following lines:
# [xlibre]
# Server = https://packages.xlibre.net/arch/stable/$arch

# Update and install
sudo pacman -Syyu
sudo pacman -S xlibre-meta
```

### Dependencies

```bash
# Install all packages (yay handles both official + AUR)
yay -S --needed $(grep -v '^#' pkg.txt | grep -v '^$' | tr '\n' ' ')
```

All dependencies are listed in [`pkg.txt`](pkg.txt).

### Dotfiles & Build

```bash
# Deploy configs via GNU Stow (symlinks)
stow --restow --no-folding -t ~ home

# Build suckless tools: dwm into ~/.local/bin (no root), slock setuid root (reads /etc/shadow)
make -C Suckless/dwm clean install PREFIX="$HOME/.local"
make -C Suckless/slock clean all && sudo make -C Suckless/slock install
```

### Daily Management

```bash
# Update after pulling changes:
cd ~/Loom && git pull && stow --restow --no-folding -t ~ home

# Uninstall (removes symlinks, your files are untouched):
cd ~/Loom && stow -D -t ~ home

# Preview what would change (dry-run):
cd ~/Loom && stow -n -t ~ home
```

## Patches

### dwm

dwm **6.8**, each patch from dwm.suckless.org in its own commit, plus `dock.c` (written for Loom). The same patches are in [`Suckless/dwm/patches`](Suckless/dwm/patches), in the order they apply to upstream 6.8: cfacts-vanitygaps, attachaside, push_no_master, actualfullscreen, xrdb, then `dwm-loom-extbar-6.8.diff` (Loom's own dwm.c, dock.c and Makefile changes; `config.def.h` is configuration, not a patch). `sh tests/patches.test.sh` checks they still rebuild today's sources.

| Patch | Description |
|---|---|
| **vanitygaps** | 13 layouts (tile, bstack, bstackhoriz, grid, nrowgrid, horizgrid, gaplessgrid, spiral, dwindle, deck, centeredmaster, centeredfloatingmaster) + gap controls |
| **cfacts** | Per-client factor adjustment (Shift+H/L/O) |
| **push_no_master** | Move clients in stack (Shift+J/K) |
| **xrdb** | Border colors from `*color0/4/8` and layout values from `dwm.mfact`, `dwm.nmaster`, `dwm.gapinner`, `dwm.gapouter`, `dwm.borderpx`; reloads by itself when `xrdb` merges new ones (Super+F5 by hand). Layout values apply only when they change, so a palette merge keeps Super+G/L adjustments |
| **kill twice** | Super+Q asks a window to close; a second Super+Q within 10 s kills one that did not answer |
| **attachaside** | New clients attach to stack side instead of master |
| **actualfullscreen** | Real fullscreen |
| **scratchpad** | A floating kitty on a hidden tag, toggled with Super+` |
| **dock.c** | External bar: EWMH docks are not tiled, their struts are reserved, they stay above windows (not above fullscreen) and may take the keyboard. Publishes `_DWM_MONITORS` (geometry, viewed/occupied/urgent tags, focus, layout) and views a tag on `_NET_CURRENT_DESKTOP`. The `_DWM_VIEW` (tag index), `_DWM_ACTIVATE` (window id) and `_DWM_SETLAYOUT` (`layouts[]` index) root properties view a tag, jump to a window or set the layout, with plain `xprop`. Each client carries `_NET_WM_DESKTOP` (its first tag); SIGHUP makes dwm exec itself again and put every window back on that tag (`loom-dwm-apply`) |

### slock
Loom's own lock screen: the wallpaper (the root pixmap feh sets, never the windows) blurred and darkened towards `slock.init`; the time and date (in your locale); a dot per typed character in `slock.input`, "Wrong password" in `slock.failed`, and a Caps Lock warning. Colours come from xrdb (written by the shell), falling back to `config.h`, which also sets the fonts, blur radius and dimming.

## loom-shell layout
Working on the repo (as a person or an agent): read [AGENTS.md](AGENTS.md) first.

`~/.config/loom-shell`, one folder per kind of file; QML imports a folder as `import qs.<folder>`:
```
shell.qml        entry: the bar on each screen, the panels, the IPC targets (qs ipc ... call <target> <fn>)
services/        singletons, no UI: Settings, Theme, Scheme, Session, Panels, Dwm, Wallpaper, Media, ...
components/      shared controls: T, Button, Toggle, Slider, Range, Select, Field, Setting, Rail, Press, ...
bar/             the bar and its pieces
windows/         control center, settings, launcher, wallpaper picker, layout popup, OSD, toasts
controlcenter/   control center pages (Cc<Name>.qml, loaded by name; some reused in Settings)
settings/        settings pages (Set<Name>.qml, loaded by name)
lib/             pure JS, tested with node (palette, rank, nav, dwm, battery, ...)
```

## Tests
`sh tests/lint-shell.sh`, `node tests/shell.test.js`, `node tests/dwm.test.js`, `sh tests/patches.test.sh` and `sh tests/autostart.test.sh`; GitHub Actions runs them on an Arch container for every pull request and push to `main`, then builds dwm and slock.

## Keybindings (Highlights)

| Key Combination | Action |
| --------------- | ------ |
| `Super + B`     | Browser (firefox) |
| `Super + E`     | File manager (thunar) |
| `Super + Enter` | Open Terminal (kitty) |
| `Super + Shift + P` | Control center, power page |
| `Super + Ctrl + C`  | Control center |
| `Super + Ctrl + W` | Wallpaper picker (arrows, Enter, type to filter, Esc) |
| `Super + Ctrl + Shift + W` | Random wallpaper |
| `Super + D`     | App launcher |
| `Super + W`     | Open windows on every tag |
| `Super + Shift + S` | Settings |
| `Super + Shift + V` / `Super + Shift + C` | Clipboard history / wipe it |
| `Super + /`     | Keybinds (searchable, read from dwm's config.h) |
| `Super + R` / `Super + O` | ~/Projects in tmux / tmux sessions |
| `Super + P`     | Pick a screen color |
| `` Super + ` `` | Scratchpad terminal |
| `Super + Q`     | Close Window (again within 10 s: kill it) |
| `Super + Shift + Q` | Quit dwm |
| `Super + Escape` | Rebuild dwm from `config.h`, install to `~/.local/bin` and restart it in place (windows keep their tags) |
| `Super + S`     | Take Screenshot |
| `Print` / `Ctrl + Print` | Screenshot region / every screen (maim; saved and copied) |
| `Super + Shift + R` / `Super + F11` | Start / stop recording (gpu-screen-recorder; folder, audio and fps in Settings > Capture) |
| `Super + F`     | Fullscreen |

---

## Additional Configurations

If you are looking to add more configurations or expand your setup, you can check out my other specific config repositories here:

- [MPV](https://github.com/KabosuNeko/mpv)
- [FireFox Config](https://github.com/KabosuNeko/YuzuFox/tree/main)
- [Wallpapers](https://github.com/KabosuNeko/Wallpapers)
- [Nvim](https://github.com/KabosuNeko/nvim)
