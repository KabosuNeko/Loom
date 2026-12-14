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
	{ "[T]",      tile },    /* first entry is default */
	{ "[M]",      monocle },
	{ "[@]",      spiral },
	{ "[\\]",     dwindle },
	{ "[D]",      deck },
	{ "[B]",      bstack },
	{ "[=]",      bstackhoriz },
	{ "[G]",      grid },
	{ "[#]",      nrowgrid },
	{ "[-]",      horizgrid },
	{ "[:]",      gaplessgrid },
	{ "|M|",      centeredmaster },
	{ ">M>",      centeredfloatingmaster },
	{ "><>",      NULL },    /* no layout function means floating behavior */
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
	{ MODKEY|ShiftMask,             XK_p,      spawn,          LOOM("cc", "open power") },
	{ MODKEY|ControlMask,           XK_c,      spawn,          LOOM("cc", "toggle") },
	{ MODKEY,                       XK_d,      spawn,          LOOM("picker", "open launcher") },
	{ MODKEY|ShiftMask,             XK_v,      spawn,          LOOM("picker", "open clipboard") },
	{ MODKEY,                       XK_w,      spawn,          LOOM("picker", "open windows") },
	{ MODKEY|ShiftMask,             XK_f,      spawn,          LOOM("picker", "open files") },
	{ MODKEY|ShiftMask,             XK_m,      spawn,          LOOM("picker", "open emoji") },
	{ Mod1Mask,                     XK_Tab,    spawn,          LOOM("picker", "alttab 1") },
	{ Mod1Mask|ShiftMask,           XK_Tab,    spawn,          LOOM("picker", "alttab -1") },
	{ MODKEY|ControlMask,           XK_s,      spawn,          LOOM("settings", "toggle") },
	{ MODKEY|ShiftMask,             XK_c,      spawn,          LOOM("clipboard", "wipe") },
	{ MODKEY,                       XK_slash,  spawn,          LOOM("picker", "open keybinds") },
	{ MODKEY,                       XK_r,      spawn,          LOOM("picker", "open repos") },
	{ MODKEY,                       XK_o,      spawn,          LOOM("picker", "open tmux") },
	{ MODKEY,                       XK_p,      spawn,          LOOM("colorPicker", "toggle") },
	{ MODKEY|ControlMask,           XK_w,      spawn,          LOOM("wallpaper", "toggle") },
	{ MODKEY|ControlMask|ShiftMask, XK_w,      spawn,          LOOM("wallpaper", "random") },
	/* media, volume and brightness; the shell's OSD follows PipeWire, brightness asks for it */
	{ 0, XF86XK_AudioRaiseVolume,              spawn,          SHCMD("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 2%+") },
	{ 0, XF86XK_AudioLowerVolume,              spawn,          SHCMD("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-") },
	{ 0, XF86XK_AudioMute,                     spawn,          SHCMD("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") },
	{ 0, XF86XK_AudioMicMute,                  spawn,          SHCMD("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") },
	{ 0, XF86XK_AudioPlay,                     spawn,          LOOM("media", "playPause") },
	{ 0, XF86XK_AudioPause,                    spawn,          LOOM("media", "playPause") },
	{ 0, XF86XK_AudioStop,                     spawn,          LOOM("media", "stop") },
	{ 0, XF86XK_AudioPrev,                     spawn,          LOOM("media", "prev") },
	{ 0, XF86XK_AudioNext,                     spawn,          LOOM("media", "next") },
	{ 0, XF86XK_MonBrightnessUp,               spawn,          SHCMD("brightnessctl -q set 5%+; qs ipc -p ~/.config/loom-shell call osd brightness") },
	{ 0, XF86XK_MonBrightnessDown,             spawn,          SHCMD("brightnessctl -q set 5%-; qs ipc -p ~/.config/loom-shell call osd brightness") },
	/* Loom scripts */
	{ MODKEY,                       XK_s,      spawn,          SHCMD("~/.local/bin/screenshot") },
	{ MODKEY|ShiftMask,             XK_t,      spawn,          SHCMD("~/.local/bin/loom-grab text") },
	{ MODKEY|ShiftMask,             XK_x,      spawn,          SHCMD("~/.local/bin/loom-grab qr") },
	{ MODKEY|ShiftMask,             XK_y,      spawn,          SHCMD("~/.local/bin/loom-grab link") },
	{ MODKEY|ShiftMask,             XK_u,      spawn,          SHCMD("~/.local/bin/loom-grab send") },
	{ MODKEY|ShiftMask,             XK_r,      spawn,          LOOM("recorder", "toggle") },
	{ MODKEY,                       XK_F11,    spawn,          LOOM("recorder", "toggle") },
	{ 0,                            XK_Print,  spawn,          SHCMD("~/.local/bin/screenshot") },
	{ ControlMask,                  XK_Print,  spawn,          SHCMD("~/.local/bin/screenshot full") },
	/* apps */
	{ MODKEY,                       XK_Return, spawn,          {.v = termcmd } },
	{ MODKEY,                       XK_b,      spawn,          {.v = firefoxcmd } },
	{ MODKEY,                       XK_e,      spawn,          {.v = filescmd } },
	{ MODKEY,                       XK_grave,  togglescratch,  {.v = scratchpadcmd } },
	/* windows */
	{ MODKEY,                       XK_f,      togglefullscr,  {0} },
	{ MODKEY,                       XK_j,      focusstack,     {.i = +1 } },
	{ MODKEY,                       XK_k,      focusstack,     {.i = -1 } },
	{ MODKEY|ShiftMask,             XK_j,      pushdown,       {0} },
	{ MODKEY|ShiftMask,             XK_k,      pushup,         {0} },
	{ MODKEY,                       XK_i,      incnmaster,     {.i = +1 } },
	{ MODKEY,                       XK_a,      incnmaster,     {.i = -1 } },
	{ MODKEY,                       XK_g,      setmfact,       {.f = -0.05} },
	{ MODKEY,                       XK_l,      setmfact,       {.f = +0.05} },
	{ MODKEY|ShiftMask,             XK_h,      setcfact,       {.f = +0.25} },
	{ MODKEY|ShiftMask,             XK_l,      setcfact,       {.f = -0.25} },
	{ MODKEY|ShiftMask,             XK_o,      setcfact,       {.f =  0.00} },
	{ MODKEY,                       XK_z,      zoom,           {0} },
	{ MODKEY,                       XK_q,      killclient,     {0} },
	{ MODKEY,                       XK_Tab,    view,           {0} },
	/* gaps */
	{ MODKEY|Mod1Mask,              XK_u,      incrgaps,       {.i = +1 } },
	{ MODKEY|Mod1Mask|ShiftMask,    XK_u,      incrgaps,       {.i = -1 } },
	{ MODKEY|Mod1Mask,              XK_i,      incrigaps,      {.i = +1 } },
	{ MODKEY|Mod1Mask|ShiftMask,    XK_i,      incrigaps,      {.i = -1 } },
	{ MODKEY|Mod1Mask,              XK_o,      incrogaps,      {.i = +1 } },
	{ MODKEY|Mod1Mask|ShiftMask,    XK_o,      incrogaps,      {.i = -1 } },
	{ MODKEY|Mod1Mask,              XK_6,      incrihgaps,     {.i = +1 } },
	{ MODKEY|Mod1Mask|ShiftMask,    XK_6,      incrihgaps,     {.i = -1 } },
	{ MODKEY|Mod1Mask,              XK_7,      incrivgaps,     {.i = +1 } },
	{ MODKEY|Mod1Mask|ShiftMask,    XK_7,      incrivgaps,     {.i = -1 } },
	{ MODKEY|Mod1Mask,              XK_8,      incrohgaps,     {.i = +1 } },
	{ MODKEY|Mod1Mask|ShiftMask,    XK_8,      incrohgaps,     {.i = -1 } },
	{ MODKEY|Mod1Mask,              XK_9,      incrovgaps,     {.i = +1 } },
	{ MODKEY|Mod1Mask|ShiftMask,    XK_9,      incrovgaps,     {.i = -1 } },
	{ MODKEY|Mod1Mask,              XK_0,      togglegaps,     {0} },
	{ MODKEY|Mod1Mask|ShiftMask,    XK_0,      defaultgaps,    {0} },
	/* layouts */
	{ MODKEY,                       XK_t,      setlayout,      {.v = &layouts[0]} },
	{ MODKEY,                       XK_m,      setlayout,      {.v = &layouts[1]} },
	{ MODKEY|ControlMask|ShiftMask, XK_s,      setlayout,      {.v = &layouts[2]} },
	{ MODKEY|ShiftMask,             XK_d,      setlayout,      {.v = &layouts[3]} },
	{ MODKEY,                       XK_c,      setlayout,      {.v = &layouts[7]} },
	{ MODKEY,                       XK_n,      setlayout,      {.v = &layouts[8]} },
	{ MODKEY,                       XK_v,      setlayout,      {.v = &layouts[9]} },
	{ MODKEY|ShiftMask,             XK_e,      setlayout,      {.v = &layouts[10]} },
	{ MODKEY,                       XK_x,      setlayout,      {.v = &layouts[13]} },
	{ MODKEY,                       XK_space,  setlayout,      {0} },
	{ MODKEY|ShiftMask,             XK_space,  togglefloating, {0} },
	/* tags and monitors */
	{ MODKEY,                       XK_0,      view,           {.ui = ~0 } },
	{ MODKEY|ShiftMask,             XK_0,      tag,            {.ui = ~0 } },
	{ MODKEY,                       XK_comma,  focusmon,       {.i = -1 } },
	{ MODKEY,                       XK_period, focusmon,       {.i = +1 } },
	{ MODKEY|ShiftMask,             XK_comma,  tagmon,         {.i = -1 } },
	{ MODKEY|ShiftMask,             XK_period, tagmon,         {.i = +1 } },
	TAGKEYS(                        XK_1,                      0)
	TAGKEYS(                        XK_2,                      1)
	TAGKEYS(                        XK_3,                      2)
	TAGKEYS(                        XK_4,                      3)
	TAGKEYS(                        XK_5,                      4)
	TAGKEYS(                        XK_6,                      5)
	TAGKEYS(                        XK_7,                      6)
	TAGKEYS(                        XK_8,                      7)
	TAGKEYS(                        XK_9,                      8)
	{ MODKEY|ShiftMask,             XK_q,      quit,           {0} },
	{ MODKEY,                       XK_Escape, spawn,          SHCMD("~/.local/bin/loom-dwm-apply") },
	{ MODKEY,                       XK_F5,     xrdb,           {.v = NULL } },
};

/* button definitions */
/* click can be ClkTagBar, ClkLtSymbol, ClkStatusText, ClkWinTitle, ClkClientWin, or ClkRootWin */
static const Button buttons[] = {
	/* click                event mask      button          function        argument */
	{ ClkClientWin,         MODKEY,         Button1,        movemouse,      {0} },
	{ ClkClientWin,         MODKEY,         Button2,        togglefloating, {0} },
	{ ClkClientWin,         MODKEY,         Button3,        resizemouse,    {0} },
};
