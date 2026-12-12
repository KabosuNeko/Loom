import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

ColumnLayout {
  spacing: 8

  RowLayout {
    Layout.fillWidth: true
    T { Layout.fillWidth: true; text: Notifs.history.length + " notification" + (Notifs.history.length === 1 ? "" : "s"); color: Theme.dim }
    IconButton { size: 24; icon: Notifs.dnd ? "󰂛" : "󰂚"; active: Notifs.dnd; onClicked: Notifs.toggleDnd() }
    IconButton { size: 24; icon: "󰎟"; onClicked: Notifs.clear() }
  }

  ListView {
    // the arrows walk the rows' buttons (nav.js), not the list's own current item
    keyNavigationEnabled: false
    Layout.fillWidth: true
    Layout.fillHeight: true
    clip: true
    spacing: 6
    model: Notifs.history.slice().reverse()

    delegate: Rectangle {
      required property var modelData
      width: ListView.view.width
      implicitHeight: col.implicitHeight + 16
      radius: Theme.radius
      color: Theme.card

      Column {
        id: col
        anchors { left: parent.left; right: close.left; top: parent.top; margins: 8 }
        spacing: 2
        T { width: parent.width; text: modelData.appName; color: Theme.dim; size: -2 }
        T { width: parent.width; text: modelData.summary; font.bold: true }
        T { width: parent.width; visible: text !== ""; text: modelData.body; wrapMode: Text.Wrap; maximumLineCount: 3; textFormat: Text.PlainText; size: -1 }
      }
      IconButton {
        id: close
        anchors { right: parent.right; top: parent.top; margins: 6 }
        size: 20
        icon: "󰅖"
        onClicked: modelData.dismiss()
      }
    }
  }
}
