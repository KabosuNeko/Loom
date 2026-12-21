#!/bin/sh
# builds slock.test.c with slock's own flags and runs it: no display, and echo stands in for systemctl
set -eu
cd "$(dirname "$0")/../Suckless/slock"
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
cp slock.c arg.h util.h explicit_bzero.c "$t"
cp config.def.h "$t/config.h"
sed "s|../Suckless/slock/slock.c|$t/slock.c|" ../../tests/slock.test.c > "$t/test.c"
printf 'include config.mk\n%s/test: ; ${CC} -Werror -o $@ %s/test.c %s/explicit_bzero.c ${CFLAGS} ${LIBS}\n' "$t" "$t" "$t" | make -s -f - "$t/test"
"$t/test"
