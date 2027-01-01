import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.components
import qs.services

// CPU, memory, disk and temperature, sampled every 2 s while this page is open
GridLayout {
  id: page
  property var last: null
  // the last minute, newest last; a load needs two samples, so the second one comes early
  property var loads: []
  property real memUsed: 0
  property real memTotal: 1
  property real diskUsed: 0
  property real diskTotal: 1
  property real temp: -1
  columns: 2
  rowSpacing: 10
  columnSpacing: 10
  uniformCellWidths: true
  uniformCellHeights: true

  function gib(kb) { return (kb / 1048576).toFixed(1) + " GiB" }

  Process {
    id: sample
    // builtins read /proc and df takes the shell's place: one process a sample
    command: ["sh", "-c", 'read -r l < /proc/stat; echo "$l"; while read -r k v _; do case $k in MemTotal:|MemAvailable:) echo "$v" ;; esac; done < /proc/meminfo; '
      + '{ read -r t < /sys/class/thermal/thermal_zone0/temp; } 2>/dev/null || t=-1; echo "$t"; exec df -k --output=used,size /']
    stdout: StdioCollector {
      onStreamFinished: {
        const l = text.trim().split("\n")
        const t = l[0].split(/\s+/).slice(1).map(Number)
        const idle = t[3] + t[4], total = t.reduce((a, b) => a + b, 0)
        if (page.last) page.loads = page.loads.concat([1 - (idle - page.last.idle) / Math.max(1, total - page.last.total)]).slice(-30)
        page.last = { idle: idle, total: total }
        page.memTotal = Number(l[1])
        page.memUsed = page.memTotal - Number(l[2])
        page.temp = Number(l[3]) / 1000
        // l[4] is df's header
        const d = l[5].trim().split(/\s+/).map(Number)
        page.diskUsed = d[0]
        page.diskTotal = d[1]
      }
    }
  }

  Timer { running: true; repeat: true; triggeredOnStart: true; interval: page.loads.length === 0 ? 400 : 2000; onTriggered: sample.running = true }

  component Reading: Card {
    required property string icon
    required property string label
    required property string value
    property string detail
    default property alias graph: slot.data
    Layout.fillWidth: true
    Layout.fillHeight: true
    implicitHeight: 148

    ColumnLayout {
      anchors { fill: parent; margins: 12 }
      spacing: 2
      RowLayout {
        spacing: 8
        T { text: icon; color: Theme.accent }
        T { text: label; color: Theme.dim; Layout.fillWidth: true }
      }
      T { text: value; size: 12; font.bold: true }
      T { text: detail; color: Theme.dim; size: -1 }
      Item { id: slot; Layout.fillWidth: true; Layout.fillHeight: true }
    }
  }

  component Meter: Rectangle {
    required property real ratio
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
    height: 8
    color: Theme.surface2
    Rectangle {
      width: parent.width * Math.max(0, Math.min(1, ratio))
      height: parent.height
      color: Theme.accent
      Behavior on width { enabled: !Settings.s.reduceMotion; NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
    }
  }

  Reading {
    icon: "󰻠"; label: "CPU"
    // alone on its row where there is no temperature to show
    Layout.columnSpan: page.temp >= 0 ? 1 : 2
    value: page.loads.length > 0 ? Math.round(page.loads[page.loads.length - 1] * 100) + "%" : "…"
    detail: (SysInfo.info.cores ?? "?") + " threads, last minute"
    Row {
      id: bars
      anchors { fill: parent; topMargin: 6 }
      spacing: 1
      Repeater {
        model: 30
        Rectangle {
          required property int index
          readonly property real load: page.loads[index - 30 + page.loads.length] ?? 0
          anchors.bottom: parent.bottom
          width: (bars.width - 29) / 30
          height: Math.max(1, load * bars.height)
          color: load > 0 ? Theme.accent : Theme.surface2
        }
      }
    }
  }
  Reading {
    visible: page.temp >= 0
    icon: "󰔏"; label: "Temperature"
    value: Math.round(page.temp) + "°C"
    Meter { ratio: page.temp / 100 }
  }
  Reading {
    icon: "󰍛"; label: "Memory"
    value: page.gib(page.memUsed)
    detail: "of " + page.gib(page.memTotal)
    Meter { ratio: page.memUsed / page.memTotal }
  }
  Reading {
    icon: "󰋊"; label: "Disk /"
    value: page.gib(page.diskUsed)
    detail: "of " + page.gib(page.diskTotal)
    Meter { ratio: page.diskUsed / page.diskTotal }
  }
}
