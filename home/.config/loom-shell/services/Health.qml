pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// One-shot session checks for the System page: failed units, full disks, missing tools,
// the helpers that should be running. Rows: { level: ok|warn|bad, name, detail }.
Singleton {
  id: root

  property var rows: []
  readonly property bool running: proc.running

  function refresh() { if (!proc.running) proc.running = true }

  Process {
    id: proc
    command: [Settings.home("~/.local/bin/loom-health"), "picom", "xss-lock", "fcitx5"].concat(Settings.s.nightLight ? ["redshift"] : [])  // redshift runs only while the night light is on
    stdout: StdioCollector {
      onStreamFinished: root.rows = text.split("\n").map(l => l.split("\t")).filter(f => f.length === 3)
        .map(f => ({ level: f[0], name: f[1], detail: f[2].trim() }))
        .concat([Polkit.registered ? { level: "ok", name: "Polkit agent", detail: "running" }
                                   : { level: "bad", name: "Polkit agent", detail: "not registered: another one runs, or apps cannot ask for admin rights" }])
    }
  }
}
