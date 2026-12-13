// emoji-test.txt (unicode-emoji): "1F600 ; fully-qualified # 😀 E1.0 grinning face" -> { char, name }
function parseEmoji(text) {
  const out = []
  for (const line of text.split("\n")) {
    const m = /;\s*fully-qualified\s*#\s*(\S+)\s+E\d+\.\d+\s+(.+)$/.exec(line)
    if (m) out.push({ char: m[1], name: m[2] })
  }
  return out
}
