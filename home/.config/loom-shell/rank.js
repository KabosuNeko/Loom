// Launcher matching: fuzzy subsequence score, most-used first

// -1 when `q` is not a subsequence of `text`; higher for runs of letters and letters at word starts
function fuzzy(q, text) {
  q = q.toLowerCase()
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

// items {name, detail?, sub?, key?}; uses maps key -> times picked. A match in the name beats one in the description.
function rank(items, q, uses) {
  return items.map((it, i) => {
    const n = q === "" ? 0 : fuzzy(q, it.name)
    const s = n >= 0 ? n * 2 : fuzzy(q, [it.detail, it.sub].filter(x => x).join(" "))
    return { it, i, s: s < 0 ? -1 : s + Math.log2(1 + ((it.key && uses[it.key]) || 0)) * 3 }
  }).filter(r => r.s >= 0).sort((a, b) => b.s - a.s || a.i - b.i).map(r => r.it)
}
