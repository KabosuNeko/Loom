# Loom

<p><br/></p>
<p align="center">
  <img src="https://github.com/user-attachments/assets/23a0ea7d-eb38-4402-b57d-e5ea6f492a1a" alt="Kumin Logo" style="width: 192px" />
</p>
<p><br/></p>

**A suckless setup that isn't suckmore.**

An Arch Linux desktop: patched **dwm 6.8** on X11 (XLibre), **slock**, and **loom-shell**, a Quickshell (QML) shell
for the bar, control center, launcher, notifications and Settings. Colours follow the wallpaper everywhere.

## Features

### Bar
Tags, layout, volume, clock with the weather, then tray, updates, notifications, network, Bluetooth, battery and
power. Every item can be hidden in Settings > Bar.

![Bar](https://github.com/KabosuNeko/Loom/releases/download/media/bar.webp)

### Tiling, coloured by the wallpaper
dwm with 13 layouts and gaps. pywal16 reads the wallpaper and the shell lifts its accents to stay readable, then
colours the shell, dwm, slock, kitty, fish, GTK, Qt, nvim, btop, vesktop and Firefox. Preset themes too.

![Tiling](https://github.com/KabosuNeko/Loom/releases/download/media/tiling.webp)

### Control center
`Super+Ctrl+C`: quick toggles, audio, network, Bluetooth, media, notifications, calendar and weather, system
monitor, power.

![Control center](https://github.com/KabosuNeko/Loom/releases/download/media/control-center.webp)

### Settings
`Super+Ctrl+S`: wallpaper and theme, bar, notifications, displays, keyboard, mouse and touchpad, window layout and
compositor, power and locking, default and startup apps, audio, capture, updates, system.

![Settings](https://github.com/KabosuNeko/Loom/releases/download/media/settings.webp)

### Launcher
`Super+D`: apps, windows, clipboard, repos, tmux sessions and keybinds. `Tab` switches mode; fuzzy matching, the
apps you open most come first.

![Launcher](https://github.com/KabosuNeko/Loom/releases/download/media/launcher.webp)

### Wallpaper picker
`Super+Ctrl+W`: arrows preview each picture live, `Enter` keeps it, `Esc` puts the old one back.

![Wallpaper picker](https://github.com/KabosuNeko/Loom/releases/download/media/wallpaper-picker.webp)

### Layouts, notifications, OSD

| Layout popup (click the layout icon) | Notifications | Volume and brightness |
|---|---|---|
| ![Layouts](https://github.com/KabosuNeko/Loom/releases/download/media/layouts.webp) | ![Notifications](https://github.com/KabosuNeko/Loom/releases/download/media/notifications.webp) | ![OSD](https://github.com/KabosuNeko/Loom/releases/download/media/osd.webp) |

### And more
- **Lock screen** (slock): the wallpaper blurred, time and date, a dot per key, Caps Lock warning.
- **Screenshots** (`Print`): the screen frosts while you pick a region; saved and copied. Recording with
  gpu-screen-recorder (`Super+Shift+R`).
- **Firefox theme** (`firefox/`): compact, translucent, follows the palette through pywalfox.
- **Touchpad gestures** (touchegg): three fingers for tags, launcher and control center, four for layouts.
- **Keyboard first**: every panel and Settings page works without a mouse.

## Install

```bash
git clone https://github.com/KabosuNeko/Loom.git ~/Loom
cd ~/Loom && ./install.sh
```

`install.sh` asks before each step: XLibre repo and packages from [`pkg.txt`](pkg.txt) (pacman and yay), laptop
extras (gestures, 80% charge limit, asusctl), dotfiles via GNU Stow, wallpapers, Maple Mono NF and the Bibata cursor, then builds dwm into
`~/.local/bin` and slock (setuid root, needs sudo). Log in on a TTY and run `startx`.

Update later with `loom-update` (pull, restow, rebuild), or the Updates page in Settings.

<details>
<summary>By hand</summary>

```bash
# XLibre: add the key and repo, then install
curl -O https://xlibre-arch.github.io/xlibre-archlinux.asc
sudo pacman-key --add xlibre-archlinux.asc && sudo pacman-key --lsign-key B97F7C613F359424
printf '[xlibre]\nServer = https://packages.xlibre.net/arch/stable/$arch\n' | sudo tee -a /etc/pacman.conf
sudo pacman -Syu xlibre-meta

yay -S --needed $(grep -v '^#' pkg.txt | grep -v '^$')
stow --restow --no-folding -t ~ home          # stow -D -t ~ home removes the links
make -C Suckless/dwm clean install PREFIX="$HOME/.local"
make -C Suckless/slock clean all && sudo make -C Suckless/slock install
```

</details>

## Keys

| Key | Action |
|---|---|
| `Super + Enter` / `B` / `E` | kitty / Firefox / Thunar |
| `Super + D` / `W` / `/` | Launcher / open windows / keybinds |
| `Super + Ctrl + C` / `Ctrl + S` | Control center / Settings |
| `Super + Shift + P` | Power menu |
| `Super + Ctrl + W` / `Ctrl + Shift + W` | Wallpaper picker / random wallpaper |
| `Super + Shift + V` / `Shift + C` | Clipboard history / wipe it |
| `Super + R` / `O` | ~/Projects in tmux / tmux sessions |
| `Super + P` | Pick a screen colour |
| `` Super + ` `` | Scratchpad terminal |
| `Print` / `Ctrl + Print` / `Super + S` | Screenshot region / all screens / screenshot |
| `Super + Shift + R` / `F11` | Start / stop recording |
| `Super + F` | Fullscreen |
| `Super + Q` | Close (again within 10 s: kill) |
| `Super + Escape` | Rebuild dwm and restart it in place, windows keep their tags |
| `Super + Shift + Q` | Quit dwm |

## dwm and slock

dwm 6.8 with, in order: **cfacts + vanitygaps** (13 layouts, gaps, per-window size factors), **attachaside**,
**push_no_master**, **actualfullscreen**, **xrdb** (colours and layout values from X resources, reloaded on
change), plus kill-twice, a scratchpad and Loom's `dock.c`: EWMH docks get their space reserved, and dwm publishes
its state on `_DWM_MONITORS` and takes commands through root properties, which is how the shell draws the bar.
The diffs are in [`Suckless/dwm/patches`](Suckless/dwm/patches).

slock is Loom's own lock screen: the wallpaper blurred and dimmed, time and date, a dot per typed key, wrong
password and Caps Lock warnings, in the palette's colours.

## Hacking

Read [AGENTS.md](AGENTS.md) first: layout, where each kind of change goes, checks, and how not to break a running
session. The tests in `tests/` run on every push and pull request.

## More

[MPV](https://github.com/KabosuNeko/mpv) - [Firefox](https://github.com/KabosuNeko/YuzuFox) -
[Wallpapers](https://github.com/KabosuNeko/Wallpapers) - [Nvim](https://github.com/KabosuNeko/nvim)
