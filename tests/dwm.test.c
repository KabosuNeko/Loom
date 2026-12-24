/* dwm without a display: dwm.test.sh makes the other X calls do nothing. Built and run by tests/all.sh. */
#define main dwmmain
#include "dwm.c"
#include <assert.h>
#undef main

static Window raised[8];
static int nraised;
static long rootvalue;
static int mapped;

int
XRaiseWindow(Display *d, Window w)
{
	raised[nraised++ % 8] = w;
	return 0;
}

/* the bar of the monitor at x = 0 is window 1, the other's is 2 */
Status
XGetWindowAttributes(Display *d, Window w, XWindowAttributes *wa)
{
	*wa = (XWindowAttributes){ .x = w == 1 ? 0 : 800, .width = 800, .height = 20, .map_state = mapped };
	return 1;
}

int
XGetWindowProperty(Display *d, Window w, Atom p, long o, long l, Bool del, Atom t,
	Atom *at, int *fmt, unsigned long *n, unsigned long *after, unsigned char **data)
{
	*n = w == root;
	*data = NULL;
	if (w == root) {
		*data = malloc(sizeof(long));
		*(long *)*data = rootvalue;
	}
	return Success;
}

XModifierKeymap *
XGetModifierMapping(Display *d)
{
	static XModifierKeymap none;

	return &none;
}

int
main(void)
{
	static char x11[4096];
	static Clr cols[3];
	Clr *schemes[] = { cols, cols, cols };
	Fnt font = { 0 };
	Drw d = { .fonts = &font };
	Monitor *a, *b;
	Client full = { .win = 10, .tags = 1, .isfullscreen = 1, .isfloating = 1 };
	Client scratch = { .win = 11, .tags = scratchtag, .isfloating = 1 };

	dpy = (Display *)x11;
	root = 99;
	scheme = schemes;
	drw = &d;
	a = mons = selmon = createmon();
	b = a->next = createmon();
	a->mw = b->mw = b->mx = b->wx = a->ww = b->ww = 800;
	a->mh = b->mh = 600;
	/* the bars take their strip */
	a->wy = b->wy = 20;
	a->wh = b->wh = 580;
	a->showbar = b->showbar = 0;
	docks[ndocks++] = 1;
	docks[ndocks++] = 2;

	/* windows moving on b leave a's bar under a's fullscreen window */
	full.mon = a;
	attach(&full);
	attachstack(&full);
	a->sel = &full;
	for (selmon = b; selmon; selmon = selmon == b ? a : NULL) {
		nraised = 0;
		dockraise();
		assert(nraised == 1 && raised[0] == 2);
	}
	selmon = a;
	detach(&full);
	detachstack(&full);

	/* picked from a window list, the scratchpad shows on the tag in view */
	atomactivate = 7;
	rootvalue = scratch.win;
	scratch.mon = a;
	attach(&scratch);
	attachstack(&scratch);
	a->tagset[a->seltags] = 1 << 3;
	dockrootproperty(atomactivate);
	assert(a->tagset[a->seltags] == (1 << 3 | scratchtag) && a->sel == &scratch);

	/* a key that runs a command (volume) leaves it there */
	spawn(&(Arg){ .v = (const char *[]){ "/bin/true", NULL } });
	assert(a->tagset[a->seltags] & scratchtag);

	/* the last tag in view stays: with the scratchpad's alone, a new window would have none and be lost */
	toggleview(&(Arg){ .ui = 1 << 3 });
	assert(a->tagset[a->seltags] == (1 << 3 | scratchtag));

	/* a window opened meanwhile takes the tag in view, not the scratchpad's */
	manage(12, &(XWindowAttributes){ .width = 100, .height = 100 });
	assert(wintoclient(12)->tags == 1 << 3);

	/* nor does one sent to a monitor showing the scratchpad */
	a->tagset[a->seltags] |= scratchtag;
	sendmon(wintoclient(12), b);
	sendmon(wintoclient(12), a);
	assert(wintoclient(12)->tags == 1 << 3);

	/* slock unmaps a window for an instant to end its grab: still managed when it is back, dropped when it is not */
	mapped = IsViewable;
	unmapnotify(&(XEvent){ .xunmap = { .window = 12 } });
	unmapnotify(&(XEvent){ .xunmap = { .window = 2 } });
	assert(wintoclient(12) && isdockwin(2));
	mapped = IsUnmapped;
	unmapnotify(&(XEvent){ .xunmap = { .window = 12 } });
	unmapnotify(&(XEvent){ .xunmap = { .window = 2 } });
	assert(!wintoclient(12) && !isdockwin(2));
	puts("dwm: ok");
	return 0;
}
