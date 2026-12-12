// _DWM_MONITORS (published by dwm's dock.c): 8 CARDINALs per monitor,
// x, y, w, h, viewed tags, occupied tags, urgent tags, focused
function parseMonitors(line) {
  const eq = line.indexOf("=")
  if (eq < 0) return []
  const v = line.slice(eq + 1).split(",").map(s => parseInt(s, 10))
  if (v.some(isNaN)) return []
  const out = []
  for (let i = 0; i + 8 <= v.length; i += 8)
    out.push({ x: v[i], y: v[i + 1], w: v[i + 2], h: v[i + 3],
               tags: v[i + 4], occupied: v[i + 5], urgent: v[i + 6], focused: v[i + 7] === 1 })
  return out
}
