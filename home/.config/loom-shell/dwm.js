// _DWM_MONITORS (published by dwm's dock.c): 9 CARDINALs per monitor,
// x, y, w, h, viewed tags, occupied tags, urgent tags, focused, layouts[] index
function parseMonitors(line) {
  const eq = line.indexOf("=")
  if (eq < 0) return []
  const v = line.slice(eq + 1).split(",").map(s => parseInt(s, 10))
  if (v.some(isNaN)) return []
  const out = []
  // shortcut: also reads the 8-field form of a dwm built before the layout field (layout stays -1), drop once that dwm is gone
  const n = v.length % 9 === 0 ? 9 : 8
  for (let i = 0; i + n <= v.length; i += n)
    out.push({ x: v[i], y: v[i + 1], w: v[i + 2], h: v[i + 3],
               tags: v[i + 4], occupied: v[i + 5], urgent: v[i + 6], focused: v[i + 7] === 1, layout: n === 9 ? v[i + 8] : -1 })
  return out
}

// the tag `dir` steps from the lowest viewed one in `mask`, wrapping round n tags
function stepTag(mask, dir, n) {
  let i = 0
  while (i < n && !(mask & (1 << i))) i++
  return ((i % n) + dir + n) % n
}

// dwm's config.h keys[] lines -> [{ keys: "Super+Shift+P", action: "cc open power" }]
function parseKeys(src) {
  const mods = { MODKEY: "Super", ShiftMask: "Shift", ControlMask: "Ctrl", Mod1Mask: "Alt" }
  const out = []
  const re = /^\s*\{\s*([\w|]+)\s*,\s*(\w+)\s*,\s*(\w+)\s*,\s*(.*?)\s*\},?\s*$/
  for (const line of src.split("\n")) {
    const m = line.match(re)
    if (!m || !/^(XK_|XF86XK_)/.test(m[2])) continue
    const keys = m[1].split("|").filter(k => k !== "0").map(k => mods[k] ?? k)
    keys.push(m[2].replace(/^XF86XK_/, "").replace(/^XK_/, "").replace(/^[a-z]$/, c => c.toUpperCase()))
    const loom = m[4].match(/^LOOM\("(\w+)",\s*"([^"]*)"\)$/)
    const sh = m[4].match(/^SHCMD\("(.*)"\)$/)
    const v = m[4].match(/^\{\s*\.v\s*=\s*(\w+)\s*\}$/)
    const arg = m[4].replace(/[{}&]|\.\w+\s*=/g, "").trim()
    const action = loom ? loom[1] + " " + loom[2] : sh ? sh[1].replace(/\\"/g, '"') : arg === "0" ? m[3] : m[3] + " " + arg
    out.push({ keys: keys.join("+"), action: action })
  }
  return out
}

// "<id>\t<desktop>\t<class>\t<title>" lines (shell.qml's window lister) -> [{ id, tag, cls, title }]
function parseWindows(text) {
  return text.split("\n").map(l => l.split("\t")).filter(f => f.length >= 4 && /^0x[0-9a-f]+$/i.test(f[0]))
    .map(f => ({ id: parseInt(f[0], 16), tag: f[1] === "" ? -1 : Number(f[1]), cls: f[2], title: f.slice(3).join("\t") }))
}
