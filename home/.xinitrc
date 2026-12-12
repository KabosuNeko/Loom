#!/bin/sh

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
# Loom's Quickshell shell (~/.config/loom-shell): bar, panels, wallpaper and palette, and it
# applies Settings (keyboard, pointer, screen blanking, displays, dwm layout) on start
qs -n -d -p "$HOME/.config/loom-shell" &
# Qt apps started from here on (dwm's children, autostart) take the palette from qt6ct, which pywal16 renders from the shell's scheme
command -v qt6ct >/dev/null && export QT_QPA_PLATFORMTHEME=qt6ct
# GUI password prompts for apps asking polkit for root
"$HOME/.local/bin/loom-polkit" &
# XDG autostart entries (fcitx5, ...), switchable in Settings
"$HOME/.local/bin/loom-autostart"
xss-lock -- slock &
# touchpad gestures (~/.config/touchegg): the client, talking to touchegg's system service
command -v touchegg >/dev/null && touchegg &

# loom-dwm-apply installs here and restarts it in place; /usr/local/bin/dwm is the fallback
if [ -x "$HOME/.local/bin/dwm" ]; then exec "$HOME/.local/bin/dwm"; else exec dwm; fi
