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

<img src="https://github.com/user-attachments/assets/1c397dd5-e738-483f-830a-6624f4bd9683" alt="Loom desktop: Firefox, nvim and cava tiled under the bar" width="100%" />

[Features](#features) - [Install](#install) - [Good to know](#good-to-know) - [Keys](#keys) - [dwm and slock](#dwm-and-slock) - [Credits](#credits) - [Hacking](#hacking)

</div>

## Features

<table>
<tr>
<td width="50%" valign="top">

#### Control center
<img src="https://github.com/user-attachments/assets/1ffffde4-3274-47de-9e0b-0b7dc04fae49" alt="Control center" width="100%" />

<kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>C</kbd>: toggles, audio, network, Bluetooth, media, calendar, weather, monitor, power.

</td>
<td width="50%" valign="top">

#### Settings
<img src="https://github.com/user-attachments/assets/7865e43e-df5b-46c0-8b23-41706cb90873" alt="Settings" width="100%" />

<kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>S</kbd>: every setting in detail, most used pages first.

</td>
</tr>
<tr>
<td width="50%" valign="top">

#### Launcher
<img src="https://github.com/user-attachments/assets/57a71eb5-612a-4b8e-9484-85779bbcda25" alt="Launcher" width="100%" />

<kbd>Super</kbd> <kbd>D</kbd>: apps, windows, files, clipboard, emoji, keybinds and tools; a calculator too.

</td>
<td width="50%" valign="top">

#### Wallpaper picker
<img src="https://github.com/user-attachments/assets/6b42965c-c006-4b30-b70a-a315afb45b7f" alt="Wallpaper picker" width="100%" />

<kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>W</kbd>: each picture previews live and recolours everything; <kbd>Esc</kbd> puts the old one back.

</td>
</tr>
<tr>
<td width="50%" valign="top">

#### Layouts
<img src="https://github.com/user-attachments/assets/2b4a6a7f-c56c-452f-843f-30eb286034fb" alt="Layout popup switching layouts" width="100%" />

13 dwm layouts with gaps; the layout icon on the bar opens the picker, master size and gaps.

</td>
<td width="50%" valign="top">

#### Notifications and OSD
<img src="https://github.com/user-attachments/assets/6d05af8f-8f00-4c5f-9ee9-d957247a1425" alt="Brightness OSD in the bar" width="100%" />

Notifications with actions and history; volume and brightness take the centre of the bar for a moment.

</td>
</tr>
<tr>
<td width="50%" valign="top">

#### Firefox
<img src="https://github.com/user-attachments/assets/a799a3b9-34b7-41c8-a725-b4a9f73760b0" alt="Firefox following the wallpaper" width="100%" />

A compact, translucent theme in <code>firefox/</code>; pywalfox recolours it with every wallpaper.

</td>
<td width="50%" valign="top">

#### Lock screen
<img src="https://github.com/user-attachments/assets/adc6f983-4ac7-4218-a017-101f75d0dc02" alt="Lock screen" width="100%" />

slock, drawn by Loom: the wallpaper blurred, time and date, a dot per key, Caps Lock warning.

</td>
</tr>
</table>

- **Launcher**: <kbd>Tab</kbd> switches mode (apps, windows, files, clipboard, emoji, repos, tmux sessions, keybinds).
  Fuzzy matching, app keywords too ("browser" finds Firefox); what you use often and lately comes first. Type `12*7`
  to calculate. Tools: text or a QR code from the screen, the clipboard as a QR code, video or audio from a copied
  link, files to another computer with croc (<kbd>Shift</kbd> <kbd>Enter</kbd> in Files), window opacity per app.
- **Settings**: network (DNS, IP, saved networks, Wi-Fi as a QR code), Bluetooth, audio, displays (brightness,
  scale, night light), wallpaper and theme, notifications (position, sound, per app), power (lid, power button,
  battery levels), bar, input, windows (layout, compositor, opacity per app), apps, capture, account, updates,
  system (clean up caches, unused packages and the trash; health checks).
- **Palette**: pywal16 reads the wallpaper, the shell lifts the accents to stay readable, then colours the shell, dwm, slock, kitty, fish, GTK, Qt, nvim, btop, vesktop and Firefox. Preset themes too.
- **Capture**: <kbd>Print</kbd> frosts the screen while you pick a region, saved and copied; <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>R</kbd> records with gpu-screen-recorder.
- **Gestures**: three fingers for tags, launcher and control center, four for layouts (touchegg).
- **Keyboard first**: every panel and Settings page works without a mouse.

## Install

Needs Arch Linux or an Arch-based distro (CachyOS, EndeavourOS) on X11; no dedicated GPU needed. Laptops get
touchpad gestures and a charge limit on top.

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
ln -sfn ../Loom/home/.config/loom-shell ~/.config/loom-shell   # the shell as one folder (stow skips it)
make -C Suckless/dwm clean install PREFIX="$HOME/.local"
make -C Suckless/slock clean all && sudo make -C Suckless/slock install
```

</details>

<details>
<summary><b>Uninstall</b></summary>

```bash
cd ~/Loom
stow -D -t ~ home && rm ~/.config/loom-shell                  # dotfiles and the shell
make -C Suckless/dwm uninstall PREFIX="$HOME/.local"
sudo make -C Suckless/slock uninstall
find ~/.mozilla/firefox ~/.config/mozilla/firefox -lname "$HOME/Loom/firefox/*" -delete 2>/dev/null   # Firefox theme
sudo rm -f /etc/udev/rules.d/99-loom-charge-limit.rules        # only if you set a charge limit
```

A Firefox profile's own `userChrome.css` was kept as `.bak` next to it; rename it back. Packages stay installed.

</details>

## Good to know

1. **Settings live outside the repo**, in `~/.local/state/loom-shell/settings.json`: pull updates without conflicts.
2. **<kbd>Super</kbd> <kbd>Escape</kbd> applies dwm changes**: it rebuilds from `config.h`, installs to `~/.local/bin` and
   restarts dwm in place. Windows keep their tags.
3. **<kbd>Super</kbd> <kbd>/</kbd> lists every key**, read from dwm's `config.h`, so it is never out of date.
4. **Updates**: the bar checks pacman, the AUR and this repo every 3 hours; `loom-update` pulls, restows and rebuilds.
5. **Colours**: pick a wallpaper and everything recolours, or choose a preset theme in Settings > Appearance.

## What's in the box

| Part | Job |
|---|---|
| **dwm** | Tiling window manager: 6.8 with 5 suckless.org patches and Loom's own `dock.c`, 13 layouts |
| **loom-shell** | Bar, control center, launcher, notifications, OSD, wallpaper picker, Settings (Quickshell, QML) |
| **slock** | Lock screen, Loom's own drawing |
| **picom** | Compositor: blur, shadows, rounded corners, fading |
| **pywal16** | Palette from the wallpaper, and templates for GTK, Qt, nvim, btop, vesktop |
| **kitty** | Terminal, one process for every window |
| **fcitx5, touchegg** | Input methods, touchpad gestures |

Memory, measured on a session up for hours: dwm 11 MiB, loom-shell about 290 MiB, picom about 80 MiB.

## Why Quickshell

dwm's own bar is tag numbers and a line of text; everything else would be another patch to carry across dwm
releases. Here dwm stays small: one patch, `dock.c`, publishes its state and takes commands through X properties,
and loom-shell draws the bar and every panel from that. The trade is a Qt stack, which is most of the memory above.

## Keys

| Key | Action | Key | Action |
|---|---|---|---|
| <kbd>Super</kbd> <kbd>Enter</kbd> | kitty | <kbd>Super</kbd> <kbd>R</kbd> / <kbd>O</kbd> | Projects in tmux / sessions |
| <kbd>Super</kbd> <kbd>B</kbd> / <kbd>E</kbd> | Firefox / Thunar | <kbd>Super</kbd> <kbd>P</kbd> | Colour picker |
| <kbd>Super</kbd> <kbd>D</kbd> | Launcher | <kbd>Super</kbd> <kbd>`</kbd> | Scratchpad terminal |
| <kbd>Super</kbd> <kbd>W</kbd> | Open windows | <kbd>Super</kbd> <kbd>F</kbd> | Fullscreen |
| <kbd>Super</kbd> <kbd>/</kbd> | Keybinds | <kbd>Super</kbd> <kbd>Q</kbd> | Close (twice: kill) |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>C</kbd> | Control center | <kbd>Print</kbd> / <kbd>Super</kbd> <kbd>S</kbd> | Screenshot a region |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>S</kbd> | Settings | <kbd>Ctrl</kbd> <kbd>Print</kbd> | Screenshot all screens |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>P</kbd> | Power menu | <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>R</kbd> | Start / stop recording |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>W</kbd> | Wallpaper picker | <kbd>Super</kbd> <kbd>Escape</kbd> | Rebuild and restart dwm |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>W</kbd> | Random wallpaper | <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>Q</kbd> | Quit dwm |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>V</kbd> / <kbd>C</kbd> | Clipboard / wipe it | <kbd>Alt</kbd> <kbd>Tab</kbd> | Previous window (hold Alt, Tab on) |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>F</kbd> | Find a file | <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>T</kbd> | Copy text from the screen (OCR) |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>M</kbd> | Emoji | <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>X</kbd> | Scan a QR code on the screen |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>U</kbd> | Send files (croc) | <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>Y</kbd> | Download the copied link ([anpan](https://github.com/KabosuNeko/anpan), else yt-dlp) |

## dwm and slock

dwm 6.8 with, in order: **cfacts + vanitygaps** (13 layouts, gaps, per-window size factors), **attachaside**,
**push_no_master**, **actualfullscreen**, **xrdb** (colours and layout values from X resources, reloaded on
change), plus kill-twice, a scratchpad and Loom's `dock.c`: EWMH docks get their space reserved, and dwm publishes
its state on `_DWM_MONITORS` and takes commands through root properties, which is how the shell draws the bar.
The diffs are in [`Suckless/dwm/patches`](Suckless/dwm/patches).

slock is Loom's own lock screen: the wallpaper blurred and dimmed, time and date, a dot per typed key, wrong
password and Caps Lock warnings, in the palette's colours.

## Credits

[suckless](https://suckless.org) for dwm and slock, and the authors of the dwm patches above;
[Quickshell](https://quickshell.org) for the shell; [pywal16](https://github.com/eylles/pywal16) and
[pywalfox](https://github.com/Frewacom/pywalfox) for the colours; [XLibre](https://github.com/X11Libre/xserver) for X11.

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
