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
# the shell's panels are translucent: they need a compositor
picom &
# the wallpaper wal applied last (the shell's wallpaper page writes it)
[ -f "$HOME/.cache/wal/wal" ] && feh --no-fehbg --bg-fill "$(cat "$HOME/.cache/wal/wal")" &
# Loom's Quickshell bar (~/.config/loom-shell)
qs -n -d -p "$HOME/.config/loom-shell" &
fcitx5 -d &
xset r rate 200 35
xset s 600 600
xss-lock -- slock &

exec dwm
