import QtQuick
import QtQuick.Layouts
import "../lib/notify.js" as Notify
import qs.components
import qs.services

ColumnLayout {
  spacing: 8

  // "20:55", with the day when it was not today
  function when(time) {
    if (!time) return ""
    const t = new Date(time)
    return Qt.formatDateTime(t, t.toDateString() === new Date().toDateString() ? "hh:mm" : "ddd hh:mm")
  }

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
    model: Notify.groups(Notifs.history)

    delegate: Card {
      id: row
      required property var modelData
      readonly property var last: modelData.last
      width: ListView.view.width
      implicitHeight: col.implicitHeight + 16

      ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
        spacing: 2
        RowLayout {
          spacing: 8
          T { Layout.fillWidth: true; text: row.last.appName + (row.modelData.all.length > 1 ? "  ×" + row.modelData.all.length : ""); color: Theme.dim; size: -2 }
          T { text: when(Notifs.times[row.last.id]); color: Theme.dim; size: -2 }
          IconButton { size: 20; icon: "󰅖"; onClicked: row.modelData.all.forEach(n => n.dismiss()) }
        }
        T { Layout.fillWidth: true; text: row.last.summary; font.bold: true }
        T { Layout.fillWidth: true; visible: text !== ""; text: row.last.body; wrapMode: Text.Wrap; maximumLineCount: 3; textFormat: Text.PlainText; size: -1 }
        NoteActions { Layout.fillWidth: true; Layout.topMargin: 4; note: row.last }
      }
    }
  }
}
