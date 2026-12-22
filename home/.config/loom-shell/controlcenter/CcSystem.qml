import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services

// A fastfetch-style summary of the machine
GridLayout {
  readonly property var i: SysInfo.info
  Component.onCompleted: SysInfo.findGpu()
  columns: 2
  columnSpacing: 14
  rowSpacing: 6

  Repeater {
    model: [
      ["󰣇  OS", i.os],
      ["󰒋  Host", i.host],
      ["󰌽  Kernel", i.kernel],
      ["󰅐  Uptime", SysInfo.uptimeText()],
      ["󰻠  CPU", (i.cpu ?? "") + " (" + (i.cores ?? "?") + ")"],
      ["󰍛  Memory", ((i.mem ?? 0) / 1048576).toFixed(1) + " GiB"],
      ["󰢮  GPU", SysInfo.gpu],
      ["  Shell", i.shell],
      ["󰕮  WM", "dwm"],
      ["  Loom", i.loom],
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

  Item { Layout.fillHeight: true; Layout.columnSpan: 2 }
}
