import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.components
import qs.services

ColumnLayout {
  id: page
  readonly property var s: Settings.s
  // systemd-logind's HandleLidSwitch, HandleLidSwitchExternalPower ("" follows the first) and HandlePowerKey
  property var logind: ["", "", ""]
  readonly property var actions: [{ value: "suspend", label: "Suspend" }, { value: "lock", label: "Lock" },
    { value: "poweroff", label: "Shut down" }, { value: "ignore", label: "Nothing" }]
  // a drop-in for all three, written as root through polkit, then logind rereads its config
  function setLogind(i, v) {
    const l = logind.slice()
    l[i] = v
    write.command = ["pkexec", "sh", "-c", logindScript, "sh", l[0], l[1] || l[0], l[2]]
    write.running = true
  }
  Process {
    id: read
    running: true
    command: ["busctl", "get-property", "org.freedesktop.login1", "/org/freedesktop/login1", "org.freedesktop.login1.Manager",
      "HandleLidSwitch", "HandleLidSwitchExternalPower", "HandlePowerKey"]
    stdout: StdioCollector { onStreamFinished: page.logind = text.trim().split("\n").map(l => l.replace(/^s "(.*)"$/, "$1")) }
  }
  // the kernel's charge limit (charge_control_end_threshold), "" where the laptop has none. An ASUS laptop's asusd (when it answers)
  // sets it again at every boot over anything else, so there asusctl changes it; elsewhere it is written as root,
  // with install.sh's udev rule that sets it again at boot (firmware forgets it), no rule for 100
  property string chargeLimit: ""
  property bool asus: false
  Process {
    id: readLimit
    running: true
    command: ["sh", "-c", 'asusctl battery info >/dev/null 2>&1 && echo asus; cat /sys/class/power_supply/BAT*/charge_control_end_threshold 2>/dev/null | head -n1']
    stdout: StdioCollector {
      onStreamFinished: {
        const l = text.trim().split("\n")
        page.asus = l[0] === "asus"
        page.chargeLimit = l[l.length - 1] === "asus" ? "" : l[l.length - 1]
      }
    }
  }
  Process { id: writeLimit; onExited: readLimit.running = true }
  readonly property string chargeScript: 'case $1 in [0-9]|[0-9][0-9]|100) ;; *) exit 2 ;; esac; '
    + 'for b in /sys/class/power_supply/BAT*/charge_control_end_threshold; do echo "$1" > "$b"; done; r=/etc/udev/rules.d/99-loom-charge-limit.rules; '
    + 'if [ "$1" = 100 ]; then rm -f "$r"; else printf \'ACTION=="add", SUBSYSTEM=="power_supply", KERNEL=="BAT[0-9]*", ATTR{charge_control_end_threshold}="%s"\\n\' "$1" > "$r"; fi'
  function setChargeLimit(v) {
    writeLimit.command = asus ? ["asusctl", "battery", "limit", String(v)] : ["pkexec", "sh", "-c", chargeScript, "sh", String(v)]
    writeLimit.running = true
  }
  // tests/shell.test.js runs this and chargeScript against a fake /etc and /sys
  readonly property string logindScript: 'mkdir -p /etc/systemd/logind.conf.d && printf "[Login]\\nHandleLidSwitch=%s\\nHandleLidSwitchExternalPower=%s\\nHandlePowerKey=%s\\n" "$1" "$2" "$3" '
    + '> /etc/systemd/logind.conf.d/50-loom.conf && systemctl reload systemd-logind'
  // logind takes a moment to reread: read back after it
  Process { id: write; onExited: reread.restart() }
  Timer { id: reread; interval: 500; onTriggered: read.running = true }
  readonly property var battery: UPower.displayDevice
  spacing: 10

  T { text: "Screen"; font.bold: true; color: Theme.accent; size: 1 }
  Setting {
    label: "Lock after"
    hint: "Idle minutes until the screen blanks and slock locks it (0: never)"
    Range { value: s.blankMinutes; from: 0; to: 60; suffix: " min"; onMoved: v => s.blankMinutes = v }
  }
  Setting {
    label: "Turn screen off after"
    hint: "DPMS, in idle minutes (0: never)"
    Range { value: s.screenOffMinutes; from: 0; to: 120; step: 5; suffix: " min"; onMoved: v => s.screenOffMinutes = v }
  }
  Setting {
    label: "Keep awake now"
    hint: "Suspends both until turned off (also on the bar)"
    Toggle { checked: KeepAwake.on; onToggled: c => KeepAwake.on = c }
  }
  Setting {
    label: "Suspend after locked"
    hint: "Minutes the screen stays locked before the computer sleeps (0: never); from the next lock"
    Range { value: s.suspendMinutes; from: 0; to: 120; step: 5; suffix: " min"; onMoved: v => s.suspendMinutes = v }
  }

  T { text: "Lock screen"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
  T { Layout.fillWidth: true; text: "From the next lock; needs Loom's slock (sudo make -C ~/Loom/Suckless/slock install)"; color: Theme.dim; size: -2 }
  Setting {
    label: "Blur"
    Range { value: s.lockBlur; from: 0; to: 60; suffix: " px"; onMoved: v => s.lockBlur = v }
  }
  Setting {
    label: "Darken"
    Range { value: s.lockDim; from: 0; to: 90; step: 5; suffix: "%"; onMoved: v => s.lockDim = v }
  }
  Setting {
    label: "Clock"
    hint: "The time and date above the password"
    Toggle { checked: s.lockClock; onToggled: c => s.lockClock = c }
  }
  Setting {
    label: "Message"
    hint: "A line under the clock, such as who to call if found"
    Field { text: s.lockMessage; placeholder: "None"; onAccepted: t => s.lockMessage = t.trim() }
  }

  T { text: "Lid and power button"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
  Setting {
    label: "Closing the lid"
    hint: "On battery"
    Select { options: page.actions; current: page.logind[0]; onPicked: v => page.setLogind(0, v) }
  }
  Setting {
    label: "Closing the lid, plugged in"
    Select { options: page.actions; current: page.logind[1] || page.logind[0]; onPicked: v => page.setLogind(1, v) }
  }
  Setting {
    label: "Power button"
    Select { options: page.actions; current: page.logind[2]; onPicked: v => page.setLogind(2, v) }
  }
  T { text: "systemd-logind handles these: changing one asks for the admin password"; color: Theme.dim; size: -2 }

  T { text: "Power profile"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16; visible: PowerProfiles.profile !== undefined }
  Setting {
    label: "Profile"
    hint: "power-profiles-daemon"
    Select {
      options: [{ value: PowerProfile.PowerSaver, label: "Power saver" }, { value: PowerProfile.Balanced, label: "Balanced" }]
        .concat(PowerProfiles.hasPerformanceProfile ? [{ value: PowerProfile.Performance, label: "Performance" }] : [])
      current: PowerProfiles.profile
      onPicked: v => PowerProfiles.profile = v
    }
  }

  T { text: "Battery"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16; visible: battery?.isLaptopBattery ?? false }
  Setting {
    visible: battery?.isLaptopBattery ?? false
    label: "Charge"
    T { text: Math.round((battery?.percentage ?? 0) * 100) + "%  " + UPowerDeviceState.toString(battery?.state ?? 0) }
  }
  Setting {
    visible: (battery?.isLaptopBattery ?? false) && (battery?.healthSupported ?? false)
    label: "Health"
    T { text: Math.round(battery?.healthPercentage ?? 0) + "%" }
  }
  Setting {
    visible: page.chargeLimit !== ""
    label: "Stop charging at"
    hint: "A battery kept below full lasts longer" + (page.asus ? "; asusd keeps it" : "; asks for the admin password")
    Select {
      // a limit set elsewhere (install.sh, asusctl) is listed too
      options: [...new Set([60, 70, 80, 90, 100, Number(page.chargeLimit) || 100])].sort((a, b) => a - b)
        .map(n => ({ value: String(n), label: n + "%" }))
      current: page.chargeLimit
      onPicked: v => page.setChargeLimit(v)
    }
  }
  Setting {
    visible: battery?.isLaptopBattery ?? false
    label: "Low battery warning"
    Range { value: s.batteryLow; from: s.batteryCritical + 1; to: 50; suffix: "%"; onMoved: v => s.batteryLow = v }
  }
  Setting {
    visible: battery?.isLaptopBattery ?? false
    label: "Critical level"
    Range { value: s.batteryCritical; from: 2; to: s.batteryLow - 1; suffix: "%"; onMoved: v => s.batteryCritical = v }
  }
  Setting {
    visible: battery?.isLaptopBattery ?? false
    label: "At the critical level"
    hint: "A minute after the warning, unless plugged in"
    Select {
      options: [{ value: "suspend", label: "Suspend" }, { value: "poweroff", label: "Shut down" }, { value: "none", label: "Only warn" }]
      current: s.batteryAction
      onPicked: v => s.batteryAction = v
    }
  }
  Item { Layout.fillHeight: true }
}
