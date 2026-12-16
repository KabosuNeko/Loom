// node tests/dwm.test.js
const fs = require("fs"), assert = require("assert")
eval(fs.readFileSync(__dirname + "/../home/.config/loom-shell/lib/dwm.js", "utf8"))
const m = parseMonitors("_DWM_MONITORS(CARDINAL) = 0, 0, 1920, 1080, 4, 5, 0, 1, 3, 1920, 0, 1280, 1024, 1, 1, 2, 0, 0")
assert.strictEqual(m.length, 2)
assert.deepStrictEqual(m[0], { x: 0, y: 0, w: 1920, h: 1080, tags: 4, occupied: 5, urgent: 0, focused: true, layout: 3 })
assert.strictEqual(m[1].x, 1920); assert.strictEqual(m[1].urgent, 2); assert.strictEqual(m[1].focused, false)
assert.deepStrictEqual(parseMonitors("_DWM_MONITORS:  not found."), [])
assert.deepStrictEqual(parseMonitors("_DWM_MONITORS(CARDINAL) = 0, 0, x"), [])
assert.strictEqual(stepTag(4, 1, 9), 3, "from tag 3 to 4 (0-based 2 to 3)")
assert.strictEqual(stepTag(1, -1, 9), 8, "wraps back to the last tag")
assert.strictEqual(stepTag(1 << 8, 1, 9), 0, "wraps on to the first")
assert.strictEqual(stepTag(6, 1, 9), 2, "several viewed: from the lowest")
assert.strictEqual(stepTag(0, 1, 9), 1, "none viewed: as if the first")
console.log("dwm.js: ok")

const k = parseKeys([
  '\t{ MODKEY|ShiftMask,             XK_p,      spawn,          LOOM("cc", "open power") },',
  '\t{ 0, XF86XK_AudioMute,                     spawn,          SHCMD("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") },',
  '\t{ MODKEY,                       XK_Return, spawn,          {.v = termcmd } },',
  '\t{ MODKEY,                       XK_q,      killclient,     {0} },',
  '\t{ MODKEY,                       XK_j,      focusstack,     {.i = +1 } },',
  '\t{ MODKEY|ShiftMask,             XK_e,      setlayout,      {.v = &layouts[10]} },',
  '\t{ ClkClientWin,         MODKEY,         Button1,        movemouse,      {0} },',
  '\t{ MODKEY,                       XK_w,      spawn,          LOOM("picker", "open windows") }, /* Open windows */',
  '\tTAGKEYS(                        XK_1,                      0)',
].join("\n"))
assert.deepStrictEqual(k, [
  { keys: "Super+Shift+P", action: "cc open power" },
  { keys: "AudioMute", action: "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" },
  { keys: "Super+Return", action: "spawn termcmd" },
  { keys: "Super+Q", action: "killclient" },
  { keys: "Super+J", action: "focusstack +1" },
  { keys: "Super+Shift+E", action: "setlayout layouts[10]" },
  { keys: "Super+W", action: "Open windows" },
])
console.log("parseKeys: ok")

eval(fs.readFileSync(__dirname + "/../home/.config/loom-shell/lib/battery.js", "utf8"))
assert.strictEqual(warningMark(50, 101, 15, 5), 0)
assert.strictEqual(warningMark(15, 101, 15, 5), 15)
assert.strictEqual(warningMark(14, 15, 15, 5), 0)
assert.strictEqual(warningMark(5, 15, 15, 5), 5)
assert.strictEqual(warningMark(3, 101, 15, 5), 5)
assert.strictEqual(warningMark(3, 5, 15, 5), 0)
assert.strictEqual(warningMark(20, 101, 25, 10), 25)
assert.strictEqual(warningMark(9, 25, 25, 10), 10)
assert.strictEqual(glyph(0, false), "󰂎")
assert.strictEqual(glyph(10, true), "󰂅")
assert.strictEqual(glyph(12, false), "󰁹")
assert.strictEqual(duration(0), "")
assert.strictEqual(duration(20), "")
assert.strictEqual(duration(48 * 60), "48m")
assert.strictEqual(duration(5 * 3600 + 7 * 60), "5h 07m")
assert.strictEqual(duration(3599.9 * 1), "1h 00m")
assert.strictEqual(glyph(5, true), "󰢝")
console.log("battery.js: ok")

const w = parseWindows("0x1a00003\t0\tst-256color\tfish ~\n0x2c00001\t2\tfirefox\tA\ttab\nbad line\n0x3\t\tx\ty")
assert.deepStrictEqual(w, [
  { id: 0x1a00003, tag: 0, cls: "st-256color", title: "fish ~" },
  { id: 0x2c00001, tag: 2, cls: "firefox", title: "A\ttab" },
  { id: 3, tag: -1, cls: "x", title: "y" },
])
console.log("parseWindows: ok")

// Dwm.qml's layouts mirror dwm's layouts[] by index
const lt = fs.readFileSync(__dirname + "/../Suckless/dwm/config.def.h", "utf8").match(/layouts\[\] = \{([\s\S]*?)\};/)[1]
const fns = [...lt.matchAll(/^\s*\{\s*"[^"]*",\s*(\w+)\s*\}/gm)].map(m => m[1])
const qml = fs.readFileSync(__dirname + "/../home/.config/loom-shell/services/Dwm.qml", "utf8")
assert.strictEqual([...qml.matchAll(/\{ name: "[^"]+", glyph:/g)].length, fns.length)
assert.strictEqual(fns.indexOf("NULL"), qml.match(/layouts: \[([\s\S]*?)\]\n/)[1].split("name:").slice(1).findIndex(e => e.includes('"Floating"')))
console.log("layouts: ok")
