#!/bin/sh
# builds dwm.test.c with dwm's own flags and runs it: no display, the X calls it reaches do nothing
set -eu
cd "$(dirname "$0")/../Suckless/dwm"
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
cp ./*.c ./*.h ../../tests/dwm.test.c "$t"
cp config.def.h "$t/config.h"
for f in XChangeProperty XCheckMaskEvent XConfigureWindow XDeleteProperty XFreeModifiermap XGrabButton \
	XMoveWindow XSendEvent XSetInputFocus XSetWindowBorder XSync XUngrabButton XGetWMHints XSetWMHints XMoveResizeWindow \
	XGetWMProtocols XGetWMNormalHints XGetTransientForHint XGetClassHint XGetTextProperty XMapWindow XSelectInput XGrabServer XUngrabServer; do echo "long $f(void) { return 0; }"; done > "$t/x11.c"
printf 'include config.mk\n%s/test: ; ${CC} -o $@ %s/dwm.test.c %s/x11.c %s/drw.c %s/util.c ${CFLAGS} ${LDFLAGS}\n' "$t" "$t" "$t" "$t" "$t" \
	| make -s -f - "$t/test"
"$t/test"
