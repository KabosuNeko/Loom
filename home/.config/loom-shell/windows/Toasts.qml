import QtQuick
import Quickshell.Services.Notifications
import Quickshell
import qs.components
import qs.services

// Notification toasts in the top-right corner, newest at the top
PanelWindow {
  anchors { top: true; right: true }
  margins { top: Theme.barHeight + 8; right: 8 }
  exclusionMode: ExclusionMode.Ignore
  implicitWidth: 340
  implicitHeight: Math.max(1, column.implicitHeight)
  color: "transparent"

  Column {
    id: column
    width: parent.width
    spacing: 6

    Repeater {
      model: Notifs.popups.slice().reverse()

      Rectangle {
        id: toast
        required property var modelData
        width: column.width
        implicitHeight: body.implicitHeight + 20
        radius: Theme.radius
        color: Theme.panel
        border.color: modelData.urgency === NotificationUrgency.Critical ? Theme.accent : Theme.edge

        Column {
          id: body
          anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
          spacing: 2
          T { width: parent.width; text: toast.modelData.appName; color: Theme.dim; size: -1 }
          T { width: parent.width; text: toast.modelData.summary; font.bold: true }
          T {
            width: parent.width
            visible: text !== ""
            text: toast.modelData.body
            wrapMode: Text.Wrap
            maximumLineCount: 4
            textFormat: Text.PlainText
          }
        }

        // critical ones stay until clicked
        Timer {
          running: toast.modelData.urgency !== NotificationUrgency.Critical
          interval: Settings.s.popupSeconds * 1000
          onTriggered: Notifs.hidePopup(toast.modelData)
        }

        TapHandler {
          onTapped: {
            const def = toast.modelData.actions.find(a => a.identifier === "default")
            if (def) def.invoke()
            Notifs.hidePopup(toast.modelData)
          }
        }
      }
    }
  }
}
