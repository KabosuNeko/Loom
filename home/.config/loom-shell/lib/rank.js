// Launcher matching: fuzzy subsequence score, then frecency (often and lately used first)

// -1 when `q` is not a subsequence of `text`; higher for runs of letters and letters at word starts.
// Spaces in `q` only part words: "fire fox" finds Firefox, "vs code" Visual Studio Code
function fuzzy(q, text) {
  q = q.toLowerCase().replace(/\s+/g, "")
  const t = text.toLowerCase()
  let score = 0, at = -1, run = 0
  for (const c of q) {
    const i = t.indexOf(c, at + 1)
    if (i < 0) return -1
    run = i === at + 1 ? run + 1 : 0
    score += 1 + run * 2 + (i === 0 || " -_./".includes(t[i - 1]) ? 3 : 0)
    at = i
  }
  return score - at * 0.01
}

// A pick's weight halves every 4 days: an app used daily stays on top, a one-off fades within two weeks
const HALF_LIFE = 4 * 24 * 3600

// uses[key] is [score, last picked in unix seconds]; a bare number is a count from before frecency
function weight(entry, now) {
  if (typeof entry === "number") return entry
  if (!Array.isArray(entry) || entry.length !== 2) return 0
  return entry[0] * Math.pow(2, -Math.max(0, now - entry[1]) / HALF_LIFE)
}
// the entry after one more pick now
function touch(entry, now) { return [weight(entry, now) + 1, now] }

// items {name, detail?, sub?, keywords?, key?}; uses as above. A match in the name beats one in the description
// or the hidden keywords ("browser" finds Firefox).
function rank(items, q, uses, now) {
  if (now === undefined) now = Date.now() / 1000
  return items.map((it, i) => {
    const n = q.trim() === "" ? 0 : fuzzy(q, it.name)
    const s = n >= 0 ? n * 2 : fuzzy(q, [it.detail, it.sub, it.keywords].filter(x => x).join(" "))
    return { it, i, s: s < 0 ? -1 : s + Math.log2(1 + (it.key ? weight(uses[it.key], now) : 0)) * 3 }
  }).filter(r => r.s >= 0).sort((a, b) => b.s - a.s || a.i - b.i).map(r => r.it)
}
