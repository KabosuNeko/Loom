/* See LICENSE file for copyright and license details. */
#include <X11/XF86keysym.h>

/* appearance */
static const unsigned int borderpx  = 1;        /* border pixel of windows */
static const unsigned int snap      = 32;       /* snap pixel */
static const unsigned int gappih    = 10;       /* horiz inner gap between windows */
static const unsigned int gappiv    = 10;       /* vert inner gap between windows */
static const unsigned int gappoh    = 10;       /* horiz outer gap between windows and screen edge */
static const unsigned int gappov    = 10;       /* vert outer gap between windows and screen edge */
static       int smartgaps          = 0;        /* 1 means no outer gap when there is only one window */
static const int showbar            = 0;        /* loom-shell draws the bar (dock.c reserves its strut) */
static const int topbar             = 1;        /* 0 means bottom bar */
static const char *fonts[]          = { "Maple Mono NF:size=12" };
static char normbgcolor[]           = "#2e3440";
static char normbordercolor[]       = "#3b4252";
static char normfgcolor[]           = "#d8dee9";
static char selfgcolor[]            = "#eceff4";
static char selbordercolor[]        = "#81a1c1";
static char selbgcolor[]            = "#2e3440";
static char *colors[][3] = {
       /*               fg           bg           border   */
       [SchemeNorm] = { normfgcolor, normbgcolor, normbordercolor },
       [SchemeSel]  = { selfgcolor,  selbgcolor,  selbordercolor  },
};

/* tagging */
static const char *tags[] = { "1", "2", "3", "4", "5", "6", "7", "8", "9" };

static const Rule rules[] = {
	/* xprop(1):
	 *	WM_CLASS(STRING) = instance, class
	 *	WM_NAME(STRING) = title
	 */
	/* class      instance    title       tags mask     isfloating   isfullscreen   monitor */
	{ "Gimp",     NULL,       NULL,       0,            1,           0,             -1 },
};

/* layout(s) */
static const float mfact     = 0.55; /* factor of master area size [0.05..0.95] */
static const int nmaster     = 1;    /* number of clients in master area */
static const int resizehints = 0;    /* 1 means respect size hints in tiled resizals */
static const int lockfullscreen = 1; /* 1 will force focus on the fullscreen window */
static const int refreshrate = 120;  /* refresh rate (per second) for client move/resize */

#define FORCE_VSPLIT 1  /* nrowgrid layout: force two clients to always split vertically */
#include "vanitygaps.c"

static const Layout layouts[] = {
	/* symbol     arrange function */
	{ "[\\]",     dwindle }, /* first entry is default */
	{ "[T]",      tile },
	{ "|||",      col },
	{ "|M|",      centeredmaster },
	{ "><>",      NULL },    /* no layout function means floating behavior */
	{ "[B]",      bstack },
	{ "[#]",      nrowgrid },
	{ "[D]",      deck },
	{ "[:]",      gaplessgrid },
	{ "[@]",      spiral },
	{ "[M]",      monocle },
	{ "[G]",      grid },
	{ "[=]",      bstackhoriz },
	{ ">M>",      centeredfloatingmaster },
	{ "[-]",      horizgrid },
	{ NULL,       NULL },
};

/* key definitions */
#define MODKEY Mod4Mask
#define TAGKEYS(KEY,TAG) \
	{ MODKEY,                       KEY,      view,           {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask,           KEY,      toggleview,     {.ui = 1 << TAG} }, \
	{ MODKEY|ShiftMask,             KEY,      tag,            {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask|ShiftMask, KEY,      toggletag,      {.ui = 1 << TAG} },

/* helper for spawning shell commands in the pre dwm-5.0 fashion */
#define SHCMD(cmd) { .v = (const char*[]){ "/bin/sh", "-c", cmd, NULL } }
#define LOOM(target, fn) SHCMD("qs ipc -p ~/.config/loom-shell call " target " " fn)

/* commands */
/* loom-term: the terminal chosen in Settings > Apps (kitty by default, one process for every window);
 * by path, since dwm's PATH may lack ~/.local/bin. The scratchpad is found by its title, dwm sizes it */
static const char *termcmd[]    = { "sh", "-c", "exec ~/.local/bin/loom-term", NULL };
static const char *filescmd[]   = { "thunar", NULL };
static const char *firefoxcmd[] = { "firefox", NULL };
static const char scratchpadname[] = "scratchpad";
static const char *scratchpadcmd[] = { "sh", "-c", "exec ~/.local/bin/loom-term -t scratchpad", NULL };

static const Key keys[] = {
	/* modifier                     key        function        argument */
	/* loom-shell */
	{ MODKEY|ShiftMask,             XK_p,      spawn,          LOOM("cc", "open power") }, /* Power menu */
	{ MODKEY|ControlMask,           XK_c,      spawn,          LOOM("cc", "toggle") }, /* Control center */
	{ MODKEY,                       XK_d,      spawn,          LOOM("picker", "open launcher") }, /* Launcher */
	{ MODKEY|ShiftMask,             XK_v,      spawn,          LOOM("picker", "open clipboard") }, /* Clipboard history */
	{ MODKEY,                       XK_w,      spawn,          LOOM("picker", "open windows") }, /* Open windows */
	{ MODKEY|ShiftMask,             XK_f,      spawn,          LOOM("picker", "open files") }, /* Find a file */
	{ Mod1Mask,                     XK_Tab,    spawn,          LOOM("picker", "alttab 1") }, /* Next window (hold Alt) */
	{ Mod1Mask|ShiftMask,           XK_Tab,    spawn,          LOOM("picker", "alttab -1") }, /* Previous window (hold Alt) */
	{ MODKEY|ControlMask,           XK_s,      spawn,          LOOM("settings", "toggle") }, /* Settings */
	{ MODKEY,                       XK_BackSpace, spawn,       LOOM("notifications", "hide") }, /* Close the newest notification popup */
	{ MODKEY,                       XK_slash,  spawn,          LOOM("picker", "open keybinds") }, /* This list of keys */
	{ MODKEY,                       XK_r,      spawn,          LOOM("picker", "open repos") }, /* Projects in tmux */
	{ MODKEY,                       XK_o,      spawn,          LOOM("picker", "open tmux") }, /* Tmux sessions */
	{ MODKEY,                       XK_p,      spawn,          LOOM("colorPicker", "toggle") }, /* Colour picker */
	{ MODKEY|ControlMask,           XK_w,      spawn,          LOOM("wallpaper", "toggle") }, /* Wallpaper picker */
	{ MODKEY|ControlMask|ShiftMask, XK_w,      spawn,          LOOM("wallpaper", "random") }, /* Random wallpaper */
	/* media, volume and brightness; the shell's OSD follows PipeWire, brightness asks for it */
	{ 0, XF86XK_AudioRaiseVolume,              spawn,          LOOM("osd", "volumeUp") }, /* Volume up */
	{ 0, XF86XK_AudioLowerVolume,              spawn,          SHCMD("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-") }, /* Volume down */
	{ 0, XF86XK_AudioMute,                     spawn,          SHCMD("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") }, /* Mute */
	{ 0, XF86XK_AudioMicMute,                  spawn,          SHCMD("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") }, /* Mute the microphone */
	{ 0, XF86XK_AudioPlay,                     spawn,          LOOM("media", "playPause") }, /* Play or pause */
	{ 0, XF86XK_AudioPause,                    spawn,          LOOM("media", "playPause") }, /* Play or pause */
	{ 0, XF86XK_AudioStop,                     spawn,          LOOM("media", "stop") }, /* Stop the music */
	{ 0, XF86XK_AudioPrev,                     spawn,          LOOM("media", "prev") }, /* Previous track */
	{ 0, XF86XK_AudioNext,                     spawn,          LOOM("media", "next") }, /* Next track */
	{ 0, XF86XK_MonBrightnessUp,               spawn,          SHCMD("brightnessctl -q set 5%+; qs ipc -p ~/.config/loom-shell call osd brightness") }, /* Brightness up */
	{ 0, XF86XK_MonBrightnessDown,             spawn,          SHCMD("brightnessctl -q set 5%-; qs ipc -p ~/.config/loom-shell call osd brightness") }, /* Brightness down */
	/* Loom scripts */
	{ MODKEY,                       XK_s,      spawn,          SHCMD("~/.local/bin/screenshot") }, /* Screenshot a region */
	{ MODKEY|ShiftMask,             XK_t,      spawn,          SHCMD("~/.local/bin/loom-grab text") }, /* Copy text from the screen (OCR) */
	{ MODKEY|ShiftMask,             XK_x,      spawn,          SHCMD("~/.local/bin/loom-grab qr") }, /* Scan a QR code on the screen */
	{ MODKEY|ShiftMask,             XK_y,      spawn,          SHCMD("~/.local/bin/loom-grab link") }, /* Download the copied link */
	{ MODKEY|ShiftMask,             XK_u,      spawn,          SHCMD("~/.local/bin/loom-grab send") }, /* Send files (croc) */
	{ MODKEY|ShiftMask,             XK_r,      spawn,          LOOM("recorder", "toggle") }, /* Start or stop recording */
	{ MODKEY,                       XK_F11,    spawn,          LOOM("recorder", "toggle") }, /* Start or stop recording */
	{ 0,                            XK_Print,  spawn,          SHCMD("~/.local/bin/screenshot") }, /* Screenshot a region */
	{ ControlMask,                  XK_Print,  spawn,          SHCMD("~/.local/bin/screenshot full") }, /* Screenshot all screens */
	/* apps */
	{ MODKEY,                       XK_Return, spawn,          {.v = termcmd } }, /* Terminal */
	{ MODKEY,                       XK_b,      spawn,          {.v = firefoxcmd } }, /* Firefox */
	{ MODKEY,                       XK_e,      spawn,          {.v = filescmd } }, /* File manager */
	{ MODKEY,                       XK_grave,  togglescratch,  {.v = scratchpadcmd } }, /* Scratchpad terminal */
	/* windows */
	{ MODKEY,                       XK_f,      togglefullscr,  {0} }, /* Fullscreen */
	{ MODKEY,                       XK_j,      focusstack,     {.i = +1 } }, /* Focus the next window */
	{ MODKEY,                       XK_k,      focusstack,     {.i = -1 } }, /* Focus the previous window */
	{ MODKEY|ShiftMask,             XK_j,      pushdown,       {0} }, /* Move the window down the stack */
	{ MODKEY|ShiftMask,             XK_k,      pushup,         {0} }, /* Move the window up the stack */
	{ MODKEY,                       XK_i,      incnmaster,     {.i = +1 } }, /* One more window in the master area */
	{ MODKEY,                       XK_a,      incnmaster,     {.i = -1 } }, /* One less window in the master area */
	{ MODKEY,                       XK_g,      setmfact,       {.f = -0.05} }, /* Narrower master area */
	{ MODKEY,                       XK_l,      setmfact,       {.f = +0.05} }, /* Wider master area */
	{ MODKEY|ShiftMask,             XK_h,      setcfact,       {.f = +0.25} }, /* Taller window in the stack */
	{ MODKEY|ShiftMask,             XK_l,      setcfact,       {.f = -0.25} }, /* Shorter window in the stack */
	{ MODKEY|ShiftMask,             XK_o,      setcfact,       {.f =  0.00} }, /* Window back to its normal height */
	{ MODKEY,                       XK_z,      zoom,           {0} }, /* Swap with the master window */
	{ MODKEY,                       XK_q,      killclient,     {0} }, /* Close the window (again after 2 s: kill the app) */
	{ MODKEY,                       XK_Tab,    view,           {0} }, /* Back to the previous tag */
	/* gaps */
	{ MODKEY|Mod1Mask,              XK_u,      incrgaps,       {.i = +1 } }, /* All gaps wider */
	{ MODKEY|Mod1Mask|ShiftMask,    XK_u,      incrgaps,       {.i = -1 } }, /* All gaps narrower */
	{ MODKEY|Mod1Mask,              XK_i,      incrigaps,      {.i = +1 } }, /* Inner gaps wider */
	{ MODKEY|Mod1Mask|ShiftMask,    XK_i,      incrigaps,      {.i = -1 } }, /* Inner gaps narrower */
	{ MODKEY|Mod1Mask,              XK_o,      incrogaps,      {.i = +1 } }, /* Outer gaps wider */
	{ MODKEY|Mod1Mask|ShiftMask,    XK_o,      incrogaps,      {.i = -1 } }, /* Outer gaps narrower */
	{ MODKEY|Mod1Mask,              XK_6,      incrihgaps,     {.i = +1 } }, /* Inner horizontal gaps wider */
	{ MODKEY|Mod1Mask|ShiftMask,    XK_6,      incrihgaps,     {.i = -1 } }, /* Inner horizontal gaps narrower */
	{ MODKEY|Mod1Mask,              XK_7,      incrivgaps,     {.i = +1 } }, /* Inner vertical gaps wider */
	{ MODKEY|Mod1Mask|ShiftMask,    XK_7,      incrivgaps,     {.i = -1 } }, /* Inner vertical gaps narrower */
	{ MODKEY|Mod1Mask,              XK_8,      incrohgaps,     {.i = +1 } }, /* Outer horizontal gaps wider */
	{ MODKEY|Mod1Mask|ShiftMask,    XK_8,      incrohgaps,     {.i = -1 } }, /* Outer horizontal gaps narrower */
	{ MODKEY|Mod1Mask,              XK_9,      incrovgaps,     {.i = +1 } }, /* Outer vertical gaps wider */
	{ MODKEY|Mod1Mask|ShiftMask,    XK_9,      incrovgaps,     {.i = -1 } }, /* Outer vertical gaps narrower */
	{ MODKEY|Mod1Mask,              XK_0,      togglegaps,     {0} }, /* Gaps on or off */
	{ MODKEY|Mod1Mask|ShiftMask,    XK_0,      defaultgaps,    {0} }, /* Default gaps */
	/* layouts */
	{ MODKEY,                       XK_t,      setlayout,      {.v = &layouts[1]} }, /* Layout: tile */
	{ MODKEY,                       XK_m,      setlayout,      {.v = &layouts[10]} }, /* Layout: monocle */
	{ MODKEY|ControlMask|ShiftMask, XK_s,      setlayout,      {.v = &layouts[9]} }, /* Layout: spiral */
	{ MODKEY|ShiftMask,             XK_d,      setlayout,      {.v = &layouts[0]} }, /* Layout: dwindle */
	{ MODKEY,                       XK_c,      setlayout,      {.v = &layouts[11]} }, /* Layout: grid */
	{ MODKEY,                       XK_n,      setlayout,      {.v = &layouts[6]} }, /* Layout: n-row grid */
	{ MODKEY,                       XK_v,      setlayout,      {.v = &layouts[14]} }, /* Layout: horiz grid */
	{ MODKEY|ShiftMask,             XK_e,      setlayout,      {.v = &layouts[8]} }, /* Layout: gapless grid */
	{ MODKEY,                       XK_x,      setlayout,      {.v = &layouts[4]} }, /* Layout: floating */
	{ MODKEY,                       XK_space,  setlayout,      {0} }, /* Previous layout */
	{ MODKEY|ShiftMask,             XK_space,  togglefloating, {0} }, /* Float or tile the window */
	/* tags and monitors */
	{ MODKEY,                       XK_0,      view,           {.ui = ~0 } }, /* Show every tag */
	{ MODKEY|ShiftMask,             XK_0,      tag,            {.ui = ~0 } }, /* Window on every tag */
	{ MODKEY,                       XK_comma,  focusmon,       {.i = -1 } }, /* Focus the previous monitor */
	{ MODKEY,                       XK_period, focusmon,       {.i = +1 } }, /* Focus the next monitor */
	{ MODKEY|ShiftMask,             XK_comma,  tagmon,         {.i = -1 } }, /* Window to the previous monitor */
	{ MODKEY|ShiftMask,             XK_period, tagmon,         {.i = +1 } }, /* Window to the next monitor */
	TAGKEYS(                        XK_1,                      0)
	TAGKEYS(                        XK_2,                      1)
	TAGKEYS(                        XK_3,                      2)
	TAGKEYS(                        XK_4,                      3)
	TAGKEYS(                        XK_5,                      4)
	TAGKEYS(                        XK_6,                      5)
	TAGKEYS(                        XK_7,                      6)
	TAGKEYS(                        XK_8,                      7)
	TAGKEYS(                        XK_9,                      8)
	{ MODKEY|ShiftMask,             XK_q,      spawn,          LOOM("cc", "open power") }, /* Power menu */
	/* works without the shell; three modifiers, as it ends the session with every window in it */
	{ MODKEY|ControlMask|ShiftMask, XK_q,      quit,           {0} }, /* Quit dwm: ends the session */
	{ MODKEY,                       XK_Escape, spawn,          SHCMD("~/.local/bin/loom-dwm-apply") }, /* Rebuild and restart dwm */
	{ MODKEY,                       XK_F5,     xrdb,           {.v = NULL } }, /* Reload colours from xrdb */
};

/* button definitions */
/* click can be ClkTagBar, ClkLtSymbol, ClkStatusText, ClkWinTitle, ClkClientWin, or ClkRootWin */
static const Button buttons[] = {
	/* click                event mask      button          function        argument */
	{ ClkClientWin,         MODKEY,         Button1,        movemouse,      {0} },
	{ ClkClientWin,         MODKEY,         Button2,        togglefloating, {0} },
	{ ClkClientWin,         MODKEY,         Button3,        resizemouse,    {0} },
};
