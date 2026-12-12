// `xrandr --query` -> [{ name, connected, primary, enabled, x, y, rotation, mode, rate, modes: [{ size, rates }] }]
function parseXrandr(text) {
  const outs = []
  let cur = null
  for (const line of text.split("\n")) {
    const head = line.match(/^(\S+) (connected|disconnected)( primary)?(?: (\d+)x(\d+)\+(\d+)\+(\d+))?(?: (left|right|inverted))?/)
    if (head) {
      cur = { name: head[1], connected: head[2] === "connected", primary: !!head[3], enabled: head[4] !== undefined,
              x: Number(head[6] ?? 0), y: Number(head[7] ?? 0), rotation: head[8] ?? "normal", mode: "", rate: "", modes: [] }
      outs.push(cur)
      continue
    }
    const m = line.match(/^\s+(\d+x\d+i?)\s+(.*)$/)
    if (!m || !cur) continue
    const mode = { size: m[1], rates: [] }
    for (const tok of m[2].trim().split(/\s+/)) {
      const r = tok.match(/^(\d+\.\d+)(\*?)/)
      if (!r) continue
      mode.rates.push(r[1])
      if (r[2] === "*") { cur.mode = m[1]; cur.rate = r[1] }
    }
    cur.modes.push(mode)
  }
  return outs
}

// one output's chosen state -> its xrandr arguments
// o: { name, enabled, mode, rate, rotation, primary, place: "" | "left-of" | "right-of" | "above" | "below", of, x, y }
// (no place keeps the position x,y)
function outputArgs(o) {
  if (!o.enabled) return ["--output", o.name, "--off"]
  const a = ["--output", o.name, "--mode", o.mode, "--rate", o.rate, "--rotate", o.rotation]
  if (o.primary) a.push("--primary")
  if (o.place && o.of) a.push("--" + o.place, o.of)
  else a.push("--pos", (o.x ?? 0) + "x" + (o.y ?? 0))
  return a
}
