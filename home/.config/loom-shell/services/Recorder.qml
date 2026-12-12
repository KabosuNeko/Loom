pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// ~/.local/bin/recorder records while /tmp/recpid exists; its keybind and the bar call refresh()
Singleton {
  id: root

  property bool active: false

  function refresh() { check.running = true }
  function toggle() { run.running = true }

  Component.onCompleted: refresh()

  Process { id: check; command: ["test", "-f", "/tmp/recpid"]; onExited: code => root.active = code === 0 }
  Process { id: run; command: ["sh", "-c", "exec ~/.local/bin/recorder"]; onExited: root.refresh() }
}
