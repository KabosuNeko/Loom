/* See LICENSE file for copyright and license details.
 *
 * External bar support (loom-shell's bar, or any EWMH dock).
 *
 * - Windows typed _NET_WM_WINDOW_TYPE_DOCK are mapped but not managed: they
 *   never tile, never take a tag, and stay above tiled windows. Their
 *   _NET_WM_STRUT_PARTIAL (or _NET_WM_STRUT) is taken off the monitor's
 *   window area, so tiling leaves room for them.
 * - The root window carries _DWM_MONITORS, 9 CARDINALs per monitor in dwm's
 *   order: x, y, w, h, viewed tags, occupied tags, urgent tags, focused, layouts[] index.
 *   It is rewritten only when it changes, so `xprop -spy` sees real updates.
 * - A _NET_CURRENT_DESKTOP client message on the root views that tag index on
 *   the selected monitor (`xdotool set_desktop N`); _DWM_VIEW, _DWM_ACTIVATE, _DWM_CLOSE and
 *   _DWM_SETLAYOUT root properties are commands that need no ClientMessage tool (see dockrootproperty).
 */

#define MAXDOCKS 64

static int dockmanage(Window w);
static void dockrelayout(void);
static void dockinputhint(Window w);
static int dockunmap(Window w);
static int isdockwin(Window w);
static void dockproperty(Window w, Atom prop);
static void dockstruts(Monitor *m);
static void dockraise(void);
static int dockfocus(Window w);
static void dockrootmessage(XClientMessageEvent *cme);
static void dockpublish(void);
static int dockrootproperty(Atom prop);
static void docksetup(void);
static void dockrestoretags(Client *c);

static Window docks[MAXDOCKS];
/* the dock holding the keyboard: pointer crossings must not take it back */
static Window dockkeyboard;
static int ndocks;
static Atom atomdock, atomstrut, atomstrutpartial, atommonitors, atomview, atomactivate, atomclose, atomsetlayout, atomtags;

static int
isdocktype(Window w)
{
	int di, ret = 0;
	unsigned long i, n, dl;
	unsigned char *p = NULL;
	Atom da;

	if (XGetWindowProperty(dpy, w, netatom[NetWMWindowType], 0L, 32L, False, XA_ATOM,
		&da, &di, &n, &dl, &p) == Success && p) {
		for (i = 0; i < n && !ret; i++)
			ret = ((Atom *)p)[i] == atomdock;
		XFree(p);
	}
	return ret;
}

static int
isdockwin(Window w)
{
	int i;

	for (i = 0; i < ndocks; i++)
		if (docks[i] == w)
			return 1;
	return 0;
}

/* returns 1 when w is a dock and was handled, so manage() must not take it */
static int
dockmanage(Window w)
{
	if (!isdocktype(w))
		return 0;
	if (!isdockwin(w) && ndocks < MAXDOCKS) {
		docks[ndocks++] = w;
		XSelectInput(dpy, w, PropertyChangeMask|EnterWindowMask);
	}
	XMapRaised(dpy, w);
	dockinputhint(w); /* a launcher maps with its input hint already on */
	dockrelayout();
	return 1;
}

static void
dockrelayout(void)
{
	Monitor *m;

	for (m = mons; m; m = m->next)
		updatebarpos(m);
	arrange(NULL);
}

static int
dockunmap(Window w)
{
	int i;

	for (i = 0; i < ndocks && docks[i] != w; i++);
	if (i == ndocks)
		return 0;
	docks[i] = docks[--ndocks];
	if (dockkeyboard == w)
		dockkeyboard = None;
	dockrelayout();
	focus(NULL);
	return 1;
}

/* a dock that turns its input hint on (a launcher opening) takes the keyboard;
 * turning it off hands the keyboard back to the selected client */
static void
dockinputhint(Window w)
{
	XWMHints *wmh = XGetWMHints(dpy, w);
	Window cur;
	int rev;

	if (wmh && (wmh->flags & InputHint) && wmh->input) {
		dockkeyboard = w;
		XSetInputFocus(dpy, w, RevertToPointerRoot, CurrentTime);
	} else {
		if (dockkeyboard == w)
			dockkeyboard = None;
		XGetInputFocus(dpy, &cur, &rev);
		if (cur == w)
			focus(NULL);
	}
	if (wmh)
		XFree(wmh);
}

static void
dockproperty(Window w, Atom prop)
{
	if (prop == atomstrut || prop == atomstrutpartial)
		dockrelayout();
	else if (prop == XA_WM_HINTS)
		dockinputhint(w);
}

/* reads the 12 _NET_WM_STRUT_PARTIAL values, widening a plain _NET_WM_STRUT */
static int
getstrut(Window w, long s[12])
{
	int di, i, n = 0;
	unsigned long nitems, dl;
	unsigned char *p = NULL;
	Atom da;

	if (XGetWindowProperty(dpy, w, atomstrutpartial, 0L, 12L, False, XA_CARDINAL,
		&da, &di, &nitems, &dl, &p) == Success && p && nitems == 12)
		n = 12;
	else {
		if (p)
			XFree(p);
		p = NULL;
		if (XGetWindowProperty(dpy, w, atomstrut, 0L, 4L, False, XA_CARDINAL,
			&da, &di, &nitems, &dl, &p) == Success && p && nitems == 4)
			n = 4;
	}
	for (i = 0; i < 12; i++)
		s[i] = i < n ? ((long *)p)[i] : 0;
	if (p)
		XFree(p);
	if (n == 4) { /* full-length struts */
		s[5] = s[7] = sh - 1;
		s[9] = s[11] = sw - 1;
	}
	return n > 0;
}

/* a strut is measured from the screen edge; keep the part inside monitor m */
static void
dockstruts(Monitor *m)
{
	int i, t = 0, b = 0, l = 0, r = 0;
	long s[12];
	XWindowAttributes wa;

	for (i = 0; i < ndocks; i++) {
		if (!XGetWindowAttributes(dpy, docks[i], &wa) || wa.map_state != IsViewable
		|| !getstrut(docks[i], s))
			continue;
		if (s[0] && s[5] >= m->my && s[4] < m->my + m->mh)
			l = MAX(l, s[0] - m->mx);
		if (s[1] && s[7] >= m->my && s[6] < m->my + m->mh)
			r = MAX(r, m->mx + m->mw - (sw - s[1]));
		if (s[2] && s[9] >= m->mx && s[8] < m->mx + m->mw)
			t = MAX(t, s[2] - m->my);
		if (s[3] && s[11] >= m->mx && s[10] < m->mx + m->mw)
			b = MAX(b, m->my + m->mh - (sh - s[3]));
	}
	m->wx = m->mx + MAX(l, 0);
	m->ww = m->mw - MAX(l, 0) - MAX(r, 0);
	m->wy += MAX(t, 0);
	m->wh -= MAX(t, 0) + MAX(b, 0);
}

/* the monitor a dock is on; not recttomon(): that measures the window area, which a bar's own strut is taken off */
static Monitor *
dockmon(Window w)
{
	Monitor *m;
	XWindowAttributes wa;

	if (!XGetWindowAttributes(dpy, w, &wa))
		return NULL;
	for (m = mons; m && (wa.x + wa.width / 2 < m->mx || wa.x + wa.width / 2 >= m->mx + m->mw
		|| wa.y + wa.height / 2 < m->my || wa.y + wa.height / 2 >= m->my + m->mh); m = m->next);
	return m;
}

/* docks sit above tiled and floating windows; above a fullscreen one on their monitor only with the keyboard */
static void
dockraise(void)
{
	int i;
	Monitor *m;

	for (i = 0; i < ndocks; i++) {
		m = dockmon(docks[i]);
		if (docks[i] == dockkeyboard || !m || !m->sel || !m->sel->isfullscreen)
			XRaiseWindow(dpy, docks[i]);
	}
}

/* a dock asking for focus (a launcher's text field) gets it; dwm's
 * focusin() must then leave it alone instead of refocusing the client */
static int
dockfocus(Window w)
{
	if (!isdockwin(w))
		return 0;
	XSetInputFocus(dpy, w, RevertToPointerRoot, CurrentTime);
	return 1;
}

static void
dockrootmessage(XClientMessageEvent *cme)
{
	long i = cme->data.l[0];

	if (cme->message_type == netatom[NetCurrentDesktop] && i >= 0 && i < (long)LENGTH(tags))
		view(&(Arg){ .ui = 1 << i });
}

static void
dockpublish(void)
{
	static long last[9 * 16];
	static int nlast = -1;
	long v[9 * 16];
	int n = 0;
	Monitor *m;
	Client *c;
	unsigned int occ, urg;

	for (m = mons; m && n < (int)LENGTH(v); m = m->next) {
		occ = urg = 0;
		for (c = m->clients; c; c = c->next) {
			if (c->ptags != c->tags) {
				long d = ffs(c->tags) - 1;
				XChangeProperty(dpy, c->win, netatom[NetWMDesktop], XA_CARDINAL, 32,
					PropModeReplace, (unsigned char *)&d, 1);
				d = c->tags;
				XChangeProperty(dpy, c->win, atomtags, XA_CARDINAL, 32,
					PropModeReplace, (unsigned char *)&d, 1);
				c->ptags = c->tags;
			}
			occ |= c->tags;
			if (c->isurgent)
				urg |= c->tags;
		}
		v[n++] = m->mx;
		v[n++] = m->my;
		v[n++] = m->mw;
		v[n++] = m->mh;
		v[n++] = m->tagset[m->seltags];
		v[n++] = occ;
		v[n++] = urg;
		v[n++] = m == selmon;
		v[n++] = m->lt[m->sellt] - layouts;
	}
	if (n == nlast && !memcmp(v, last, n * sizeof *v))
		return;
	memcpy(last, v, n * sizeof *v);
	nlast = n;
	XChangeProperty(dpy, root, atommonitors, XA_CARDINAL, 32, PropModeReplace,
		(unsigned char *)v, n);
}

static void
docksetup(void)
{
	long ntags = LENGTH(tags);

	atomdock = XInternAtom(dpy, "_NET_WM_WINDOW_TYPE_DOCK", False);
	atomstrut = XInternAtom(dpy, "_NET_WM_STRUT", False);
	atomstrutpartial = XInternAtom(dpy, "_NET_WM_STRUT_PARTIAL", False);
	atommonitors = XInternAtom(dpy, "_DWM_MONITORS", False);
	atomview = XInternAtom(dpy, "_DWM_VIEW", False);
	atomactivate = XInternAtom(dpy, "_DWM_ACTIVATE", False);
	atomclose = XInternAtom(dpy, "_DWM_CLOSE", False);
	atomsetlayout = XInternAtom(dpy, "_DWM_SETLAYOUT", False);
	atomtags = XInternAtom(dpy, "_DWM_TAGS", False);
	XChangeProperty(dpy, root, netatom[NetNumberOfDesktops], XA_CARDINAL, 32,
		PropModeReplace, (unsigned char *)&ntags, 1);
}

/* reads a property of one number; 0 when there is none */
static int
getlong(Window w, Atom prop, long *v)
{
	int di, ok;
	unsigned long n, dl;
	unsigned char *p = NULL;
	Atom da;

	ok = XGetWindowProperty(dpy, w, prop, 0L, 1L, False, AnyPropertyType,
		&da, &di, &n, &dl, &p) == Success && p && n == 1;
	if (ok)
		*v = *(long *)p;
	if (p)
		XFree(p);
	return ok;
}

/* after a restart, a client goes back to the tags dockpublish left in its _DWM_TAGS;
 * a dwm older than that one left only the first, in _NET_WM_DESKTOP */
static void
dockrestoretags(Client *c)
{
	long v;

	if (getlong(c->win, atomtags, &v) && v & TAGMASK)
		c->tags = v & TAGMASK;
	else if (getlong(c->win, netatom[NetWMDesktop], &v) && v >= 0 && v < (long)LENGTH(tags))
		c->tags = 1 << v;
}

/* commands from a dock through root properties, so it needs no ClientMessage tool:
 *   xprop -root -f _DWM_VIEW 32c -set _DWM_VIEW <tag index>
 *   xprop -root -f _DWM_ACTIVATE 32c -set _DWM_ACTIVATE <window id>
 *   xprop -root -f _DWM_SETLAYOUT 32c -set _DWM_SETLAYOUT <layouts[] index>
 * every set is a PropertyNotify, even with the same value */
static int
dockrootproperty(Atom prop)
{
	long v;
	Client *c;

	if (prop != atomview && prop != atomactivate && prop != atomclose && prop != atomsetlayout)
		return 0;
	if (!getlong(root, prop, &v))
		return 1;
	if (prop == atomview) {
		if (v >= 0 && v < (long)LENGTH(tags))
			view(&(Arg){ .ui = 1 << v });
	} else if (prop == atomsetlayout) {
		/* the same layout again would make setlayout swap back to the previous one */
		if (v >= 0 && v < (long)LENGTH(layouts) - 1 && &layouts[v] != selmon->lt[selmon->sellt])
			setlayout(&(Arg){ .v = &layouts[v] });
	} else if ((c = wintoclient((Window)v)) && prop == atomclose) {
		sendevent(c, wmatom[WMDelete]);
	} else if (c) {
		if (c->mon != selmon) {
			unfocus(selmon->sel, 0);
			selmon = c->mon;
		}
		if (!ISVISIBLE(c))
			c->tags & TAGMASK ? view(&(Arg){ .ui = c->tags }) : togglescratch(NULL);
		focus(c);
		restack(selmon);
	}
	return 1;
}
