// The history newest first, notifications that say the same thing as one entry: { last, all }
function groups(history) {
  const found = new Map()
  for (const n of history.slice().reverse()) {
    const key = JSON.stringify([n.appName, n.summary, n.body])
    if (found.has(key)) found.get(key).all.push(n)
    else found.set(key, { last: n, all: [n] })
  }
  return [...found.values()]
}
