import QtQuick
import QtQuick.Layouts
import qs.services

// One settings row: a label (and a dim hint under it) on the left, the control on the right
RowLayout {
  id: root

  property string label
  property string hint
  default property alias control: slot.data

  Layout.fillWidth: true
  spacing: 12

  ColumnLayout {
    Layout.fillWidth: true
    spacing: 1
    T { Layout.fillWidth: true; text: root.label }
    T { Layout.fillWidth: true; visible: root.hint !== ""; text: root.hint; color: Theme.dim; size: -2; wrapMode: Text.Wrap; elide: Text.ElideNone }
  }

  Item {
    id: slot
    implicitWidth: Math.max(childrenRect.width, 1)
    implicitHeight: Math.max(childrenRect.height, 24)
  }
}
