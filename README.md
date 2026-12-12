<div align="center">

<img src="https://github.com/user-attachments/assets/23a0ea7d-eb38-4402-b57d-e5ea6f492a1a" alt="Loom logo" width="160" />

# Loom

### *A suckless setup that isn't suckmore.*

<p>
  <img src="https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white" alt="Arch Linux" />
  <img src="https://img.shields.io/badge/dwm-6.8-5ec8e5?style=for-the-badge&logo=suckless&logoColor=white" alt="dwm 6.8" />
  <img src="https://img.shields.io/badge/X11-XLibre-f2b134?style=for-the-badge&logo=xdotorg&logoColor=black" alt="XLibre" />
  <img src="https://img.shields.io/badge/Quickshell-QML-41cd52?style=for-the-badge&logo=qt&logoColor=white" alt="Quickshell" />
  <img src="https://img.shields.io/badge/pywal16-colours-e06c9f?style=for-the-badge&logo=python&logoColor=white" alt="pywal16" />
</p>
<p>
  <a href="https://github.com/KabosuNeko/Loom/actions/workflows/tests.yml"><img src="https://img.shields.io/github/actions/workflow/status/KabosuNeko/Loom/tests.yml?style=flat-square&label=tests&color=41cd52" alt="tests" /></a>
  <img src="https://img.shields.io/github/last-commit/KabosuNeko/Loom?style=flat-square&color=5ec8e5" alt="last commit" />
  <img src="https://img.shields.io/github/stars/KabosuNeko/Loom?style=flat-square&color=f2b134" alt="stars" />
</p>

An Arch Linux desktop: patched **dwm** on X11, **slock**, and **loom-shell**, a Quickshell shell for the bar,
control center, launcher, notifications and Settings.<br/>
**Every colour follows the wallpaper.**

[Features](#features) - [Install](#install) - [Keys](#keys) - [dwm and slock](#dwm-and-slock) - [Hacking](#hacking)

<br/>

<img src="https://github.com/user-attachments/assets/ecdf5f0f-1968-47dd-850a-63a4addbf194" alt="Loom desktop" width="100%" />

<img src="https://github.com/user-attachments/assets/916082d0-b995-4eca-a284-8b28faeb2e38" alt="The bar" width="100%" />

</div>

## Features

<table>
<tr>
<td width="50%" valign="top">

#### Control center
<kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>C</kbd><br/>
Quick toggles, audio, network, Bluetooth, media, notifications, calendar and weather, system monitor, power.

<img src="https://github.com/user-attachments/assets/45443e9c-7794-4300-8487-fd2c01accf3d" alt="Control center" width="100%" />

</td>
<td width="50%" valign="top">

#### Settings
<kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>S</kbd><br/>
Wallpaper and theme, bar, notifications, displays, input, layout and compositor, power, apps, audio, capture,
updates, system.

<img src="https://github.com/user-attachments/assets/4f37e42c-2f5f-4d4a-a9fe-fda8170db9cf" alt="Settings" width="100%" />

</td>
</tr>
<tr>
<td valign="top">

#### Launcher
<kbd>Super</kbd> <kbd>D</kbd><br/>
Apps, windows, clipboard, repos, tmux sessions and keybinds. <kbd>Tab</kbd> switches mode; fuzzy matching, most used
apps first.

<img src="https://github.com/user-attachments/assets/7e8101ef-a602-435e-b2e8-bd2847e997a3" alt="Launcher" width="100%" />

</td>
<td valign="top">

#### Wallpaper picker
<kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>W</kbd><br/>
Arrows preview each picture live and recolour the shell, <kbd>Enter</kbd> keeps it, <kbd>Esc</kbd> puts the old one back.

<img src="https://github.com/user-attachments/assets/485f88d0-dd35-4c37-ab86-20a45fd9c8bd" alt="Wallpaper picker" width="100%" />

</td>
</tr>
<tr>
<td valign="top">

#### Layouts
13 dwm layouts with gaps; click the layout icon on the bar for the picker, master size and gaps.

<img src="https://github.com/user-attachments/assets/6b4d903d-f86f-4684-94ed-789a7b2aa474" alt="Layout popup" width="70%" />

</td>
<td valign="top">

#### Notifications and OSD
Notifications with actions and history; volume and brightness under the clock.

<img src="https://github.com/user-attachments/assets/f4eddc76-228e-4851-8385-c786b3b021da" alt="Notification" width="100%" />
<img src="https://github.com/user-attachments/assets/cf6b0566-c3d4-4b60-953d-ce258f191c36" alt="Brightness OSD" width="100%" />

</td>
</tr>
</table>

- **Palette**: pywal16 reads the wallpaper, the shell lifts the accents to stay readable, then colours the shell, dwm, slock, kitty, fish, GTK, Qt, nvim, btop, vesktop and Firefox. Preset themes too.
- **Lock screen**: slock with the wallpaper blurred, time and date, a dot per key, Caps Lock warning.
- **Capture**: <kbd>Print</kbd> frosts the screen while you pick a region, saved and copied; <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>R</kbd> records with gpu-screen-recorder.
- **Firefox**: a compact, translucent theme in `firefox/` that follows the palette through pywalfox.
- **Gestures**: three fingers for tags, launcher and control center, four for layouts (touchegg).
- **Keyboard first**: every panel and Settings page works without a mouse.

## Install

```bash
git clone https://github.com/KabosuNeko/Loom.git ~/Loom
cd ~/Loom && ./install.sh
```

`install.sh` asks before each step: the XLibre repo and the packages in [`pkg.txt`](pkg.txt), laptop extras
(gestures, 80% charge limit, asusctl), dotfiles via GNU Stow, wallpapers, Maple Mono NF and the Bibata cursor, then
builds dwm into `~/.local/bin` and slock (setuid root, needs sudo). Log in on a TTY and run `startx`.

> [!TIP]
> Update later with `loom-update` (pull, restow, rebuild), or from the Updates page in Settings.

<details>
<summary><b>By hand</b></summary>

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

<table>
<tr><th>Apps and panels</th><th>Windows and capture</th></tr>
<tr>
<td valign="top">

| Key | Action |
|---|---|
| <kbd>Super</kbd> <kbd>Enter</kbd> | kitty |
| <kbd>Super</kbd> <kbd>B</kbd> / <kbd>E</kbd> | Firefox / Thunar |
| <kbd>Super</kbd> <kbd>D</kbd> | Launcher |
| <kbd>Super</kbd> <kbd>W</kbd> | Open windows |
| <kbd>Super</kbd> <kbd>/</kbd> | Keybinds |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>C</kbd> | Control center |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>S</kbd> | Settings |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>P</kbd> | Power menu |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>W</kbd> | Wallpaper picker |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>W</kbd> | Random wallpaper |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>V</kbd> / <kbd>C</kbd> | Clipboard / wipe it |
| <kbd>Super</kbd> <kbd>R</kbd> / <kbd>O</kbd> | Projects in tmux / sessions |
| <kbd>Super</kbd> <kbd>P</kbd> | Colour picker |

</td>
<td valign="top">

| Key | Action |
|---|---|
| <kbd>Super</kbd> <kbd>`</kbd> | Scratchpad terminal |
| <kbd>Super</kbd> <kbd>F</kbd> | Fullscreen |
| <kbd>Super</kbd> <kbd>Q</kbd> | Close (twice: kill) |
| <kbd>Print</kbd> / <kbd>Super</kbd> <kbd>S</kbd> | Screenshot a region |
| <kbd>Ctrl</kbd> <kbd>Print</kbd> | Screenshot all screens |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>R</kbd> | Start / stop recording |
| <kbd>Super</kbd> <kbd>Escape</kbd> | Rebuild and restart dwm in place |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>Q</kbd> | Quit dwm |

</td>
</tr>
</table>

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

<div align="center">

<br/>

<a href="https://github.com/KabosuNeko/mpv"><img src="https://img.shields.io/badge/mpv-config-691f69?style=for-the-badge&logo=mpv&logoColor=white" alt="mpv" /></a>
<a href="https://github.com/KabosuNeko/YuzuFox"><img src="https://img.shields.io/badge/YuzuFox-Firefox-ff7139?style=for-the-badge&logo=firefoxbrowser&logoColor=white" alt="YuzuFox" /></a>
<a href="https://github.com/KabosuNeko/Wallpapers"><img src="https://img.shields.io/badge/Wallpapers-collection-e06c9f?style=for-the-badge&logo=googlephotos&logoColor=white" alt="Wallpapers" /></a>
<a href="https://github.com/KabosuNeko/nvim"><img src="https://img.shields.io/badge/Neovim-config-57a143?style=for-the-badge&logo=neovim&logoColor=white" alt="Neovim" /></a>

</div>
