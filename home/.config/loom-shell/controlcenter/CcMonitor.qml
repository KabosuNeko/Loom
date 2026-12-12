import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.components
import qs.services

// CPU, memory, disk and temperature, sampled every 2 s while this page is open
ColumnLayout {
  id: page
  property var last: null
  property real cpu: 0
  property real memUsed: 0
  property real memTotal: 1
  property real diskUsed: 0
  property real diskTotal: 1
  property real temp: -1
  spacing: 12

  function gib(kb) { return (kb / 1048576).toFixed(1) + " GiB" }

  Process {
    id: sample
    command: ["sh", "-c", "head -1 /proc/stat; awk '/^(MemTotal|MemAvailable):/{print $2}' /proc/meminfo; df -k --output=used,size / | tail -1; cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo -1"]
    stdout: StdioCollector {
      onStreamFinished: {
        const l = text.trim().split("\n")
        const t = l[0].split(/\s+/).slice(1).map(Number)
        const idle = t[3] + t[4], total = t.reduce((a, b) => a + b, 0)
        if (page.last) page.cpu = 1 - (idle - page.last.idle) / Math.max(1, total - page.last.total)
        page.last = { idle: idle, total: total }
        page.memTotal = Number(l[1])
        page.memUsed = page.memTotal - Number(l[2])
        const d = l[3].trim().split(/\s+/).map(Number)
        page.diskUsed = d[0]
        page.diskTotal = d[1]
        page.temp = Number(l[4]) / 1000
      }
    }
  }

  Timer { running: true; repeat: true; triggeredOnStart: true; interval: 2000; onTriggered: sample.running = true }

  component Meter: ColumnLayout {
    required property string label
    required property string value
    required property real ratio
    Layout.fillWidth: true
    spacing: 4
    RowLayout {
      T { text: label; Layout.fillWidth: true }
      T { text: value; color: Theme.dim }
    }
    Rectangle {
      Layout.fillWidth: true
      implicitHeight: 8
      radius: 4
      color: Theme.surface2
      Rectangle {
        width: parent.width * Math.max(0, Math.min(1, ratio))
        height: parent.height
        radius: 4
        color: Theme.accent
        Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
      }
    }
  }

  Meter { label: "󰻠  CPU"; value: Math.round(page.cpu * 100) + "%"; ratio: page.cpu }
  Meter { label: "󰍛  Memory"; value: page.gib(page.memUsed) + " / " + page.gib(page.memTotal); ratio: page.memUsed / page.memTotal }
  Meter { label: "󰋊  Disk /"; value: page.gib(page.diskUsed) + " / " + page.gib(page.diskTotal); ratio: page.diskUsed / page.diskTotal }
  Meter { visible: page.temp >= 0; label: "󰔏  Temperature"; value: Math.round(page.temp) + "°C"; ratio: page.temp / 100 }

  Item { Layout.fillHeight: true }
}
