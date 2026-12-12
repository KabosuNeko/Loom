import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.components
import qs.services

ColumnLayout {
  readonly property var s: Settings.s
  readonly property var battery: UPower.displayDevice
  spacing: 10

  T { text: "Screen"; font.bold: true }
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

  T { text: "Power profile"; font.bold: true; Layout.topMargin: 6; visible: PowerProfiles.profile !== undefined }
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

  T { text: "Battery"; font.bold: true; Layout.topMargin: 6; visible: battery?.isLaptopBattery ?? false }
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
  T {
    Layout.fillWidth: true
    Layout.topMargin: 6
    text: "Lid and power-button actions belong to systemd-logind (/etc/systemd/logind.conf, root)."
    color: Theme.dim
    size: -2
    wrapMode: Text.Wrap
    elide: Text.ElideNone
  }
  Item { Layout.fillHeight: true }
}
