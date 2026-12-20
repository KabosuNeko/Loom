pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// What could be updated: repo packages (checkupdates, no root), AUR (yay -Qua) and Loom itself
// (commits on origin). Checking never installs; updating opens a terminal where pacman asks as usual.
// The terminal is detached: reloading the shell must never kill a running pacman.
Singleton {
  id: root

  property var repo: []
  property var aur: []
  property int loomBehind: 0
  property date checked
  readonly property bool checking: check.running
  readonly property int count: repo.length + aur.length + (loomBehind > 0 ? 1 : 0)

  function refresh() { if (!check.running) check.running = true }
  function updateSystem() { Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/loom-term", "-t", "Update", "sh", "-c", 'yay -Syu; s=$?; printf "\\nDone (%s). Enter closes.\\n" "$s"; read -r _']) }
  function updateLoom() { Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/loom-term", "-t", "Update Loom", "sh", "-c", '"$HOME/.local/bin/loom-update"; printf "\\nEnter closes.\\n"; read -r _']) }

  // the page also checks when it opens; the timer runs only while the bar widget is shown, and waits out the login
  Timer {
    running: Settings.shown("updates")
    repeat: true
    interval: root.checked.getTime() > 0 ? Math.max(30000, 3 * 3600 * 1000 - (Date.now() - root.checked.getTime())) : 30000
    onTriggered: root.refresh()
  }

  Process {
    id: check
    // sections split by "@@"; a missing tool or no network leaves its section empty
    command: ["sh", "-c", 'echo @@repo; checkupdates 2>/dev/null; echo @@aur; yay -Qua 2>/dev/null; echo @@loom; '
      + 'r="$(readlink -f "$HOME/.config/loom-shell")/../../.."; '
      + 'GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=10" timeout 30 git -C "$r" fetch -q 2>/dev/null && git -C "$r" rev-list --count "HEAD..@{u}" 2>/dev/null; true']
    stdout: StdioCollector {
      onStreamFinished: {
        const sec = { repo: [], aur: [], loom: [] }
        let cur = null
        for (const l of text.split("\n")) {
          if (l.startsWith("@@")) cur = sec[l.slice(2)]
          else if (cur && l.trim() !== "") cur.push(l.trim())
        }
        root.repo = sec.repo
        root.aur = sec.aur
        root.loomBehind = Number(sec.loom[0] ?? 0) || 0
        root.checked = new Date()
      }
    }
  }
}
