import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.components
import qs.services

// Panels.qr as a QR code for a phone to scan: the clipboard from the launcher, a Wi-Fi network from Settings
PanelWindow {
  id: win
  property string png: ""

  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  focusable: true

  function draw() { if (Panels.qr) encode.exec(["sh", "-c", 'printf "%s" "$1" | qrencode -o - -s 8 -m 2 | base64 -w0', "sh", Panels.qr.text]) }
  Component.onCompleted: draw()
  // a second croc send opens its code over the first's
  Connections { target: Panels; function onQrChanged() { win.draw() } }
  Process {
    id: encode
    stdout: StdioCollector { onStreamFinished: win.png = text.trim() }
  }

  MouseArea { anchors.fill: parent; onClicked: Panels.qr = null }

  Rectangle {
    id: card
    transform: Appear { target: card }
    anchors.centerIn: parent
    width: 340
    height: col.implicitHeight + 32
    radius: Theme.radius
    color: Theme.panel
    border.color: Theme.edge
    focus: true
    Keys.onEscapePressed: Panels.qr = null

    MouseArea { anchors.fill: parent }

    ColumnLayout {
      id: col
      anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
      spacing: 10
      T { text: Panels.qr?.title ?? ""; font.bold: true }
      Rectangle {
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: 280
        implicitHeight: 280
        // a QR code reads best dark on light, whatever the theme
        color: "white"
        radius: Theme.radius
        Image {
          anchors { fill: parent; margins: 8 }
          visible: win.png !== ""
          source: win.png === "" ? "" : "data:image/png;base64," + win.png
          fillMode: Image.PreserveAspectFit
          smooth: false
        }
        T { anchors.centerIn: parent; visible: win.png === ""; text: "Too long for a QR code"; color: "black" }
      }
      T { Layout.fillWidth: true; text: Panels.qr?.hint ?? ""; color: Theme.dim; size: -1; wrapMode: Text.Wrap; elide: Text.ElideNone }
    }
  }
}
