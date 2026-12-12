import QtQuick
import QtQuick.Layouts

ColumnLayout {
  readonly property var p: Media.player
  spacing: 10

  T { visible: p === null; text: "Nothing playing"; color: Theme.dim }

  RowLayout {
    visible: p !== null
    spacing: 14

    Rectangle {
      implicitWidth: 120; implicitHeight: 120; radius: Theme.radius
      color: Theme.surface
      clip: true
      T { anchors.centerIn: parent; text: "󰝚"; size: 24; color: Theme.dim }
      Image { anchors.fill: parent; source: p?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop; asynchronous: true }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 4
      T { Layout.fillWidth: true; text: p?.trackTitle ?? ""; size: 2; font.bold: true; wrapMode: Text.Wrap; maximumLineCount: 2 }
      T { Layout.fillWidth: true; text: p?.trackArtist ?? ""; color: Theme.dim }
      T { Layout.fillWidth: true; text: p?.trackAlbum ?? ""; color: Theme.dim; size: -1 }
      T { Layout.fillWidth: true; text: p?.identity ?? ""; color: Theme.dim; size: -2 }
    }
  }

  RowLayout {
    visible: p !== null && p.lengthSupported && p.length > 0
    Layout.fillWidth: true
    spacing: 8
    T { text: Media.fmt(p?.position ?? 0); size: -1; color: Theme.dim }
    Slider {
      Layout.fillWidth: true
      value: p?.position ?? 0
      max: Math.max(1, p?.length ?? 1)
      onMoved: v => { if (p.canSeek) p.position = v }
    }
    T { text: Media.fmt(p?.length ?? 0); size: -1; color: Theme.dim }
  }

  Row {
    visible: p !== null
    Layout.alignment: Qt.AlignHCenter
    spacing: 10
    IconButton { size: 36; icon: "󰒮"; onClicked: p.previous() }
    IconButton { size: 36; icon: p?.isPlaying ? "󰏤" : "󰐊"; active: true; onClicked: p.togglePlaying() }
    IconButton { size: 36; icon: "󰒭"; onClicked: p.next() }
  }

  // more than one player: pick which one the shell follows
  Flow {
    visible: Media.players.length > 1
    Layout.fillWidth: true
    spacing: 6
    Repeater {
      model: Media.players
      Rectangle {
        required property var modelData
        implicitWidth: label.implicitWidth + 16
        implicitHeight: 22
        radius: Theme.radius
        color: modelData === Media.player ? Theme.accent : Theme.surface
        T { id: label; anchors.centerIn: parent; text: parent.modelData.identity; size: -1; color: parent.modelData === Media.player ? Theme.bg : Theme.fg }
        TapHandler { onTapped: Media.chosen = parent.modelData }
      }
    }
  }

  Item { Layout.fillHeight: true }
}
