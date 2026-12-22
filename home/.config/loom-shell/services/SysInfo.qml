pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Static facts about the machine plus uptime; read again each time the control center opens
Singleton {
  id: root

  property var info: ({})
  property string gpu: ""
  readonly property string user: Quickshell.env("USER")

  function uptimeText() {
    const s = Number(info.uptime || 0)
    const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60)
    const part = (n, w) => n + " " + w + (n === 1 ? "" : "s")
    return (d ? part(d, "day") + " " : "") + (h ? part(h, "hour") + " " : "") + part(m, "minute")
  }

  function refresh() { proc.running = true }

  Process {
    id: proc
    command: ["sh", "-c", '. /etc/os-release; echo "os=$PRETTY_NAME"; echo "host=$(cat /etc/hostname)"; echo "kernel=$(uname -r)"; '
      + 'echo "cpu=$(sed -n "s/^model name[[:space:]]*: //p" /proc/cpuinfo | head -n1)"; echo "cores=$(nproc)"; '
      + 'echo "mem=$(sed -n "s/^MemTotal: *\\([0-9]*\\).*/\\1/p" /proc/meminfo)"; echo "uptime=$(cut -d" " -f1 /proc/uptime)"; echo "shell=${SHELL##*/}"; '
      + 'echo "loom=$(git -C "$(readlink -f "$HOME/.config/loom-shell")" log -1 --format="%h, %cs" 2>/dev/null)"']
    stdout: StdioCollector {
      onStreamFinished: {
        const out = {}
        for (const line of text.split("\n")) {
          const i = line.indexOf("=")
          if (i > 0) out[line.slice(0, i)] = line.slice(i + 1)
        }
        root.info = out
      }
    }
  }

  // once, when a page shows it: lspci wakes a sleeping NVIDIA card, which takes about 2 s
  function findGpu() { if (gpu === "") lspci.running = true }
  Process {
    id: lspci
    command: ["sh", "-c", 'lspci 2>/dev/null | sed -n "s/^.*\\(VGA compatible\\|3D\\|Display\\) controller: //p" | sed "s/ (rev .*//" | paste -sd "," | sed "s/,/, /g"']
    stdout: StdioCollector { onStreamFinished: root.gpu = text.trim() }
  }

  Component.onCompleted: refresh()
}
