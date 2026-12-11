# Loom

<p><br/></p>
<p align="center">
  <img src="https://github.com/user-attachments/assets/23a0ea7d-eb38-4402-b57d-e5ea6f492a1a" alt="Kumin Logo" style="width: 192px" />
</p>
<p><br/></p>

**A suckless setup that isn't suckmore.**

My personal suckless builds and dwm dots files. This setup is built around **dwm** (dynamic window manager), focusing on minimalism, performance, and a cozy aesthetic.

The bar, launcher, notifications, wallpaper, night light and clipboard history come from [Ringo](https://github.com/KabosuNeko/Ringo)'s Quickshell island, which runs on X11 as well as on niri. Install Ringo first (its `install.sh`, or stow + build its backend); dwm here has no bar of its own.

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
2. Deploys dotfiles via GNU Stow (symlinks into `~/.config`, `~/.local/bin`, etc.)
3. Builds and installs `dwm`, `st`, `slock` from source

Start your session with `startx` to launch dwm.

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

# Build suckless tools
for tool in dwm st slock; do
    sudo make -C "Suckless/$tool" clean install
done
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

dwm **6.8**, each patch from dwm.suckless.org in its own commit, plus `dock.c` (written for Loom).

| Patch | Description |
|---|---|
| **vanitygaps** | 13 layouts (tile, bstack, bstackhoriz, grid, nrowgrid, horizgrid, gaplessgrid, spiral, dwindle, deck, centeredmaster, centeredfloatingmaster) + gap controls |
| **cfacts** | Per-client factor adjustment (Shift+H/L/O) |
| **push_no_master** | Move clients in stack (Shift+J/K) |
| **xrdb** | Border colors from pywal's `*color0/4/8`; reloads by itself when `xrdb` merges new ones (Super+F5 by hand) |
| **attachaside** | New clients attach to stack side instead of master |
| **actualfullscreen** | Real fullscreen |
| **dock.c** | External bar: EWMH docks are not tiled, their struts are reserved, they stay above windows (not above fullscreen) and may take the keyboard. Publishes `_DWM_MONITORS` (geometry, viewed/occupied/urgent tags, focus) and views a tag on `_NET_CURRENT_DESKTOP` (`xdotool set_desktop N`) |

### st
| Patch | Description |
|---|---|
| **anysize** | Center content when window doesn't match cell size |
| **alpha** | Transparency (opacity 0.8) |
| **boxdraw** | Render box-drawing characters without font |
| **harfbuzz** | Ligature support |
| **graphics/kitty** | Kitty image protocol (view images in terminal) |
| **scrollback** | Scroll back (Shift+PageUp/Down) |
| **wheel scroll** | Mouse wheel scrolls scrollback on the primary screen, sends Ctrl+Y/Ctrl+E to alt-screen apps (universcroll) |
| **externalpipe** | Pipe terminal content to external command (Ctrl+Shift+F9) |
| **clipboard** | Copy/paste clipboard (Ctrl+Shift+C/V) |
| **blink** | Blinking text support |
| **synchronized updates** | Synchronized terminal updates |

### slock
Vanilla — no patches, only basic color config.

## Keybindings (Highlights)

| Key Combination | Action |
| --------------- | ------ |
| `Super + Enter` | Open Terminal (st) |
| `Super + D`     | Launcher (Ringo) |
| `Super + Shift + V` | Clipboard history (Ringo) |
| `Super + Shift + P` | Power menu (Ringo) |
| `Super + Ctrl + C`  | Control center (Ringo) |
| `Super + Q`     | Close Window |
| `Super + Shift + Q` | Quit dwm |
| `Super + S`     | Take Screenshot |
| `Super + Shift + S`     | Take Screenshot (fullscreen) |
| `Super + Shift + R`     | Screen recorder |
| `Super + F`     | Fullscreen |
| `Alt + W`       | Wallpaper switcher (Ringo) |

---

## Additional Configurations

If you are looking to add more configurations or expand your setup, you can check out my other specific config repositories here:

- [MPV](https://github.com/KabosuNeko/mpv)
- [FireFox Config](https://github.com/KabosuNeko/YuzuFox/tree/main)
- [Wallpapers](https://github.com/KabosuNeko/Wallpapers)
- [Nvim](https://github.com/KabosuNeko/nvim)
