#!/bin/sh
# Suckless/dwm/patches, applied in order to upstream dwm 6.8 (commit 5c30898), must give today's dwm sources.
set -eu
cd "$(dirname "$0")/.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
git archive 5c30898 Suckless/dwm | tar -x -C "$t" --strip-components=2
for p in cfacts-vanitygaps-6.4_combo attachaside-6.3 push_no_master-6.4 actualfullscreen-6.8 xrdb-6.4 loom-extbar-6.8 columns-6.8; do
	(cd "$t" && patch -p1 -s) < "Suckless/dwm/patches/dwm-$p.diff"
done
for f in dwm.c dock.c vanitygaps.c drw.c util.c Makefile config.mk; do
	cmp -s "$t/$f" "Suckless/dwm/$f" || { echo "patches: $f differs, regenerate Suckless/dwm/patches" >&2; exit 1; }
done
echo "patches: ok"
