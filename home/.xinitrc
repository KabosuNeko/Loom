#!/bin/sh

# set before anything starts: apps opened from the shell, dwm, autostart and D-Bus all inherit these
# qs, the shell's command, is in ~/.local/bin (loom-link builds it)
export PATH="$HOME/.local/bin:$PATH"
# fcitx5 for Vietnamese and other input methods (kitty speaks its ibus protocol)
if command -v fcitx5 >/dev/null; then
    export GTK_IM_MODULE=fcitx QT_IM_MODULE=fcitx SDL_IM_MODULE=fcitx XMODIFIERS=@im=fcitx GLFW_IM_MODULE=ibus
fi
# Qt apps take their palette from qt6ct, which pywal16 renders from the shell's scheme
command -v qt6ct >/dev/null && export QT_QPA_PLATFORMTHEME=qt6ct

dbus-update-activation-environment --all
eval "$(gnome-keyring-daemon --start --components=secrets)"

if [ -d /etc/X11/xinit/xinitrc.d ]; then
    for f in /etc/X11/xinit/xinitrc.d/?*.sh; do
        [ -x "$f" ] && . "$f"
    done
    unset f
fi

[ -f "$HOME/.Xresources" ] && xrdb -merge "$HOME/.Xresources"
# the shell's panels are translucent: they need a compositor. The shell writes its
# settings (opacity, shadows, blur) into a copy of picom.conf; use it once it exists.
p="$HOME/.local/state/loom-shell/picom.conf"
if [ -f "$p" ]; then picom --config "$p" & else picom & fi
# open GTK apps take new colours when the shell switches the theme name xsettingsd publishes
x="$HOME/.cache/loom/xsettingsd"
mkdir -p "${x%/*}"
[ -f "$x" ] || echo 'Net/ThemeName "Loom"' > "$x"
command -v xsettingsd >/dev/null && xsettingsd -c "$x" &
# Loom's shell (~/.config/loom-shell): bar, panels, wallpaper and palette, and it
# applies Settings (keyboard, pointer, screen blanking, displays, dwm layout) on start
qs -n -d -p "$HOME/.config/loom-shell" &
# GUI password prompts for apps asking polkit for root
"$HOME/.local/bin/loom-polkit" &
# XDG autostart entries (fcitx5, ...), switchable in Settings
"$HOME/.local/bin/loom-autostart"
# -l: suspend waits until loom-lock has locked
xss-lock -l -- "$HOME/.local/bin/loom-lock" &
# touchpad gestures (~/.config/touchegg): the client, talking to touchegg's system service
command -v touchegg >/dev/null && touchegg &

# loom-dwm-apply installs here and restarts it in place; /usr/local/bin/dwm is the fallback
if [ -x "$HOME/.local/bin/dwm" ]; then exec "$HOME/.local/bin/dwm"; else exec dwm; fi
