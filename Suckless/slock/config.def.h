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
static const char *textname = "#ffffff";

/* treat a cleared input like a wrong password (color) */
static const int failonclear = 1;
