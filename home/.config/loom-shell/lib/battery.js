// The mark to warn about now (15, then 5) or 0. `warnedAt` is the last mark
// warned about during this discharge, 101 when none. (From Ringo's battery.js.)
function warningMark(level, warnedAt) {
  for (const mark of [5, 15])
    if (level <= mark && mark < warnedAt) return mark
  return 0
}

// Nerd-font battery glyph for a level in tenths (0..10), charging or not
function glyph(tenths, charging) {
  const t = Math.max(0, Math.min(10, tenths))
  return (charging ? ["󰢟", "󰢜", "󰂆", "󰂇", "󰂈", "󰢝", "󰂉", "󰢞", "󰂊", "󰂋", "󰂅"]
                   : ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"])[t]
}

// Seconds left as "5h 12m", "48m" or "" when unknown
function duration(seconds) {
  const m = Math.round(seconds / 60)
  if (m <= 0) return ""
  return m >= 60 ? Math.floor(m / 60) + "h " + String(m % 60).padStart(2, "0") + "m" : m + "m"
}
