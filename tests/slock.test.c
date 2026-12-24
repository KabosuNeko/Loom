/* slock without a display (slock.test.sh makes the X calls below do nothing): the second press of a power button sends,
 * moving away takes the question back, a dead helper or an X error never kills slock, an open menu does not stop
 * the lock. Built and run by tests/all.sh. */
#define main slockmain
#include "../Suckless/slock/slock.c"
#undef main
#include <assert.h>

static char *class;

int
XSetClassHint(Display *dpy, Window w, XClassHint *h)
{
	class = h->res_class;
	return 0;
}

/* a window dwm manages and a popup; holder has the keyboard while it is mapped (ROOT always is) */
enum { MANAGED = 1, POPUP, ROOT };
static int unmapped[ROOT + 1], override[ROOT + 1] = { [POPUP] = 1 }, holder;

int
XGrabKeyboard(Display *dpy, Window w, Bool owner, int pmode, int kmode, Time t)
{
	return holder && !unmapped[holder] ? AlreadyGrabbed : GrabSuccess;
}

Status
XQueryTree(Display *dpy, Window w, Window *root, Window *parent, Window **wins, unsigned int *n)
{
	*wins = malloc(2 * sizeof(Window));
	(*wins)[0] = MANAGED;
	(*wins)[1] = POPUP;
	*n = 2;
	return 1;
}

Status
XGetWindowAttributes(Display *dpy, Window w, XWindowAttributes *wa)
{
	wa->override_redirect = override[w];
	wa->map_state = unmapped[w] ? IsUnmapped : IsViewable;
	return 1;
}

int
XChangeWindowAttributes(Display *dpy, Window w, unsigned long mask, XSetWindowAttributes *wa)
{
	override[w] = wa->override_redirect;
	return 1;
}

int
XUnmapWindow(Display *dpy, Window w)
{
	return unmapped[w] = 1;
}

/* X hands the request to the window manager instead when the window is not override-redirect */
int
XMapWindow(Display *dpy, Window w)
{
	return unmapped[w] = !override[w];
}

int
main(void)
{
	Screen screen = { 0 };
	struct xrandr rr = { 0 };
	XftFont f = { .height = 20 };
	char out[8] = "";
	static char x11[4096];
	int fd, back[2], x, y;

	assert(buttonat(1920, 1080, 960, 700) == -1);
	timefont = datefont = hintfont = &f;
	buttonpos(1920, 1080, 1, &x, &y);
	assert(buttonat(1920, 1080, x, y) == 1);
	assert(buttonat(1920, 1080, x - 1, y) == -1);
	assert(buttonat(1920, 1080, x, y + BUTTONH) == -1);

	/* the helper runs these instead of systemctl */
	assert(!pipe(back) && dup2(back[1], 1) == 1);
	powercmds[0][0] = powercmds[1][0] = "/bin/echo";
	fd = powerhelper();
	pressbutton(fd);
	assert(pressed == REST);
	selectbutton(0, 0);
	pressbutton(fd);
	assert(pressed == ASK);
	selectbutton(1, 0);
	assert(pressed == REST);
	pressbutton(fd);
	pressbutton(fd);
	pressbutton(fd);
	assert(pressed == SENT);
	assert(read(back[0], out, sizeof(out)) == 8 && !memcmp(out, "poweroff", 8));

	/* a command that fails shows on the button, which can then be pressed again */
	((_XPrivDisplay)x11)->fd = -1;
	powercmds[0][0] = "/bin/false";
	close(fd);
	wait(NULL);
	fd = powerhelper();
	selectbutton(0, 0);
	pressbutton(fd);
	pressbutton(fd);
	assert(!waitx((Display *)x11, &fd) && pressed == REFUSED);
	pressbutton(fd);
	assert(pressed == ASK);

	close(fd);
	wait(NULL);
	assert(!socketpair(AF_UNIX, SOCK_STREAM, 0, back) && !close(back[1]));
	selectbutton(1, 0);
	pressbutton(back[0]);
	pressbutton(back[0]);
	assert(pressed == REST);
	assert(!waitx((Display *)x11, back) && back[0] == -1);

	((_XPrivDisplay)x11)->screens = &screen;
	assert(lockscreen((Display *)x11, &rr, 0));
	assert(XSetErrorHandler(NULL) == ignorexerror);
	assert(class && !strcmp(class, "slock")); /* picom.conf keeps it opaque by this */

	/* GTK's menus grab with the app's own window, Qt's with the popup; every window stays as it was */
	for (holder = MANAGED; holder <= ROOT; holder++) {
		assert(!lockscreen((Display *)x11, &rr, 0) == (holder == ROOT));
		assert(!unmapped[MANAGED] && !unmapped[POPUP] && !override[MANAGED] && override[POPUP]);
	}
	fputs("slock: ok\n", stderr);
	return 0;
}
