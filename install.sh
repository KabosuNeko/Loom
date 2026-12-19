#!/usr/bin/env bash
# Loom - Automated Install Script
set -euo pipefail

DOTDIR="$(dirname "$(realpath "$0")")"
PKGLIST="$DOTDIR/pkg.txt"
AUR_HELPER="yay-bin"

[ -f "$PKGLIST" ] || { echo "XXX [ERROR] pkg.txt not found"; exit 1; }

ask() { # ask "question" default(y/n): returns 0 for yes
    local hint=y/N a
    [ "$2" = y ] && hint=Y/n
    read -r -p "===> $1 ($hint): " a
    [[ ${a:-$2} == [yY]* ]]
}

# Install XLibre (official method)
if ask "Install XLibre (official repository)?" n; then
    echo "==> Adding XLibre signing key..."
    if ! curl -O https://xlibre-arch.github.io/xlibre-archlinux.asc; then
        echo "XXX [ERROR] Failed to download XLibre signing key." >&2
        exit 1
    fi
    sudo pacman-key --add xlibre-archlinux.asc
    sudo pacman-key --finger B97F7C613F359424
    sudo pacman-key --lsign-key B97F7C613F359424
    rm -f xlibre-archlinux.asc

    echo "==> Adding XLibre repository to /etc/pacman.conf..."
    if ! grep -q '\[xlibre\]' /etc/pacman.conf; then
        sudo tee -a /etc/pacman.conf > /dev/null <<'EOF'

[xlibre]
Server = https://packages.xlibre.net/arch/stable/$arch
EOF
    else
        echo ":: [xlibre] already in /etc/pacman.conf — skipping."
    fi

    echo "==> Updating and installing xlibre-meta..."
    sudo pacman -Syyu --noconfirm
    sudo pacman -S --noconfirm xlibre-meta
else
    echo ":: Skipping XLibre installation."
fi

# Install yay (AUR helper)
if ask "Install $AUR_HELPER (AUR helper)?" n; then
    sudo pacman -S --needed --noconfirm git base-devel
    # a failed build leaves its clone behind, and git clone refuses an existing folder
    rm -rf /tmp/yay
    if ! git clone "https://aur.archlinux.org/$AUR_HELPER.git" /tmp/yay; then
        echo "XXX [ERROR] Failed to clone $AUR_HELPER repository." >&2
        exit 1
    fi
    if ! (cd /tmp/yay && makepkg -si --noconfirm); then
        echo "XXX [ERROR] makepkg failed to build/install $AUR_HELPER." >&2
        exit 1
    fi
    rm -rf /tmp/yay
else
    echo ":: Skipping $AUR_HELPER installation."
fi

# Install all packages via yay
if command -v yay >/dev/null 2>&1; then
    if ask "Install all packages from pkg.txt via yay?" n; then
        mapfile -t pkgs < <(grep -vE '^[[:space:]]*(#|$)' "$PKGLIST")
        yay -S --needed --noconfirm "${pkgs[@]}"
    else
        echo ":: Skipping package installation."
    fi
else
    echo ":: yay not found — skipping package installation."
fi

# Laptop extras
# asked with a default from what the machine reports: a battery means a laptop, the DMI vendor an ASUS
is_laptop=n; ls /sys/class/power_supply/BAT* >/dev/null 2>&1 && is_laptop=y
is_asus=n; grep -qi asus /sys/class/dmi/id/sys_vendor 2>/dev/null && is_asus=y

if ask "Set up laptop extras (touchpad gestures, battery charge limit)?" "$is_laptop"; then
    if ask "Touchpad gestures with touchegg (3 fingers: tags, launcher, control center; 4: layouts)?" y; then
        yay -S --needed --noconfirm touchegg && sudo systemctl enable --now touchegg.service \
            && echo ":: touchegg on: log in again so .xinitrc starts its client."
    fi
    bat=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n 1)
    if [ -n "$bat" ] && [ -f "$bat/charge_control_end_threshold" ] && ask "Stop charging at 80% (longer battery life)?" y; then
        charge_limit=80
    fi
fi

if [ "$is_asus" = y ] && ask "ASUS laptop: install asusctl (keyboard backlight, fan curves, charge limit; from the AUR, builds for a while)?" y; then
    if yay -S --needed --noconfirm asusctl && sudo systemctl enable --now asusd.service; then
        # asusd restores its own limit on boot, over a udev rule: it keeps this one
        [ -z "${charge_limit:-}" ] || { asusctl battery limit "$charge_limit" && charge_limit=; }
        echo ":: asusctl ready: asusctl --help; its daemon is asusd."
    else
        echo "XXX [ERROR] asusctl failed to install; the rest goes on." >&2
    fi
fi

if [ -n "${charge_limit:-}" ]; then
    # the kernel forgets the limit on each boot: udev sets it again when the battery appears
    echo "ACTION==\"add\", SUBSYSTEM==\"power_supply\", KERNEL==\"BAT[0-9]*\", ATTR{charge_control_end_threshold}=\"$charge_limit\"" \
        | sudo tee /etc/udev/rules.d/99-loom-charge-limit.rules >/dev/null
    echo "$charge_limit" | sudo tee "$bat/charge_control_end_threshold" >/dev/null
    echo ":: Charging stops at $charge_limit% (/etc/udev/rules.d/99-loom-charge-limit.rules)."
fi

# Deploy dotfiles via GNU Stow
if ask "Deploy dotfiles via GNU Stow (symlinks)?" n; then
    echo ":: Checking for stow..."
    if ! command -v stow &>/dev/null; then
        echo "XXX [ERROR] stow is not installed. Install it first (it's in pkg.txt)." >&2
        exit 1
    fi
    echo ":: Deploying configs and scripts to \$HOME via stow..."
    cd "$DOTDIR"
    if stow --restow --no-folding -t "$HOME" home; then
        "$DOTDIR/home/.local/bin/loom-link"
        echo ":: Stow deployment complete."
    else
        echo "XXX [ERROR] Stow deployment failed." >&2
        exit 1
    fi
    echo ":: Later: loom-update pulls, restows and rebuilds; cd $DOTDIR && stow -D -t \$HOME home and rm ~/.config/loom-shell remove the links."
else
    echo ":: Skipping dotfiles deployment."
fi

# Default apps: the packages above, so a fresh install does not open pictures and music in the browser;
# the same ~/.config/mimeapps.list Settings > Apps edits, and an app that is not installed is skipped
if ask "Open pictures with feh, video and music with mpv, archives with File Roller, PDFs and mail links with Firefox?" y; then
    set_default() { [ ! -f "/usr/share/applications/$1" ] || xdg-mime default "$@"; }
    set_default feh.desktop image/png image/jpeg image/gif image/webp
    set_default mpv.desktop video/mp4 video/x-matroska video/webm audio/mpeg audio/flac audio/ogg
    set_default org.gnome.FileRoller.desktop application/zip application/x-7z-compressed application/x-tar
    set_default firefox.desktop application/pdf x-scheme-handler/mailto
fi

# Wallpapers
if ask "Download my Wallpapers collections?" n; then
    echo "==> Fetching Wallpapers..."
    mkdir -p "$HOME/Pictures"
    WALLPAPER_DIR="$HOME/Pictures/Wallpapers"

    if [ -d "$WALLPAPER_DIR/.git" ]; then
        echo ":: Wallpapers repository already exists. Pulling latest changes..."
        git -C "$WALLPAPER_DIR" pull || echo "XXX [ERROR] Wallpapers pull failed; the rest goes on." >&2
    elif [ ! -d "$WALLPAPER_DIR" ] || [ -z "$(ls -A "$WALLPAPER_DIR" 2>/dev/null)" ]; then
        echo ":: Cloning from https://github.com/KabosuNeko/Wallpapers.git..."
        if git clone --depth 1 https://github.com/KabosuNeko/Wallpapers.git "$WALLPAPER_DIR"; then
            rm -rf "$WALLPAPER_DIR/.git" "$WALLPAPER_DIR/README.md"
        else
            echo "XXX [ERROR] Wallpapers download failed: run this again later, the rest goes on." >&2
        fi
    else
        echo ":: Directory $WALLPAPER_DIR already exists and is not empty. Skipping clone."
    fi
else
    echo ":: Skipping Wallpapers clone."
fi

# Firefox settings: YuzuFox (privacy, speed, uBlock) for every profile, system-wide; Loom adds only its look below
if command -v yay >/dev/null 2>&1 && ask "Install YuzuFox (Firefox settings for every profile, from the AUR)?" n; then
    yay -S --needed --noconfirm yuzufox-git || echo "XXX [ERROR] YuzuFox failed to install; the rest goes on." >&2
fi

# Firefox colours (pywalfox)
# pywalfox registers its native host under ~/.mozilla; a Firefox using XDG dirs reads ~/.config/mozilla
if command -v pywalfox &>/dev/null && ask "Let pywalfox recolour Firefox with the wallpaper (registers its native host)?" y; then
    if pywalfox install >/dev/null; then
        mkdir -p "$HOME/.config/mozilla/native-messaging-hosts"
        ln -sfn "$HOME/.mozilla/native-messaging-hosts/pywalfox.json" "$HOME/.config/mozilla/native-messaging-hosts/pywalfox.json"
        echo ":: pywalfox registered: install the Pywalfox add-on in Firefox, then restart Firefox once."
    else
        echo "XXX [ERROR] pywalfox could not register; the rest goes on." >&2
    fi
fi

# Firefox theme (userChrome.css)
# linked into every profile Firefox has made (start it once first); a profile's own files are kept as .bak,
# and a user.js of its own is left alone
if ask "Link Loom's Firefox theme (userChrome.css, userContent.css, user.js) into your Firefox profiles?" n; then
    linked=0
    for base in "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox"; do
        [ -f "$base/profiles.ini" ] || continue
        while IFS= read -r p; do
            case $p in /*) prof=$p ;; *) prof=$base/$p ;; esac
            [ -d "$prof" ] || continue
            mkdir -p "$prof/chrome"
            for f in userChrome.css userContent.css; do
                [ ! -e "$prof/chrome/$f" ] || [ -L "$prof/chrome/$f" ] || mv "$prof/chrome/$f" "$prof/chrome/$f.bak"
                ln -sfn "$DOTDIR/firefox/chrome/$f" "$prof/chrome/$f"
            done
            if [ -e "$prof/user.js" ] && [ ! -L "$prof/user.js" ]; then
                echo ":: $prof has its own user.js: add the prefs from $DOTDIR/firefox/user.js to it."
            else
                ln -sfn "$DOTDIR/firefox/user.js" "$prof/user.js"
            fi
            linked=$((linked + 1))
        done < <(sed -n 's/^Path=//p' "$base/profiles.ini")
    done
    if [ "$linked" -gt 0 ]; then
        echo ":: Firefox theme linked into $linked profile(s): restart Firefox."
    else
        echo ":: No Firefox profile yet: start Firefox once, then run this script again for its theme."
    fi
fi

# Install Custom Fonts (Maple Mono NF Unhinted)
# the shell draws every bar, panel and launcher icon with this Nerd Font
echo "===> Maple Mono NF draws loom-shell's icons; without it (or another Nerd Font set in Settings) they show as boxes."
if ask "Install Maple Mono NF (Unhinted) from GitHub (pacman also installs unzip and jq for it)?" y; then
    echo "==> Downloading and installing Maple Mono NF Unhinted..."

    sudo pacman -S --needed --noconfirm unzip jq

    FONT_DIR="$HOME/.local/share/fonts/MapleMono"
    mkdir -p "$FONT_DIR"

    echo ":: Fetching latest release link..."
    # an answer without assets (rate limit) or none at all leaves this empty: the error below, not the end of the script
    DOWNLOAD_URL=$(curl -s https://api.github.com/repos/subframe7536/Maple-font/releases/latest | jq -r '.assets[]? | select(.name == "MapleMono-NF-unhinted.zip") | .browser_download_url') || true

    if [ -n "$DOWNLOAD_URL" ] && [ "$DOWNLOAD_URL" != "null" ]; then
        echo ":: Downloading MapleMono-NF-unhinted.zip into $FONT_DIR..."
        # a failed download must not end the script under set -e: dwm and slock are built below
        if curl -fL "$DOWNLOAD_URL" -o /tmp/MapleMono.zip && unzip -o -q /tmp/MapleMono.zip -d "$FONT_DIR"; then
            fc-cache -f
            echo ":: Maple Mono Unhinted installed successfully."
        else
            echo "XXX [ERROR] Maple Mono download failed: run this again later, the rest goes on." >&2
        fi
        rm -f /tmp/MapleMono.zip
    else
        echo "XXX [ERROR] Failed to find the download link. Please check GitHub API." >&2
    fi
else
    echo ":: Skipping Maple Mono: pick another Nerd Font in Settings > Appearance > Font and in ~/.config/kitty/kitty.conf."
fi

# Cursor: Bibata-Modern-Amber alone (the bibata-cursor-theme package carries every variant, 320 MB)
if [ ! -d "$HOME/.local/share/icons/Bibata-Modern-Amber" ] && ask "Install the Bibata-Modern-Amber cursor (2 MB, from GitHub)?" y; then
    mkdir -p "$HOME/.local/share/icons"
    if curl -fsSL https://github.com/ful1e5/Bibata_Cursor/releases/latest/download/Bibata-Modern-Amber.tar.xz \
        | tar -xJ -C "$HOME/.local/share/icons" Bibata-Modern-Amber; then
        echo ":: Bibata-Modern-Amber installed in ~/.local/share/icons."
    else
        echo "XXX [ERROR] Bibata download failed: the X cursor falls back to the default." >&2
    fi
fi

# Build suckless tools
if ask "Build and install suckless tools (dwm, slock)?" n; then
    echo "==> Building suckless tools..."
    # dwm goes to ~/.local/bin, where .xinitrc starts it and Super+Escape rebuilds it, no root needed;
    # slock must be setuid root to read /etc/shadow, so it alone needs sudo
    echo "  -> Building dwm..."
    if ! make -C "$DOTDIR/Suckless/dwm" clean install PREFIX="$HOME/.local"; then
        echo "XXX [ERROR] Failed to build dwm." >&2
        exit 1
    fi
    echo "  -> Building slock..."
    if ! { make -C "$DOTDIR/Suckless/slock" clean all && sudo make -C "$DOTDIR/Suckless/slock" install; }; then
        echo "XXX [ERROR] Failed to build slock." >&2
        exit 1
    fi
else
    echo ":: Skipping suckless tools build."
fi

# Thunar as in Loom's screenshots: no menu bar (the ... button has it) or status bar, the path as buttons,
# plain sidebar icons; gtk.css styles the rest. xfconf needs a session bus, which a tty install does not have
if command -v thunar &>/dev/null && ask "Set Thunar to Loom's look (no menu bar or status bar, path as buttons)?" y; then
    thunar_set() {
        xfconf-query -c thunar -p /last-menubar-visible -n -t bool -s false
        xfconf-query -c thunar -p /last-statusbar-visible -n -t bool -s false
        xfconf-query -c thunar -p /misc-symbolic-icons-in-sidepane -n -t bool -s true
        xfconf-query -c thunar -p /last-location-bar -n -t string -s ThunarLocationButtons
        xfconf-query -c thunar -p /shortcuts-icon-size -n -t string -s THUNAR_ICON_SIZE_16
    }
    if [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then thunar_set; else export -f thunar_set; dbus-run-session -- bash -c thunar_set; fi
fi

if ask "Prefer dark GTK apps and turn on PipeWire audio (user services)?" y; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    # audio: pipewire's user services (socket-activated, so this only makes sure they are on)
    systemctl --user enable --now pipewire.service pipewire-pulse.service wireplumber.service
fi

echo ""
echo "==> All done!"
echo "    Start X with 'startx' to launch dwm."
