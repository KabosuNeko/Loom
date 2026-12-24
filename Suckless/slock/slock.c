/* See LICENSE file for license details. */
#define _XOPEN_SOURCE 500
#if HAVE_SHADOW_H
#include <shadow.h>
#endif

#include <ctype.h>
#include <errno.h>
#include <grp.h>
#include <pwd.h>
#include <stdarg.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <locale.h>
#include <poll.h>
#include <stdint.h>
#include <time.h>
#include <spawn.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <X11/cursorfont.h>
#include <X11/extensions/Xrandr.h>
#include <X11/keysym.h>
#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <X11/Xatom.h>
#include <X11/XKBlib.h>
#include <X11/Xresource.h>
#include <X11/Xft/Xft.h>

#include "arg.h"
#include "util.h"

#define POINTERMASK (ButtonPressMask | ButtonReleaseMask | PointerMotionMask)
#define LIMIT(x, lo, hi) ((x) < (lo) ? (lo) : (x) > (hi) ? (hi) : (x))

char *argv0;

enum {
	INIT,
	INPUT,
	FAILED,
	NUMCOLS
};

struct lock {
	int screen;
	Window root, win;
	Pixmap pmap;
	unsigned long colors[NUMCOLS];
	Pixmap bg;            /* the blurred wallpaper, or None: the INIT colour */
	Pixmap buf;           /* drawn here, then copied, so typing does not flicker */
	unsigned int bw, bh;
	XftDraw *draw;
};

/* the clock and the password line; no font means no text, never a failed lock */
static XftFont *timefont, *datefont, *hintfont;
static XftColor textcolor, dimcolor, inputcolor, failedcolor, bgcolor, cardcolor;
static Cursor hidden, arrow;

/* the power buttons: what each says at rest, when it asks for a second press, once sent, and when refused */
#define BUTTONW 210
#define BUTTONH 44
#define BUTTONGAP 12
enum { REST, ASK, SENT, REFUSED };
static const char *labels[][4] = {
	{ "󰜉  Reboot", "󰜉  Reboot?", "󰜉  Rebooting...", "󰜉  Refused" },
	{ "󰐥  Shutdown", "󰐥  Shutdown?", "󰐥  Shutting down...", "󰐥  Refused" },
};
static char *powercmds[][3] = {
	{ "/usr/bin/systemctl", "reboot", NULL },
	{ "/usr/bin/systemctl", "poweroff", NULL },
};
#define NBUTTONS ((int)(sizeof(labels) / sizeof(labels[0])))
/* tabbed: chosen with Tab, not the pointer; only then does Enter press it */
static int selected = -1, tabbed, pressed = REST;

struct xrandr {
	int active;
	int evbase;
	int errbase;
};

#include "config.h"

static void
die(const char *errstr, ...)
{
	va_list ap;

	va_start(ap, errstr);
	vfprintf(stderr, errstr, ap);
	va_end(ap);
	exit(1);
}

#ifdef __linux__
#include <fcntl.h>
#include <linux/oom.h>

static void
dontkillme(void)
{
	FILE *f;
	const char oomfile[] = "/proc/self/oom_score_adj";

	if (!(f = fopen(oomfile, "w"))) {
		if (errno == ENOENT)
			return;
		die("slock: fopen %s: %s\n", oomfile, strerror(errno));
	}
	fprintf(f, "%d", OOM_SCORE_ADJ_MIN);
	if (fclose(f)) {
		if (errno == EACCES)
			die("slock: unable to disable OOM killer. "
			    "Make sure to suid or sgid slock.\n");
		else
			die("slock: fclose %s: %s\n", oomfile, strerror(errno));
	}
}
#endif

static const char *
gethash(void)
{
	const char *hash;
	struct passwd *pw;

	/* Check if the current user has a password entry */
	errno = 0;
	if (!(pw = getpwuid(getuid()))) {
		if (errno)
			die("slock: getpwuid: %s\n", strerror(errno));
		else
			die("slock: cannot retrieve password entry\n");
	}
	hash = pw->pw_passwd;

#if HAVE_SHADOW_H
	if (!strcmp(hash, "x")) {
		struct spwd *sp;
		if (!(sp = getspnam(pw->pw_name)))
			die("slock: getspnam: cannot retrieve shadow entry. "
			    "Make sure to suid or sgid slock.\n");
		hash = sp->sp_pwdp;
	}
#else
	if (!strcmp(hash, "*")) {
#ifdef __OpenBSD__
		if (!(pw = getpwuid_shadow(getuid())))
			die("slock: getpwnam_shadow: cannot retrieve shadow entry. "
			    "Make sure to suid or sgid slock.\n");
		hash = pw->pw_passwd;
#else
		die("slock: getpwuid: cannot retrieve shadow entry. "
		    "Make sure to suid or sgid slock.\n");
#endif /* __OpenBSD__ */
	}
#endif /* HAVE_SHADOW_H */

	return hash;
}

/* A child that runs the power commands as the caller: slock itself becomes nobody, whom logind refuses.
 * Forked before the password hash is read. Returns the socket that takes a button's index and answers
 * with a byte when its command failed; closing it ends the child. */
static int
powerhelper(void)
{
	extern char **environ;
	int fd[2];
	int status;
	unsigned char i;
	pid_t pid;

	if (socketpair(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0, fd) < 0)
		die("slock: socketpair: %s\n", strerror(errno));
	if ((pid = fork()) < 0)
		die("slock: fork: %s\n", strerror(errno));
	if (pid) {
		close(fd[1]);
		return fd[0];
	}
	close(fd[0]);
	if (setuid(getuid()) < 0)
		_exit(1);
	while (read(fd[1], &i, 1) == 1)
		if (i < NBUTTONS && (posix_spawn(&pid, powercmds[i][0], NULL, NULL, powercmds[i], environ) ||
		    waitpid(pid, &status, 0) < 0 || status) && send(fd[1], &i, 1, MSG_NOSIGNAL) != 1)
			break;
	_exit(0);
}

static void
selectbutton(int i, int bytab)
{
	if (i != selected)
		pressed = REST;
	selected = i;
	tabbed = bytab;
}

/* the first press asks, the second sends */
static void
pressbutton(int fd)
{
	unsigned char i = selected;

	if (selected < 0 || pressed == SENT)
		return;
	/* no SIGPIPE when the helper is gone: a dead slock is an unlocked screen */
	if (pressed != ASK)
		pressed = ASK;
	else
		pressed = send(fd, &i, 1, MSG_NOSIGNAL) == 1 ? SENT : REST;
}

/* the top left corner of button i on a w x h screen, under the lines draw() centres */
static void
buttonpos(int w, int h, int i, int *x, int *y)
{
	*x = (w - NBUTTONS * BUTTONW - (NBUTTONS - 1) * BUTTONGAP) / 2 + i * (BUTTONW + BUTTONGAP);
	*y = h / 2 + 38 + datefont->height + 2 * hintfont->height + 40;
}

/* the button at a point, or -1; without fonts none is drawn */
static int
buttonat(int w, int h, int px, int py)
{
	int i, x, y;

	if (!timefont || !datefont || !hintfont)
		return -1;
	for (i = 0; i < NBUTTONS; i++) {
		buttonpos(w, h, i, &x, &y);
		if (px >= x && px < x + BUTTONW && py >= y && py < y + BUTTONH)
			return i;
	}
	return -1;
}

/* 1 when X has something to read, 0 to redraw: the minute turned or a power command was refused */
static int
waitx(Display *dpy, int *powerfd)
{
	struct pollfd p[] = {
		{ .fd = ConnectionNumber(dpy), .events = POLLIN }, { .fd = *powerfd, .events = POLLIN },
	};
	unsigned char i;

	if (poll(p, 2, 1000 * (60 - time(NULL) % 60)) <= 0) {
		pressed = REST;
		return 0;
	}
	if (!p[1].revents)
		return 1;
	if (read(*powerfd, &i, 1) != 1)
		*powerfd = -1; /* the helper is gone: poll skips it, a press goes back to rest */
	else if (pressed == SENT)
		pressed = REFUSED;
	return 0;
}

static void
centre(Display *dpy, struct lock *lock, XftFont *f, XftColor *c, int w, int y, const char *t)
{
	XGlyphInfo e;

	XftTextExtentsUtf8(dpy, f, (FcChar8 *)t, strlen(t), &e);
	XftDrawStringUtf8(lock->draw, c, f, (w - e.xOff) / 2, y, (FcChar8 *)t, strlen(t));
}

static void
drawbutton(struct lock *lock, Display *dpy, int w, int h, int i)
{
	const char *t = labels[i][i == selected ? pressed : REST];
	int x, y, on = i == selected && pressed != REST;
	XGlyphInfo e;

	buttonpos(w, h, i, &x, &y);
	if (i == selected)
		XftDrawRect(lock->draw, &inputcolor, x - 1, y - 1, BUTTONW + 2, BUTTONH + 2);
	if (!on)
		XftDrawRect(lock->draw, &cardcolor, x, y, BUTTONW, BUTTONH);
	XftTextExtentsUtf8(dpy, hintfont, (FcChar8 *)t, strlen(t), &e);
	XftDrawStringUtf8(lock->draw, on ? &bgcolor : &textcolor, hintfont, x + (BUTTONW - e.xOff) / 2,
	                  y + (BUTTONH + hintfont->ascent - hintfont->descent) / 2, (FcChar8 *)t, strlen(t));
}

/* the lock screen: wallpaper, time and date, then a dot per typed character (16 at most),
 * "Wrong password" after a failure or a hint when empty, a Caps Lock warning and the power buttons.
 * state is INIT, INPUT or FAILED.
 * shortcut: centred on the whole X screen, so it straddles two side-by-side monitors; use XRRGetMonitors to centre on each. */
static void
draw(Display *dpy, struct lock *lock, unsigned int len, int state, int caps)
{
	char t[32], d[64], dots[16 * 4 + 1] = "";
	time_t now = time(NULL);
	struct tm *tm = localtime(&now);
	Window r;
	GC gc = DefaultGC(dpy, lock->screen);
	int x, y, mid;
	unsigned int w, h, b, depth, i;

	XGetGeometry(dpy, lock->win, &r, &x, &y, &w, &h, &b, &depth);
	if (!lock->buf || lock->bw != w || lock->bh != h) {
		if (lock->draw)
			XftDrawDestroy(lock->draw);
		if (lock->buf)
			XFreePixmap(dpy, lock->buf);
		lock->buf = XCreatePixmap(dpy, lock->win, w, h, depth);
		lock->draw = XftDrawCreate(dpy, lock->buf, DefaultVisual(dpy, lock->screen),
		                           DefaultColormap(dpy, lock->screen));
		lock->bw = w;
		lock->bh = h;
	}
	if (lock->bg) {
		XSetTile(dpy, gc, lock->bg);
		XSetFillStyle(dpy, gc, FillTiled);
	} else {
		XSetForeground(dpy, gc, lock->colors[INIT]);
	}
	XFillRectangle(dpy, lock->buf, gc, 0, 0, w, h);
	XSetFillStyle(dpy, gc, FillSolid);

	if (timefont && datefont && hintfont) {
		mid = (int)h / 2 - 40;
		if (showclock) {
			strftime(t, sizeof(t), timeformat, tm);
			strftime(d, sizeof(d), dateformat, tm);
			centre(dpy, lock, timefont, &textcolor, w, mid, t);
			centre(dpy, lock, datefont, &dimcolor, w, mid + datefont->height + 8, d);
		}
		mid += datefont->height + 8;
		if (*message)
			centre(dpy, lock, hintfont, &dimcolor, w, mid + 35, message);
		mid += 70;
		if (len) {
			for (i = 0; i < len && i < 16; i++)
				strcat(dots, i ? " ●" : "●");
			centre(dpy, lock, datefont, &inputcolor, w, mid, dots);
		} else if (state == FAILED) {
			centre(dpy, lock, hintfont, &failedcolor, w, mid, "Wrong password");
		} else {
			centre(dpy, lock, hintfont, &dimcolor, w, mid, "Type your password to unlock");
		}
		if (caps)
			centre(dpy, lock, hintfont, &failedcolor, w, mid + hintfont->height + 14, "Caps Lock is on");
		for (i = 0; i < NBUTTONS; i++)
			drawbutton(lock, dpy, w, h, i);
	}
	XCopyArea(dpy, lock->buf, lock->win, gc, 0, 0, w, h, 0, 0);
	XFlush(dpy);
}

/* one blur pass along a line of n pixels, step apart: the average of the 2r+1 around each, edges repeated */
static void
boxline(uint32_t *p, int n, int step, int r, uint32_t *tmp)
{
	unsigned int s[3] = { 0, 0, 0 }, k, d = 2 * r + 1;
	int i;

#define AT(i) tmp[(i) < 0 ? 0 : (i) >= n ? n - 1 : (i)]
	for (i = 0; i < n; i++)
		tmp[i] = p[i * step];
	for (i = -r; i <= r; i++) {
		k = AT(i);
		s[0] += k >> 16 & 0xff; s[1] += k >> 8 & 0xff; s[2] += k & 0xff;
	}
	for (i = 0; i < n; i++) {
		p[i * step] = (s[0] / d) << 16 | (s[1] / d) << 8 | s[2] / d;
		k = AT(i - r);
		s[0] -= k >> 16 & 0xff; s[1] -= k >> 8 & 0xff; s[2] -= k & 0xff;
		k = AT(i + r + 1);
		s[0] += k >> 16 & 0xff; s[1] += k >> 8 & 0xff; s[2] += k & 0xff;
	}
#undef AT
}

static int
ignorexerror(Display *dpy, XErrorEvent *e)
{
	(void)dpy;
	(void)e;
	return 0;
}

/* the wallpaper feh left on the root window (_XROOTPMAP_ID), blurred and darkened towards the INIT colour:
 * only the wallpaper, never what windows show. None when there is none, or the visual is not 24-bit RGB. */
static Pixmap
background(Display *dpy, struct lock *lock)
{
	Atom prop = XInternAtom(dpy, "_XROOTPMAP_ID", True), type;
	XImage *img = NULL;
	Visual *vis;
	XColor c;
	Pixmap src = None, pm = None;
	Window r;
	unsigned char *data = NULL;
	unsigned long n, after;
	unsigned int w = 0, h = 0, b, depth = 0, init, k;
	int fmt, x, y, pass, ok = 0;
	uint32_t *px, *tmp;

	if (prop == None || XGetWindowProperty(dpy, lock->root, prop, 0, 1, False, XA_PIXMAP, &type,
	                                       &fmt, &n, &after, &data) != Success || !data)
		return None;
	if (n == 1 && fmt == 32)
		src = *(Pixmap *)data;
	XFree(data);
	if (!src)
		return None;
	if (XGetGeometry(dpy, src, &r, &x, &y, &w, &h, &b, &depth) &&
	    depth == (unsigned int)DefaultDepth(dpy, lock->screen))
		img = XGetImage(dpy, src, 0, 0, w, h, AllPlanes, ZPixmap);
	if (!img)
		return None;
	/* a pixmap's image carries no channel masks: the screen's visual has them */
	vis = DefaultVisual(dpy, lock->screen);
	if (img->bits_per_pixel == 32 && vis->red_mask == 0xff0000 && vis->green_mask == 0xff00 &&
	    vis->blue_mask == 0xff && (tmp = malloc(sizeof(*tmp) * (w > h ? w : h)))) {
		XParseColor(dpy, DefaultColormap(dpy, lock->screen), colorname[INIT], &c);
		init = (c.red >> 8) << 16 | (c.green >> 8) << 8 | c.blue >> 8;
		for (pass = 0; blurradius > 0 && pass < 3; pass++) {
			for (y = 0; y < (int)h; y++)
				boxline((uint32_t *)(img->data + y * img->bytes_per_line), w, 1, blurradius, tmp);
			for (x = 0; x < (int)w; x++)
				boxline((uint32_t *)img->data + x, h, img->bytes_per_line / 4, blurradius, tmp);
		}
		free(tmp);
		for (y = 0; y < (int)h; y++) {
			px = (uint32_t *)(img->data + y * img->bytes_per_line);
			for (x = 0; x < (int)w; x++) {
				k = px[x];
#define MIX(sh) ((((k >> sh & 0xff) * (100 - dim) + (init >> sh & 0xff) * dim) / 100) << sh)
				px[x] = MIX(16) | MIX(8) | MIX(0);
#undef MIX
			}
		}
		ok = 1;
	}
	if (ok) {
		pm = XCreatePixmap(dpy, lock->root, w, h, depth);
		XPutImage(dpy, pm, DefaultGC(dpy, lock->screen), img, 0, 0, 0, 0, w, h);
	}
	XDestroyImage(img);
	return pm;
}

static void
readpw(Display *dpy, struct xrandr *rr, struct lock **locks, int nscreens,
       const char *hash, int powerfd)
{
	XRRScreenChangeNotifyEvent *rre;
	char buf[32], passwd[256], *inputhash;
	int num, screen, running, failure, held, pointer, i;
	unsigned int len, color, caps;
	KeySym ksym;
	XEvent ev;

	len = 0;
	running = 1;
	failure = held = pointer = 0;
	color = INIT;
	caps = 0;
	XkbGetIndicatorState(dpy, XkbUseCoreKbd, &caps);
	caps &= 1;
	/* a held key then repeats without releases, so holding Enter is one press of a button */
	XkbSetDetectableAutoRepeat(dpy, True, NULL);
	for (screen = 0; screen < nscreens; screen++)
		draw(dpy, locks[screen], len, color, caps);

	while (running) {
		if (!XPending(dpy) && !waitx(dpy, &powerfd)) {
			for (screen = 0; screen < nscreens; screen++)
				draw(dpy, locks[screen], len, color, caps);
			continue;
		}
		XNextEvent(dpy, &ev);
		if (ev.type == KeyPress) {
			if (pointer)
				XChangeActivePointerGrab(dpy, POINTERMASK, hidden, CurrentTime);
			pointer = 0;
			explicit_bzero(&buf, sizeof(buf));
			num = XLookupString(&ev.xkey, buf, sizeof(buf), &ksym, 0);
			if (IsKeypadKey(ksym)) {
				if (ksym == XK_KP_Enter)
					ksym = XK_Return;
				else if (ksym >= XK_KP_0 && ksym <= XK_KP_9)
					ksym = (ksym - XK_KP_0) + XK_0;
			}
			if (IsFunctionKey(ksym) ||
			    IsKeypadKey(ksym) ||
			    IsMiscFunctionKey(ksym) ||
			    IsPFKey(ksym) ||
			    IsPrivateKeypadKey(ksym))
				continue;
			/* the state is from before this key: Caps Lock itself flips it */
			caps = !!(ev.xkey.state & LockMask) ^ (ksym == XK_Caps_Lock);
			switch (ksym) {
			case XK_Tab:
			case XK_ISO_Left_Tab:
				/* through the buttons and back to the password, Shift+Tab the other way */
				if (timefont && datefont && hintfont)
					selectbutton((selected + 1 + (ksym == XK_Tab ? 1 : NBUTTONS)) %
					             (NBUTTONS + 1) - 1, 1);
				break;
			case XK_Return:
				if (tabbed && selected >= 0 && !len) {
					if (!held)
						pressbutton(powerfd);
					held = 1;
					break;
				}
				passwd[len] = '\0';
				errno = 0;
				if (!(inputhash = crypt(passwd, hash)))
					fprintf(stderr, "slock: crypt: %s\n", strerror(errno));
				else
					running = !!strcmp(inputhash, hash);
				if (running) {
					XBell(dpy, 100);
					failure = 1;
				}
				explicit_bzero(&passwd, sizeof(passwd));
				len = 0;
				break;
			case XK_Escape:
				selectbutton(-1, 0);
				explicit_bzero(&passwd, sizeof(passwd));
				len = 0;
				break;
			case XK_BackSpace:
				if (len)
					passwd[--len] = '\0';
				break;
			default:
				if (num && !iscntrl((int)buf[0]) &&
				    (len + num < sizeof(passwd))) {
					memcpy(passwd + len, buf, num);
					len += num;
					failure = 0;
					selectbutton(-1, 0);
				} else if (buf[0] == '\025') { /* ctrl-u clears input */
					explicit_bzero(&passwd, sizeof(passwd));
					len = 0;
				}
				break;
			}
			color = len ? INPUT : failure ? FAILED : INIT;
			if (running)
				for (screen = 0; screen < nscreens; screen++)
					draw(dpy, locks[screen], len, color, caps);
		} else if (ev.type == KeyRelease) {
			held = 0;
		} else if (ev.type == MotionNotify || ev.type == ButtonPress) {
			if (!pointer)
				XChangeActivePointerGrab(dpy, POINTERMASK, arrow, CurrentTime);
			pointer = 1;
			num = selected;
			i = buttonat(locks[0]->bw, locks[0]->bh, ev.xmotion.x_root, ev.xmotion.y_root);
			/* a pointer elsewhere leaves a button chosen with Tab alone */
			if (i != selected && (i >= 0 || !tabbed))
				selectbutton(i, 0);
			if (ev.type == ButtonPress && ev.xbutton.button == Button1 && i >= 0)
				pressbutton(powerfd);
			else if (selected == num)
				continue;
			for (screen = 0; screen < nscreens; screen++)
				draw(dpy, locks[screen], len, color, caps);
		} else if (rr->active && ev.type == rr->evbase + RRScreenChangeNotify) {
			rre = (XRRScreenChangeNotifyEvent*)&ev;
			for (screen = 0; screen < nscreens; screen++) {
				if (locks[screen]->win == rre->window) {
					if (rre->rotation == RR_Rotate_90 ||
					    rre->rotation == RR_Rotate_270)
						XResizeWindow(dpy, locks[screen]->win,
						              rre->height, rre->width);
					else
						XResizeWindow(dpy, locks[screen]->win,
						              rre->width, rre->height);
					draw(dpy, locks[screen], len, color, caps);
					break;
				}
			}
		} else if (ev.type == Expose) {
			for (screen = 0; screen < nscreens; screen++)
				if (locks[screen]->win == ev.xexpose.window && !ev.xexpose.count)
					draw(dpy, locks[screen], len, color, caps);
		} else {
			for (screen = 0; screen < nscreens; screen++)
				XRaiseWindow(dpy, locks[screen]->win);
		}
	}
}

/* slock.init, slock.input and slock.failed from xrdb (loom-shell's colour scheme) override config.h */
static void
loadcolors(Display *dpy)
{
	static const char *res[NUMCOLS] = {
		[INIT] = "slock.init", [INPUT] = "slock.input", [FAILED] = "slock.failed",
	};
	char *rms, *type;
	XrmDatabase db;
	XrmValue v;
	int i;

	XrmInitialize();
	if (!(rms = XResourceManagerString(dpy)) || !(db = XrmGetStringDatabase(rms)))
		return;
	/* the database stays alive: colorname points into it */
	for (i = 0; i < NUMCOLS; i++)
		if (XrmGetResource(db, res[i], res[i], &type, &v) && v.addr)
			colorname[i] = v.addr;
	if (XrmGetResource(db, "slock.text", "slock.text", &type, &v) && v.addr)
		textname = v.addr;
	if (XrmGetResource(db, "slock.blur", "slock.blur", &type, &v) && v.addr)
		blurradius = LIMIT(atoi(v.addr), 0, 60);
	if (XrmGetResource(db, "slock.dim", "slock.dim", &type, &v) && v.addr)
		dim = LIMIT(atoi(v.addr), 0, 90);
	if (XrmGetResource(db, "slock.clock", "slock.clock", &type, &v) && v.addr)
		showclock = atoi(v.addr) != 0;
	if (XrmGetResource(db, "slock.message", "slock.message", &type, &v) && v.addr)
		message = v.addr;
}

static void
loadclock(Display *dpy)
{
	int s = DefaultScreen(dpy);
	Visual *v = DefaultVisual(dpy, s);
	Colormap cm = DefaultColormap(dpy, s);
	XRenderColor faded, card;

	setlocale(LC_TIME, "");

	timefont = XftFontOpenName(dpy, s, timefontname);
	datefont = XftFontOpenName(dpy, s, datefontname);
	hintfont = XftFontOpenName(dpy, s, hintfontname);
	if (!XftColorAllocName(dpy, v, cm, textname, &textcolor) ||
	    !XftColorAllocName(dpy, v, cm, colorname[INPUT], &inputcolor) ||
	    !XftColorAllocName(dpy, v, cm, colorname[FAILED], &failedcolor) ||
	    !XftColorAllocName(dpy, v, cm, colorname[INIT], &bgcolor)) {
		timefont = NULL;
		return;
	}
	faded = textcolor.color;
	faded.alpha = 0xaaaa;
	/* mixed here: XftDrawRect does not blend */
	card = bgcolor.color;
	card.red += (textcolor.color.red - card.red) / 10;
	card.green += (textcolor.color.green - card.green) / 10;
	card.blue += (textcolor.color.blue - card.blue) / 10;
	if (!XftColorAllocValue(dpy, v, cm, &faded, &dimcolor) ||
	    !XftColorAllocValue(dpy, v, cm, &card, &cardcolor))
		timefont = NULL;
}

/* how many of the pointer and the keyboard are grabbed, after trying for those that are not */
static int
grabinput(Display *dpy, Window root, int *ptgrab, int *kbgrab)
{
	if (*ptgrab != GrabSuccess)
		*ptgrab = XGrabPointer(dpy, root, False, POINTERMASK, GrabModeAsync,
		                       GrabModeAsync, None, hidden, CurrentTime);
	if (*kbgrab != GrabSuccess)
		*kbgrab = XGrabKeyboard(dpy, root, True, GrabModeAsync, GrabModeAsync, CurrentTime);
	return (*ptgrab == GrabSuccess) + (*kbgrab == GrabSuccess);
}

/* X ends a grab when its window is unmapped: an open menu's, on the popup (Qt) or the app's own window (GTK).
 * Unmap each window for an instant until the input is free; the server is held, so nobody sees one missing
 * (dwm's unmapnotify looks again).
 * shortcut: a grab on the root window (slop, dmenu) cannot be ended and still stops the lock. */
static int
breakgrabs(Display *dpy, Window root, int held, int *ptgrab, int *kbgrab)
{
	XWindowAttributes wa;
	XSetWindowAttributes own;
	Window r, parent, focus, *wins = NULL;
	unsigned int n = 0;
	int revert;

	XGrabServer(dpy);
	XGetInputFocus(dpy, &focus, &revert);
	if (!XQueryTree(dpy, root, &r, &parent, &wins, &n))
		n = 0;
	while (held < 2 && n--) {
		if (!XGetWindowAttributes(dpy, wins[n], &wa) || wa.map_state != IsViewable)
			continue;
		/* without this flag X asks the window manager to map it */
		own.override_redirect = True;
		XChangeWindowAttributes(dpy, wins[n], CWOverrideRedirect, &own);
		XUnmapWindow(dpy, wins[n]);
		held = grabinput(dpy, root, ptgrab, kbgrab);
		XMapWindow(dpy, wins[n]);
		own.override_redirect = wa.override_redirect;
		XChangeWindowAttributes(dpy, wins[n], CWOverrideRedirect, &own);
	}
	/* unmapping the focused window dropped the focus */
	XSetInputFocus(dpy, focus, revert, CurrentTime);
	XUngrabServer(dpy);
	if (wins)
		XFree(wins);
	return held;
}

static struct lock *
lockscreen(Display *dpy, struct xrandr *rr, int screen)
{
	char curs[] = {0, 0, 0, 0, 0, 0, 0, 0};
	int i, held, ptgrab, kbgrab;
	struct lock *lock;
	XColor color, dummy;
	XSetWindowAttributes wa;
	XClassHint class = { "slock", "slock" };

	if (dpy == NULL || screen < 0 || !(lock = malloc(sizeof(struct lock))))
		return NULL;

	lock->screen = screen;
	lock->root = RootWindow(dpy, lock->screen);
	lock->bg = lock->buf = None;
	lock->bw = lock->bh = 0;
	lock->draw = NULL;

	for (i = 0; i < NUMCOLS; i++) {
		XAllocNamedColor(dpy, DefaultColormap(dpy, lock->screen),
		                 colorname[i], &color, &dummy);
		lock->colors[i] = color.pixel;
	}

	/* init */
	wa.override_redirect = 1;
	wa.background_pixel = lock->colors[INIT];
	lock->win = XCreateWindow(dpy, lock->root, 0, 0,
	                          DisplayWidth(dpy, lock->screen),
	                          DisplayHeight(dpy, lock->screen),
	                          0, DefaultDepth(dpy, lock->screen),
	                          CopyFromParent,
	                          DefaultVisual(dpy, lock->screen),
	                          CWOverrideRedirect | CWBackPixel, &wa);
	/* picom.conf keeps the lock opaque by this */
	XSetClassHint(dpy, lock->win, &class);
	lock->pmap = XCreateBitmapFromData(dpy, lock->win, curs, 8, 8);
	hidden = XCreatePixmapCursor(dpy, lock->pmap, lock->pmap,
	                             &color, &color, 0, 0);
	XDefineCursor(dpy, lock->win, hidden);

	/* the default handler exits on an X error, and a dead slock is an unlocked screen */
	XSetErrorHandler(ignorexerror);

	/* Try to grab mouse pointer *and* keyboard for 600ms, then take them from an open menu, else fail the lock */
	ptgrab = kbgrab = -1;
	for (i = 0; (held = grabinput(dpy, lock->root, &ptgrab, &kbgrab)) < 2 && i < 6; i++)
		usleep(100000);
	if (held < 2)
		held = breakgrabs(dpy, lock->root, held, &ptgrab, &kbgrab);

	/* input is grabbed: we can lock the screen */
	if (held == 2) {
		XSelectInput(dpy, lock->win, ExposureMask);
		XMapRaised(dpy, lock->win);
		if (rr->active)
			XRRSelectInput(dpy, lock->win, RRScreenChangeNotifyMask);

		XSelectInput(dpy, lock->root, SubstructureNotifyMask);
		return lock;
	}

	/* we couldn't grab all input: fail out */
	if (ptgrab != GrabSuccess)
		fprintf(stderr, "slock: unable to grab mouse pointer for screen %d\n",
		        screen);
	if (kbgrab != GrabSuccess)
		fprintf(stderr, "slock: unable to grab keyboard for screen %d\n",
		        screen);
	return NULL;
}

static void
usage(void)
{
	die("usage: slock [-v] [cmd [arg ...]]\n");
}

int
main(int argc, char **argv) {
	struct xrandr rr;
	struct lock **locks;
	struct passwd *pwd;
	struct group *grp;
	uid_t duid;
	gid_t dgid;
	const char *hash;
	Display *dpy;
	int s, nlocks, nscreens, powerfd;

	ARGBEGIN {
	case 'v':
		puts("slock-"VERSION);
		return 0;
	default:
		usage();
	} ARGEND

	/* validate drop-user and -group */
	errno = 0;
	if (!(pwd = getpwnam(user)))
		die("slock: getpwnam %s: %s\n", user,
		    errno ? strerror(errno) : "user entry not found");
	duid = pwd->pw_uid;
	errno = 0;
	if (!(grp = getgrnam(group)))
		die("slock: getgrnam %s: %s\n", group,
		    errno ? strerror(errno) : "group entry not found");
	dgid = grp->gr_gid;

	powerfd = powerhelper();
#ifdef __linux__
	dontkillme();
#endif

	hash = gethash();
	errno = 0;
	if (!crypt("", hash))
		die("slock: crypt: %s\n", strerror(errno));

	if (!(dpy = XOpenDisplay(NULL)))
		die("slock: cannot open display\n");
	/* fonts and colours as the user: fontconfig reads the caller's config and writes caches, never as root */
	if (seteuid(getuid()) < 0)
		die("slock: seteuid: %s\n", strerror(errno));
	loadcolors(dpy);
	loadclock(dpy);
	arrow = XCreateFontCursor(dpy, XC_left_ptr);
	if (seteuid(0) < 0)
		die("slock: seteuid: %s\n", strerror(errno));

	/* drop privileges */
	if (setgroups(0, NULL) < 0)
		die("slock: setgroups: %s\n", strerror(errno));
	if (setgid(dgid) < 0)
		die("slock: setgid: %s\n", strerror(errno));
	if (setuid(duid) < 0)
		die("slock: setuid: %s\n", strerror(errno));

	/* check for Xrandr support */
	rr.active = XRRQueryExtension(dpy, &rr.evbase, &rr.errbase);

	/* get number of screens in display "dpy" and blank them */
	nscreens = ScreenCount(dpy);
	if (!(locks = calloc(nscreens, sizeof(struct lock *))))
		die("slock: out of memory\n");
	for (nlocks = 0, s = 0; s < nscreens; s++) {
		if ((locks[s] = lockscreen(dpy, &rr, s)) != NULL)
			nlocks++;
		else
			break;
	}
	XSync(dpy, 0);

	/* did we manage to lock everything? */
	if (nlocks != nscreens)
		return 1;

	/* run post-lock command */
	if (argc > 0) {
		pid_t pid;
		extern char **environ;
		int err = posix_spawnp(&pid, argv[0], NULL, NULL, argv, environ);
		if (err) {
			die("slock: failed to execute post-lock command: %s: %s\n",
			    argv[0], strerror(err));
		}
	}

	/* locked on a plain colour; now the slower part, the blurred wallpaper */
	for (s = 0; s < nscreens; s++)
		locks[s]->bg = background(dpy, locks[s]);

	/* everything is now blank. Wait for the correct password */
	readpw(dpy, &rr, locks, nscreens, hash, powerfd);

	return 0;
}
