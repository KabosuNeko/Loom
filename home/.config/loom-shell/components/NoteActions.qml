import QtQuick
import qs.services

// A notification's action buttons ("Reply", "Open"); pressing the notification itself runs its "default" one
Flow {
  id: root
  required property var note
  signal invoked()
  readonly property var actions: (note?.actions ?? []).filter(a => a.identifier !== "default" && a.text !== "")
  visible: actions.length > 0
  spacing: 6
  Repeater {
    model: root.actions
    Button {
      required property var modelData
      text: modelData.text
      onClicked: { modelData.invoke(); root.invoked() }
    }
  }
}
