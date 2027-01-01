import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services

// polkit asking for an admin's password (pkexec, mounting a disk, a system network). Its own size, not an Overlay:
// a click elsewhere must not refuse. dwm leaves it the keyboard meanwhile, so the password never lands in another window
PanelWindow {
  id: win
  required property var flow

  exclusionMode: ExclusionMode.Ignore
  implicitWidth: 400
  implicitHeight: col.implicitHeight + 32
  color: "transparent"
  focusable: true

  // polkit lists every admin, in no useful order
  Component.onCompleted: {
    const me = flow.identities.find(i => !i.isGroup && i.string === SysInfo.user)
    if (me) flow.selectedIdentity = me
  }
  function submit() {
    if (!flow?.isResponseRequired) return
    flow.submit(input.text)
    input.text = ""  // clear() could be undone
  }

  PanelBox {
    id: card
    anchors.fill: parent
    transform: Appear { target: card; from: 0 }
    Keys.onEscapePressed: win.flow?.cancelAuthenticationRequest()

    ColumnLayout {
      id: col
      anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
      spacing: 10

      T { text: "Admin password"; font.bold: true }
      T { Layout.fillWidth: true; text: win.flow?.message ?? ""; wrapMode: Text.Wrap; maximumLineCount: 8 }
      T { Layout.fillWidth: true; text: win.flow?.actionId ?? ""; color: Theme.dim; size: -2 }

      Flow {
        visible: (win.flow?.identities.length ?? 0) > 1
        Layout.fillWidth: true
        spacing: 6
        Repeater {
          model: win.flow?.identities ?? []
          Button {
            required property var modelData
            text: modelData.string
            accent: modelData === win.flow?.selectedIdentity
            onClicked: { win.flow.selectedIdentity = modelData; input.text = ""; input.forceActiveFocus() }
          }
        }
      }

      Rectangle {
        Layout.fillWidth: true
        implicitHeight: 30
        radius: Theme.radius
        color: Theme.surface
        border { width: input.activeFocus ? 1 : 0; color: Theme.accent }
        TextInput {
          id: input
          anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
          verticalAlignment: TextInput.AlignVCenter
          clip: true
          focus: true
          activeFocusOnTab: true
          // not disabled while polkit checks: that would drop the focus
          readOnly: !win.flow?.isResponseRequired
          echoMode: win.flow?.responseVisible ? TextInput.Normal : TextInput.Password
          color: Theme.fg
          font.family: Theme.font
          font.pixelSize: Theme.fontSize
          onAccepted: win.submit()
        }
        T {
          anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
          visible: input.text === ""
          text: win.flow?.isResponseRequired ? win.flow.inputPrompt.replace(/:\s*$/, "") : "Checking…"
          color: Theme.dim
        }
      }

      T {
        readonly property bool retry: !!win.flow?.failed && win.flow.isResponseRequired && !win.flow.supplementaryIsError
        Layout.fillWidth: true
        // what PAM says (a fingerprint reader, a locked account), or that the last try was wrong;
        // a blank line until then, or the popup would jump
        text: [win.flow?.supplementaryMessage, retry ? "Wrong password, try again" : ""].filter(t => t).join("\n") || " "
        color: retry || win.flow?.supplementaryIsError ? Theme.danger : Theme.fg
        wrapMode: Text.Wrap
        maximumLineCount: 4
      }

      RowLayout {
        Layout.alignment: Qt.AlignRight
        spacing: 8
        Button { text: "Cancel"; onClicked: win.flow?.cancelAuthenticationRequest() }
        Button { text: "Authenticate"; accent: true; enabled: !!win.flow?.isResponseRequired; onClicked: win.submit() }
      }
    }
  }
}
