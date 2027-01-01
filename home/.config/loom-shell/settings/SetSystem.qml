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

  Component.onCompleted: { Health.refresh(); SysInfo.refresh(); SysInfo.findGpu() }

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

  GridLayout {
    Layout.fillWidth: true
    columns: 2
    columnSpacing: 14
    rowSpacing: 6

    Repeater {
      model: [
        ["󰣇  OS", SysInfo.info.os],
        ["󰒋  Host", SysInfo.info.host],
        ["󰌽  Kernel", SysInfo.info.kernel],
        ["󰅐  Uptime", SysInfo.uptimeText()],
        ["󰻠  CPU", (SysInfo.info.cpu ?? "") + " (" + (SysInfo.info.cores ?? "?") + ")"],
        ["󰍛  Memory", ((SysInfo.info.mem ?? 0) / 1048576).toFixed(1) + " GiB"],
        ["󰢮  GPU", SysInfo.gpu],
        ["  Shell", SysInfo.info.shell],
        ["󰕮  WM", "dwm"],
        ["  Loom", SysInfo.info.loom],
        ["󰍹  Display", Quickshell.screens.map(s => s.width + "x" + s.height).join(", ")]
      ]
      delegate: Repeater {
        required property var modelData
        model: 2
        T {
          required property int index
          Layout.fillWidth: index === 1
          text: modelData[index] ?? ""
          color: index === 0 ? Theme.accent : Theme.fg
        }
      }
    }
  }

  Section { text: "Time and name" }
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

  // what can go: old package versions, packages nothing needs, the trash, yay's build cache
  QtObject {
    id: clean
    property var sizes: ["", "", ""]
    property var orphans: []
  }
  Process {
    id: measure
    running: true
    command: ["sh", "-c", 'printf "%s\\t%s\\t%s\\n" "$({ paccache -dvvk1; paccache -dvvuk0; } 2>/dev/null | grep "^/" | sort -u | tr "\\n" "\\0" | du -ch --files0-from=- 2>/dev/null | sed -n "\\$s/\\t.*//p" | grep -vx 0)" '
      + '"$(du -sh "$HOME/.local/share/Trash" 2>/dev/null | cut -f1)" "$(du -sh "$HOME/.cache/yay" 2>/dev/null | cut -f1)"; pacman -Qdtq 2>/dev/null']
    stdout: StdioCollector {
      onStreamFinished: {
        const l = text.split("\n")
        clean.sizes = l[0].split("\t")
        clean.orphans = l.slice(1).filter(x => x !== "")
      }
    }
  }
  Process { id: cleaner; onExited: measure.running = true }

  Section { text: "Backup" }
  QtObject {
    id: backup
    property string path: "~/loom-settings.json"
    property string status: ""
  }
  Setting {
    label: "Settings file"
    hint: backup.status || "Every setting on this page and the others, as one file to keep or carry to another machine"
    RowLayout {
      spacing: 6
      Field { id: backupPath; text: backup.path; placeholder: "~/loom-settings.json"; onAccepted: t => backup.path = t.trim() }
      Button {
        text: "Export"
        onClicked: {
          backup.path = backupPath.value.trim() || backup.path
          exporter.exec(["sh", "-c", 'cp "$1" "$2"', "sh", Settings.home("~/.local/state/loom-shell/settings.json"), Settings.home(backup.path)])
        }
      }
      Button {
        text: "Import"
        onClicked: {
          backup.path = backupPath.value.trim() || backup.path
          importer.exec(["cat", Settings.home(backup.path)])
        }
      }
    }
  }
  Process { id: exporter; onExited: code => backup.status = code === 0 ? "Saved to " + backup.path : "Could not write " + backup.path }
  Process {
    id: importer
    stdout: StdioCollector {
      onStreamFinished: {
        if (text === "") return
        let j = null
        try { j = JSON.parse(text) } catch (e) {}
        // only a settings file: a JSON object carrying settings keys, never just any file
        if (j === null || typeof j !== "object" || Array.isArray(j) || !("wallpaper" in j && "barHeight" in j)) {
          backup.status = "Not a Loom settings file: nothing changed"
          return
        }
        Settings.restore(text)
        backup.status = "Loaded from " + backup.path
      }
    }
    onExited: code => { if (code !== 0) backup.status = "Could not read " + backup.path }
  }

  Section { text: "Clean up" }
  Setting {
    label: "Package cache"
    hint: clean.sizes[0] ? "Old versions of installed packages and every uninstalled one: " + clean.sizes[0] + " to free (paccache)" : "Nothing to free"
    Button { text: "Clean"; enabled: !!clean.sizes[0]; onClicked: cleaner.exec(["pkexec", "sh", "-c", "paccache -rk1; paccache -ruk0"]) }
  }
  Setting {
    label: "Unused packages"
    hint: clean.orphans.length === 0 ? "None: every dependency is still needed" : clean.orphans.length + " installed as dependencies that nothing needs now: " + clean.orphans.join(", ")
    ConfirmButton {
      label: "Remove"
      enabled: clean.orphans.length > 0
      onConfirmed: cleaner.exec(["pkexec", "pacman", "-Rns", "--noconfirm"].concat(clean.orphans))
    }
  }
  Setting {
    label: "Trash"
    hint: clean.sizes[1] ? clean.sizes[1] + ", deleted for good" : "Empty"
    ConfirmButton {
      label: "Empty"
      enabled: !!clean.sizes[1]
      onConfirmed: cleaner.exec(["gio", "trash", "--empty"])
    }
  }
  Setting {
    label: "AUR build cache"
    hint: clean.sizes[2] ? clean.sizes[2] + " of sources yay keeps after building" : "Empty"
    Button { text: "Clean"; enabled: !!clean.sizes[2]; onClicked: cleaner.exec(["sh", "-c", 'rm -rf "$HOME/.cache/yay"/*']) }
  }

  RowLayout {
    Layout.topMargin: 6
    Section { text: "Health"; Layout.fillWidth: true }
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
