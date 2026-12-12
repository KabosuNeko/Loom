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
