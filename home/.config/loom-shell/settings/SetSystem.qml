import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.components
import qs.services

// About this machine, time and name (timedatectl/hostnamectl: polkit asks for the password), health checks
ColumnLayout {
  id: page
  property var zones: []
  property string zone: ""
  property bool ntp: false
  property string host: ""
  property string locale: ""
  spacing: 10

  Component.onCompleted: { Health.refresh(); SysInfo.refresh() }

  Process {
    id: read
    running: true
    command: ["sh", "-c", 'echo "zone=$(timedatectl show -p Timezone --value)"; echo "ntp=$(timedatectl show -p NTP --value)"; '
      + 'echo "host=$(hostnamectl hostname 2>/dev/null || cat /etc/hostname)"; echo "locale=$(localectl status | sed -n "s/.*LANG=//p" | head -n1)"']
    stdout: StdioCollector {
      onStreamFinished: {
        for (const l of text.split("\n")) {
          const i = l.indexOf("=")
          if (i < 0) continue
          const k = l.slice(0, i), v = l.slice(i + 1)
          if (k === "zone") page.zone = v
          else if (k === "ntp") page.ntp = v === "yes"
          else if (k === "host") page.host = v
          else if (k === "locale") page.locale = v
        }
      }
    }
  }
  Process {
    running: true
    command: ["timedatectl", "list-timezones"]
    stdout: StdioCollector { onStreamFinished: page.zones = text.split("\n").filter(z => z !== "") }
  }
  // polkit prompts through loom-polkit; reread whatever the outcome
  Process { id: change; onExited: read.running = true }
  function run(cmd) { change.command = cmd; change.running = true }

  Loader { Layout.fillWidth: true; source: "../controlcenter/CcSystem.qml" }

  T { text: "Time and name"; font.bold: true; Layout.topMargin: 6 }
  Setting {
    label: "Time zone"
    Select { options: page.zones; current: page.zone; onPicked: v => page.run(["timedatectl", "set-timezone", v]) }
  }
  Setting {
    label: "Set time automatically"
    hint: "NTP through systemd-timesyncd"
    Toggle { checked: page.ntp; onToggled: c => page.run(["timedatectl", "set-ntp", c ? "true" : "false"]) }
  }
  Setting {
    label: "Computer name"
    Field { text: page.host; onAccepted: t => { if (/^[A-Za-z0-9-]{1,63}$/.test(t)) page.run(["hostnamectl", "hostname", t]) } }
  }
  Setting {
    label: "Language"
    hint: "Set with localectl set-locale after enabling it in /etc/locale.gen (root)"
    T { text: page.locale || "unknown" }
  }

  T { text: "Clipboard"; font.bold: true; Layout.topMargin: 6 }
  Setting {
    label: "Keep clipboard history"
    hint: "Copied text for Super+Shift+V, in memory only; passwords you copy land here too"
    Toggle { checked: Settings.s.clipboardHistory; onToggled: c => Settings.s.clipboardHistory = c }
  }
  Setting {
    label: "Forget after"
    hint: "0 keeps entries until the shell restarts"
    Range { value: Settings.s.clipboardForgetMinutes; from: 0; to: 120; step: 5; suffix: " min"; onMoved: v => Settings.s.clipboardForgetMinutes = v }
  }
  Setting {
    label: "History"
    hint: Clipboard.history.length + " entries"
    Button { text: "Clear"; enabled: Clipboard.history.length > 0; onClicked: Clipboard.wipe() }
  }

  RowLayout {
    Layout.topMargin: 6
    T { text: "Health"; font.bold: true; Layout.fillWidth: true }
    Button { text: Health.running ? "Checking…" : "Check again"; enabled: !Health.running; onClicked: Health.refresh() }
  }
  Repeater {
    model: Health.rows
    RowLayout {
      required property var modelData
      Layout.fillWidth: true
      spacing: 8
      T {
        text: modelData.level === "ok" ? "󰄬" : modelData.level === "warn" ? "󰀦" : "󰅚"
        color: modelData.level === "ok" ? Theme.dim : Theme.accent
      }
      T { Layout.preferredWidth: 180; text: modelData.name }
      T { Layout.fillWidth: true; text: modelData.detail; color: Theme.dim; wrapMode: Text.Wrap; elide: Text.ElideNone }
    }
  }
  Item { Layout.fillHeight: true }
}
