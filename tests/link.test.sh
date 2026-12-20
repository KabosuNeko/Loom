#!/bin/sh
# sh tests/link.test.sh: the files Settings writes to are copies, also where an older install linked them; a copy is kept; qs runs
set -eu
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir -p "$t/repo" "$t/home/.config/gtk-3.0"
cp -R home "$t/repo/"
ini="$t/home/.config/gtk-3.0/settings.ini"
ln -s ../../../repo/home/.config/gtk-3.0/settings.ini "$ini"
deploy() { (cd "$t/repo" && stow --restow --no-folding -t "$t/home" home) && HOME="$t/home" sh "$t/repo/home/.local/bin/loom-link"; }

deploy
for f in gtk-3.0/settings.ini qt6ct/qt6ct.conf; do
    { [ -f "$t/home/.config/$f" ] && [ ! -L "$t/home/.config/$f" ]; } || { echo "link: $f is not a copy"; exit 1; }
done
sed -i "s|^gtk-font-name=.*|gtk-font-name=Picked 13|" "$ini"
deploy
"$t/home/.local/bin/qs" --version >/dev/null || { echo "link: qs was not built"; exit 1; }
grep -q "Picked 13" "$ini" || { echo "link: an update lost the picked font"; exit 1; }
echo "link: ok"
