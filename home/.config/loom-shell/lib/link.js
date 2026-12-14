// What the launcher offers for typed text that is a link: the URL to open or download, a magnet, or "".
// A bare domain ("github.com/x") gets https://; text with spaces is never a link.
function link(text) {
  const t = text.trim()
  if (/^magnet:\?\S+$/i.test(t) || /^https?:\/\/\S+$/i.test(t)) return t
  if (/^[a-z0-9-]+(\.[a-z0-9-]+)*\.[a-z]{2,}(:\d+)?(\/\S*)?$/i.test(t)) return "https://" + t
  return ""
}
