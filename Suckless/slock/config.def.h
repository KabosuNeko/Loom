/* user and group to drop privileges to */
static const char *user  = "nobody";
static const char *group = "nobody";

static const char *colorname[NUMCOLS] = {
	[INIT] =   "black",     /* after initialization */
	[INPUT] =  "#005577",   /* during input */
	[FAILED] = "#CC3333",   /* wrong password */
};

/* the clock: strftime formats, fonts and text colour (xrdb slock.text overrides it) */
static const char *timeformat = "%H:%M";
static const char *dateformat = "%A, %d %B %Y";
static const char *timefontname = "Maple Mono NF:size=72:weight=light";
static const char *datefontname = "Maple Mono NF:size=18";
static const char *hintfontname = "Maple Mono NF:size=12";
static const char *textname = "#ffffff";

/* the background: the wallpaper blurred by this radius (pixels, three box passes)
 * and darkened this many percent towards the INIT colour; the clock shown or not, and a line under it.
 * xrdb slock.blur, slock.dim, slock.clock and slock.message (Settings > Power) override them */
static int blurradius = 18;
static int dim = 45;
static int showclock = 1;
static const char *message = "";
