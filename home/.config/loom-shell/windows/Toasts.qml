import QtQuick
import Quickshell.Services.Notifications
import Quickshell
import qs.components
import qs.services

// Notification toasts in the corner Settings names, newest at the top
PanelWindow {
  readonly property string at: Settings.s.popupPosition
  anchors { top: at.startsWith("top"); bottom: at.startsWith("bottom"); right: at.endsWith("right"); left: at.endsWith("left") }
  margins { top: Theme.barHeight + 8; bottom: 8; right: 8; left: 8 }
  exclusionMode: ExclusionMode.Ignore
  implicitWidth: Settings.s.popupWidth
  implicitHeight: Math.max(1, column.implicitHeight)
  // shrinks with the toasts sliding up, not before them: those would be cut off below the window
  Behavior on implicitHeight { enabled: !Settings.s.reduceMotion; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
  color: "transparent"

  Column {
    id: column
    width: parent.width
    spacing: 6
    // a new toast fades in, the others slide to make room or close the gap
    add: Transition { enabled: !Settings.s.reduceMotion; NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 140 } }
    move: Transition { enabled: !Settings.s.reduceMotion; NumberAnimation { property: "y"; duration: 140; easing.type: Easing.OutCubic } }

    Repeater {
      // by identity: a plain array would rebuild every toast, and restart its time, with each new one
      model: ScriptModel { values: Notifs.popups.slice().reverse() }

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
          NoteActions { id: actions; width: parent.width; topPadding: 4; note: toast.modelData; onInvoked: Notifs.closePopup(toast.modelData) }
        }

        HoverHandler { id: hover }
        // critical ones stay until clicked, the one under the pointer until it leaves; a toast that times out fades first
        property bool leaving: false
        opacity: leaving ? 0 : 1
        Behavior on opacity { enabled: !Settings.s.reduceMotion; NumberAnimation { duration: 140 } }
        Timer {
          id: expiry
          running: !toast.leaving && toast.modelData.urgency !== NotificationUrgency.Critical && !hover.hovered
          interval: Settings.s.popupSeconds * 1000
          onTriggered: toast.leaving = true
        }
        Timer { running: toast.leaving; interval: Settings.s.reduceMotion ? 1 : 140; onTriggered: Notifs.hidePopup(toast.modelData) }

        // new text starts the time again
        Connections {
          target: toast.modelData
          function onSummaryChanged() { toast.leaving = false; if (expiry.running) expiry.restart() }
          function onBodyChanged() { toast.leaving = false; if (expiry.running) expiry.restart() }
        }

        TapHandler {
          onTapped: point => {
            // a button under the same press has done its own action
            if (actions.visible && actions.contains(actions.mapFromItem(toast, point.position))) return
            const def = toast.modelData.actions.find(a => a.identifier === "default")
            if (def) def.invoke()
            Notifs.closePopup(toast.modelData)
          }
        }
      }
    }
  }
}
