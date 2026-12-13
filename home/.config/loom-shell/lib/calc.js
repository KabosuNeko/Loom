// Arithmetic for the launcher's calculator, parsed by hand: what is typed is never handed to eval.
// + - * / % ^ (power, right-associative), parentheses, unary minus, decimals; null for anything else.

// true when the text is worth evaluating: only arithmetic characters, a digit and an operator
function looksLikeMath(text) {
  return /^[\d\s.+\-*/%^()]+$/.test(text) && /\d/.test(text) && /\d\s*[+\-*/%^]|[)]\s*[+\-*/%^]/.test(text)
}

function calc(text) {
  const toks = text.match(/\d*\.?\d+|[+\-*/%^()]|\S/g) ?? []
  let i = 0
  const peek = () => toks[i]
  function primary() {
    const t = toks[i++]
    if (t === "(") { const v = expr(); if (toks[i++] !== ")") throw 0; return v }
    if (t === "-") return -power()
    if (t !== undefined && /^\d*\.?\d+$/.test(t)) return Number(t)
    throw 0
  }
  function power() { const b = primary(); if (peek() === "^") { i++; return Math.pow(b, power()) } return b }
  function term() {
    let v = power()
    while (["*", "/", "%"].includes(peek())) { const op = toks[i++], r = power(); v = op === "*" ? v * r : op === "/" ? v / r : v % r }
    return v
  }
  function expr() {
    let v = term()
    while (["+", "-"].includes(peek())) { const op = toks[i++], r = term(); v = op === "+" ? v + r : v - r }
    return v
  }
  try {
    const v = expr()
    return i === toks.length && Number.isFinite(v) ? v : null
  } catch (e) {
    return null
  }
}

// a result as people write it: no float noise (0.1+0.2), no exponent for ordinary sizes
function show(v) { return String(Number(v.toPrecision(12))) }
