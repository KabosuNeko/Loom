<div align="center">

<img src="https://github.com/user-attachments/assets/23a0ea7d-eb38-4402-b57d-e5ea6f492a1a" alt="Loom logo" width="160" />

# Loom

### *A suckless setup that isn't suckmore.*

<p>
  <img src="https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white" alt="Arch Linux" />
  <img src="https://img.shields.io/badge/dwm-6.8-5ec8e5?style=for-the-badge&logo=suckless&logoColor=white" alt="dwm 6.8" />
  <img src="https://img.shields.io/badge/X11-XLibre-f2b134?style=for-the-badge&logo=xdotorg&logoColor=black" alt="XLibre" />
  <img src="https://img.shields.io/badge/dux--qt--runtime-QML-41cd52?style=for-the-badge&logo=qt&logoColor=white" alt="dux-qt-runtime" />
  <img src="https://img.shields.io/badge/pywal16-colours-e06c9f?style=for-the-badge&logo=python&logoColor=white" alt="pywal16" />
</p>
<p>
  <a href="https://github.com/KabosuNeko/Loom/actions/workflows/tests.yml"><img src="https://img.shields.io/github/actions/workflow/status/KabosuNeko/Loom/tests.yml?style=flat-square&label=tests&color=41cd52" alt="tests" /></a>
  <img src="https://img.shields.io/github/last-commit/KabosuNeko/Loom?style=flat-square&color=5ec8e5" alt="last commit" />
  <img src="https://img.shields.io/github/stars/KabosuNeko/Loom?style=flat-square&color=f2b134" alt="stars" />
</p>

An Arch Linux desktop: patched **dwm** on X11, **slock**, and **loom-shell**, a QML shell for the bar,
control center, launcher, notifications and Settings.<br/>
**Every colour follows the wallpaper.**

<img src="https://github.com/user-attachments/assets/d2a6f3c6-ce41-4143-baf2-5ee93e54ac29" alt="Loom desktop: Firefox on its new tab, btop, cava and nvim tiled under the bar" width="100%" />

[Features](#features) - [Install](#install) - [Good to know](#good-to-know) - [Keys](#keys) - [dwm and slock](#dwm-and-slock) - [Credits](#credits) - [Hacking](#hacking)

</div>

## Features

<table>
<tr>
<td width="50%" valign="top">

#### Control center
<img src="https://github.com/user-attachments/assets/6be8cdac-d831-4799-a775-f6c59c7b8af1" alt="Control center" width="100%" />

<kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>C</kbd>: toggles, audio, network, Bluetooth, media, notifications, calendar, weather, monitor, power.

</td>
<td width="50%" valign="top">

#### Settings
<img src="https://github.com/user-attachments/assets/11f1dd60-31ae-4187-be7d-115c273e0213" alt="Settings" width="100%" />

<kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>S</kbd>: every setting in detail, most used pages first.

</td>
</tr>
<tr>
<td width="50%" valign="top">

#### Launcher
<img src="https://github.com/user-attachments/assets/a24a1fbf-88bd-443e-b360-692117bec4e8" alt="Launcher" width="100%" />

<kbd>Super</kbd> <kbd>D</kbd>: apps, windows, files, clipboard, keybinds and tools; a calculator too.

</td>
<td width="50%" valign="top">

#### Wallpaper picker
<img src="https://github.com/user-attachments/assets/72ffbfa3-bef4-4ff4-9973-05f611b33e8f" alt="Wallpaper picker" width="100%" />

<kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>W</kbd>: each picture previews live and recolours everything; <kbd>Esc</kbd> puts the old one back.

</td>
</tr>
<tr>
<td width="50%" valign="top">

#### Layouts
<img src="https://github.com/user-attachments/assets/c062117b-7fb5-40d8-877d-6642a2a2c3a7" alt="Layout popup switching layouts" width="100%" />

14 dwm layouts with gaps; the layout icon on the bar opens the picker, master size and gaps.

</td>
<td width="50%" valign="top">

#### Notifications and OSD
<img src="https://github.com/user-attachments/assets/5866486b-aa37-4fcf-911a-fe6ee0d4a5d4" alt="Brightness OSD in the bar" width="100%" />

Notifications with actions and history; volume and brightness take the centre of the bar for a moment.

</td>
</tr>
<tr>
<td width="50%" valign="top">

#### Firefox
<img src="https://github.com/user-attachments/assets/48031593-7a7a-4daf-8185-59a36fe049d7" alt="Firefox: vertical tabs, the Ctrl+L launcher and colours that follow the wallpaper" width="100%" />

Vertical tabs, the buttons and the address box share one sidebar (Ctrl+Alt+Z hides it, the left edge calls it back), and Ctrl+L opens the address bar as Loom's launcher. It lives in <code>firefox/</code>; pywalfox recolours it with every wallpaper. Its settings can come from <a href="https://github.com/KabosuNeko/YuzuFox">YuzuFox</a>, which install.sh offers.

</td>
<td width="50%" valign="top">

#### Lock screen
<img src="https://github.com/user-attachments/assets/8bfadaa0-5cb9-4110-a36b-d96a5cee4bcb" alt="Lock screen" width="100%" />

slock, drawn by Loom: the wallpaper blurred, time and date, a dot per key, Caps Lock warning, Reboot and Shutdown
(click twice, or <kbd>Tab</kbd> then <kbd>Enter</kbd> twice).

</td>
</tr>
</table>

- **Launcher**: <kbd>Tab</kbd> switches mode (apps, windows, files, clipboard, repos, tmux sessions, keybinds).
  Fuzzy matching, app keywords too ("browser" finds Firefox); what you use often and lately comes first. Type `12*7`
  to calculate; type or paste a link to open or download it; start with `?` to search the web (offered too when nothing matches). Tools: text or a QR code from the screen, the clipboard as a QR code, video or audio from a copied
  link, files to another computer with croc (<kbd>Shift</kbd> <kbd>Enter</kbd> in Files), window opacity per app.
- **Settings**: network (DNS, IP, saved networks, Wi-Fi as a QR code), Bluetooth, audio, displays (brightness,
  scale, night light), wallpaper (changing on a timer) and accent, notifications (position, sound, per app),
  power (lid, power button, battery levels and charge limit, the lock screen's blur and message), bar (islands or one strip),
  panels (launcher, clipboard, control center toggles), input (flat mouse acceleration), windows (layout, compositor, border colour),
  apps (terminal, default apps, startup), capture, account, updates, system (settings backup; clean up caches, unused
  packages and the trash; health checks).
- **Palette**: pywal16 reads the wallpaper, the shell lifts the accents to stay readable, then colours the shell, dwm, slock, kitty, fish, GTK, Qt, nvim, btop, Equicord and Firefox. Preset themes too.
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
(gestures, 80% charge limit, asusctl), dotfiles via GNU Stow, default apps, YuzuFox, pywalfox and the Firefox theme,
Maple Mono NF and the Bibata cursor, building dwm into `~/.local/bin` and slock (setuid root, needs sudo), dark mode
and PipeWire. Nothing is installed without a yes. Log in on a TTY and run `startx`.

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
home/.local/bin/loom-link                     # the shell as one folder, its command qs, GTK and Qt settings
make -C Suckless/dwm clean install PREFIX="$HOME/.local"
make -C Suckless/slock clean all && sudo make -C Suckless/slock install
```

</details>

<details>
<summary><b>Uninstall</b></summary>

```bash
cd ~/Loom
stow -D -t ~ home && rm ~/.config/loom-shell ~/.local/bin/qs  # dotfiles and the shell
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
3. **<kbd>Super</kbd> <kbd>/</kbd> lists every key**, read from dwm's `config.h` (the comment after a key is its description).
4. **Updates**: the bar checks pacman, the AUR and this repo every 3 hours; `loom-update` pulls, restows and rebuilds.
5. **Colours**: pick a wallpaper and everything recolours, open GTK apps such as Thunar included (the GTK theme Loom; its folder icons too: the icon theme Reversal-Loom is Reversal with its folders recoloured), or choose a preset theme in Settings > Appearance.

## What's in the box

| Part | Job |
|---|---|
| **dwm** | Tiling window manager: 6.8 with 6 suckless.org patches and Loom's own `dock.c`, 14 layouts |
| **loom-shell** | Bar, control center, launcher, notifications, OSD, wallpaper picker, Settings (QML on dux-qt-runtime) |
| **slock** | Lock screen, Loom's own drawing |
| **picom** | Compositor: blur, shadows, rounded corners, fading |
| **pywal16** | Palette from the wallpaper, and templates for GTK, Qt, nvim, btop, Equicord |
| **kitty** | Terminal, one process for every window |
| **fish** | Shell, with short commands that expand as you type: `i` install, `r` remove, `s` search, `u` update, `cl` clean up, `gcl` clone, `v` nvim |
| **fastfetch** | System summary, with the loom of the logo |
| **fcitx5, touchegg** | Input methods, touchpad gestures |

Memory (RSS) in use: dwm 11 MiB, loom-shell about 120 MiB once every panel has been opened, picom about 70 MiB.

## Why a QML shell

dwm's own bar is tag numbers and a line of text; everything else would be another patch to carry across dwm
releases. Here dwm stays small: one patch, `dock.c`, publishes its state and takes commands through X properties,
and loom-shell draws the bar and every panel from that. The trade is a Qt stack, which is most of the memory above:
so the shell runs on dux-qt-runtime, a Quickshell fork that takes the same QML and gives memory back once a panel
closes: after 60 rounds of opening and closing them it rests at about a third of what Quickshell keeps.

## Keys

| Key | Action | Key | Action |
|---|---|---|---|
| <kbd>Super</kbd> <kbd>Enter</kbd> | kitty | <kbd>Super</kbd> <kbd>R</kbd> / <kbd>O</kbd> | Projects in tmux / sessions |
| <kbd>Super</kbd> <kbd>B</kbd> / <kbd>E</kbd> | Firefox / Thunar | <kbd>Super</kbd> <kbd>P</kbd> | Colour picker |
| <kbd>Super</kbd> <kbd>D</kbd> | Launcher | <kbd>Super</kbd> <kbd>`</kbd> | Scratchpad terminal |
| <kbd>Super</kbd> <kbd>W</kbd> | Open windows | <kbd>Super</kbd> <kbd>F</kbd> | Fullscreen |
| <kbd>Super</kbd> <kbd>/</kbd> | Keybinds | <kbd>Super</kbd> <kbd>Q</kbd> | Close (again after 2 s: kill) |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>C</kbd> | Control center | <kbd>Print</kbd> / <kbd>Super</kbd> <kbd>S</kbd> | Screenshot a region |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>S</kbd> | Settings | <kbd>Ctrl</kbd> <kbd>Print</kbd> | Screenshot all screens |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>P</kbd> | Power menu | <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>R</kbd> | Start / stop recording |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>W</kbd> | Wallpaper picker | <kbd>Super</kbd> <kbd>Escape</kbd> | Rebuild and restart dwm |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>W</kbd> | Random wallpaper | <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>Q</kbd> | Quit dwm (ends the session) |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>V</kbd> | Clipboard history (<kbd>Shift</kbd> <kbd>Delete</kbd> removes an entry, <kbd>Ctrl</kbd> <kbd>Delete</kbd> clears it) | <kbd>Alt</kbd> <kbd>Tab</kbd> | Previous window (hold Alt, Tab on) |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>F</kbd> | Find a file | <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>T</kbd> | Copy text from the screen (OCR) |
| <kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>Shift</kbd> <kbd>U</kbd> | Emoji or any character by name (fcitx5) | <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>X</kbd> | Scan a QR code on the screen |
| <kbd>Super</kbd> <kbd>Backspace</kbd> | Close the newest notification popup | <kbd>Ctrl</kbd> <kbd>W</kbd> in Open windows | Close the picked window |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>U</kbd> | Send files (croc) | <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>Y</kbd> | Download the copied link ([anpan](https://github.com/KabosuNeko/anpan), else yt-dlp) |

## dwm and slock

dwm 6.8 with, in order: **cfacts + vanitygaps** (13 layouts, gaps, per-window size factors), **attachaside**,
**push_no_master**, **actualfullscreen**, **xrdb** (colours and layout values from X resources, reloaded on
change), **columns** (the masters side by side), plus kill-twice, a scratchpad and Loom's `dock.c`: EWMH docks get their space reserved, and dwm publishes
its state on `_DWM_MONITORS` and takes commands through root properties, which is how the shell draws the bar.
The diffs are in [`Suckless/dwm/patches`](Suckless/dwm/patches).

slock is Loom's own lock screen: the wallpaper blurred and dimmed, time and date, a dot per typed key, wrong
password and Caps Lock warnings, Reboot and Shutdown buttons, in the palette's colours.

## Credits

[suckless](https://suckless.org) for dwm and slock, and the authors of the dwm patches above;
[Quickshell](https://quickshell.org) and its fork [dux-qt-runtime](https://github.com/duxlabs-dev/dux-qt-runtime)
for the shell; [pywal16](https://github.com/eylles/pywal16) and
[pywalfox](https://github.com/Frewacom/pywalfox) for the colours; [Reversal](https://github.com/yeyushengfan258/Reversal-icon-theme) for the icons; [XLibre](https://github.com/X11Libre/xserver) for X11.
On Wayland instead? [Ringo](https://github.com/KabosuNeko/Ringo) is the same idea on niri, with one island for a bar.

## Hacking

Read [AGENTS.md](AGENTS.md) first: layout, where each kind of change goes, checks, and how not to break a running
session. The tests in `tests/` run on every push and pull request.

## License

[MIT](LICENSE). dwm and slock keep their own MIT/X licenses ([dwm](Suckless/dwm/LICENSE), [slock](Suckless/slock/LICENSE)),
`done.fish` the MIT notice at its top, and `firefox/chrome/userChrome.css` is under the MPL 2.0, as its first lines say.

<div align="center">

<br/>

<a href="https://github.com/KabosuNeko/mpv"><img src="https://img.shields.io/badge/mpv-config-691f69?style=for-the-badge&logo=mpv&logoColor=white" alt="mpv" /></a>
<a href="https://github.com/KabosuNeko/YuzuFox"><img src="https://img.shields.io/badge/YuzuFox-Firefox-ff7139?style=for-the-badge&logo=firefoxbrowser&logoColor=white" alt="YuzuFox" /></a>
<a href="https://github.com/KabosuNeko/nvim"><img src="https://img.shields.io/badge/Neovim-config-57a143?style=for-the-badge&logo=neovim&logoColor=white" alt="Neovim" /></a>

</div>
