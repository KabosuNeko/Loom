import QtQuick

// A one-line text box; `accepted` fires on Enter or when focus leaves with a changed text
Rectangle {
  id: root

  property string text
  property string placeholder
  // what is typed now, before it is accepted
  readonly property alias value: input.text
  function clear() { input.text = "" }
  signal accepted(string text)

  implicitWidth: 220
  implicitHeight: 26
  radius: Theme.radius
  color: Theme.surface
  border.width: input.activeFocus ? 1 : 0
  border.color: Theme.accent

  TextInput {
    id: input
    anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
    verticalAlignment: TextInput.AlignVCenter
    clip: true
    text: root.text
    color: Theme.fg
    font.family: Theme.font
    font.pixelSize: Theme.fontSize
    onAccepted: { root.accepted(text); focus = false }
    onActiveFocusChanged: if (!activeFocus && text !== root.text) root.accepted(text)
    Keys.onEscapePressed: { text = root.text; focus = false }
  }
  T {
    anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
    visible: input.text === "" && !input.activeFocus
    text: root.placeholder
    color: Theme.dim
  }
}
