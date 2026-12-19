// The session palette from pywal16's colours for the wallpaper (16 "#rrggbb", pywal's layout: 0 background,
// 1-6 accents, 7 foreground, 8 dim, 9-14 bright accents, 15 foreground). pywal keeps the picture's own tones
// but leaves accents too dark for text on the background: lift their lightness, keep hue and saturation.
// Returns 16 "#rrggbb" strings, or [] when pywal gave anything else.
function toHsl(c) {
  const max = Math.max(c.r, c.g, c.b), min = Math.min(c.r, c.g, c.b), l = (max + min) / 2
  if (max === min) return { h: 0, s: 0, l: l }
  const d = max - min, s = l > 0.5 ? d / (2 - max - min) : d / (max + min)
  const h = max === c.r ? (c.g - c.b) / d + (c.g < c.b ? 6 : 0) : max === c.g ? (c.b - c.r) / d + 2 : (c.r - c.g) / d + 4
  return { h: h / 6, s: s, l: l }
}

function fromHsl(h, s, l) {
  if (s === 0) return { r: l, g: l, b: l }
  const q = l < 0.5 ? l * (1 + s) : l + s - l * s, p = 2 * l - q
  const f = t => {
    t = (t + 1) % 1
    return t < 1 / 6 ? p + (q - p) * 6 * t : t < 1 / 2 ? q : t < 2 / 3 ? p + (q - p) * (2 / 3 - t) * 6 : p
  }
  return { r: f(h + 1 / 3), g: f(h), b: f(h - 1 / 3) }
}

function hex(c) {
  return "#" + [c.r, c.g, c.b].map(v => Math.round(Math.max(0, Math.min(1, v)) * 255).toString(16).padStart(2, "0")).join("")
}

function rgb(h) { return { r: parseInt(h.slice(1, 3), 16) / 255, g: parseInt(h.slice(3, 5), 16) / 255, b: parseInt(h.slice(5, 7), 16) / 255 } }

function palette(wal) {
  if (!Array.isArray(wal) || wal.length !== 16 || !wal.every(c => /^#[0-9a-fA-F]{6}$/.test(c))) return []
  const lift = (c, lo, hi) => { const h = toHsl(rgb(c)); return hex(fromHsl(h.h, h.s, Math.min(hi, Math.max(lo, h.l)))) }
  return wal.map((c, i) => i >= 1 && i <= 6 ? lift(c, 0.6, 0.75) : i >= 9 && i <= 14 ? lift(c, 0.7, 0.85) : c.toLowerCase())
}

// Fixed palettes in the same layout, with the shell's accent picked per theme (color1 is red in all of them)
function preset(bg, fg, dim, six, accent, bright) {
  return { accent: accent, colors: [bg].concat(six, [fg, dim], bright ?? six, [fg]) }
}
var themes = {
  "Nord": preset("#2e3440", "#e5e9f0", "#4c566a", ["#bf616a", "#a3be8c", "#ebcb8b", "#81a1c1", "#b48ead", "#88c0d0"], "#88c0d0",
                 ["#bf616a", "#a3be8c", "#ebcb8b", "#81a1c1", "#b48ead", "#8fbcbb"]),
  "Gruvbox": preset("#282828", "#ebdbb2", "#928374", ["#cc241d", "#98971a", "#d79921", "#458588", "#b16286", "#689d6a"], "#d79921",
                    ["#fb4934", "#b8bb26", "#fabd2f", "#83a598", "#d3869b", "#8ec07c"]),
  "Everforest": preset("#2d353b", "#d3c6aa", "#475258", ["#e67e80", "#a7c080", "#dbbc7f", "#7fbbb3", "#d699b6", "#83c092"], "#a7c080"),
  "Catppuccin": preset("#1e1e2e", "#cdd6f4", "#45475a", ["#f38ba8", "#a6e3a1", "#f9e2af", "#89b4fa", "#f5c2e7", "#94e2d5"], "#cba6f7"),
  "Tokyo Night": preset("#1a1b26", "#c0caf5", "#414868", ["#f7768e", "#9ece6a", "#e0af68", "#7aa2f7", "#bb9af7", "#7dcfff"], "#7aa2f7"),
  "Rose Pine": preset("#191724", "#e0def4", "#403d52", ["#eb6f92", "#31748f", "#f6c177", "#9ccfd8", "#c4a7e7", "#ebbcba"], "#c4a7e7")
}

// Reversal's folder icons in its own yellows (front, back, fold): pale tones of the accent's hue in their place.
// Returns ["yellow", "new", ...] pairs for sed, or [] for an accent that is not "#rrggbb".
var folderYellows = ["#ffc841", "#f5aa1e", "#f08705"]
function folderShades(accent) {
  if (!/^#[0-9a-fA-F]{6}$/.test(accent)) return []
  const a = toHsl(rgb(accent)), s = Math.min(1, a.s * 1.1 + 0.05)
  return [0.8, 0.7, 0.6].reduce((o, l, i) => o.concat([folderYellows[i], hex(fromHsl(a.h, s, l))]), [])
}
