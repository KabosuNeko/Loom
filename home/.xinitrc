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
# Ringo's island is transparent outside the pill: it needs a compositor
picom &
# Ringo: bar, launcher, notifications, wallpaper, night light, clipboard history, polkit
ringo-shell &
fcitx5 -d &
xset r rate 200 35
xset s 600 600
xss-lock -- slock &

exec dwm
