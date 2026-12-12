import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

// The player on the left, cava's levels on the right as a wave mirrored both ways
RowLayout {
  id: page
  readonly property var p: Media.player
  spacing: 10

  ColumnLayout {
    Layout.fillWidth: true
    Layout.alignment: Qt.AlignTop
    spacing: 10

    T { visible: p === null; text: "Nothing playing"; color: Theme.dim }

    RowLayout {
      visible: p !== null
      spacing: 14

      Rectangle {
        implicitWidth: 120; implicitHeight: 120; radius: Theme.radius
        color: Theme.card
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
          color: modelData === Media.player ? Theme.accent : Theme.card
          T { id: label; anchors.centerIn: parent; text: parent.modelData.identity; size: -1; color: parent.modelData === Media.player ? Theme.bg : Theme.fg }
          Press { onActivated: Media.chosen = parent.modelData }
        }
      }
    }

  }

  Rectangle {
    visible: page.p !== null && !Settings.s.reduceMotion
    Layout.fillHeight: true
    implicitWidth: 96
    // the control center sizes itself from implicit heights: room for every row at its smallest spacing
    implicitHeight: 24 * 3 + 23 * 3 + 20
    radius: Theme.radius
    color: Theme.card

    // 24 thin rows: cava's 12 bands from the middle outwards, low notes in the middle; flat while paused
    Column {
      anchors.centerIn: parent
      spacing: Math.max(3, (parent.height - 20 - 24 * 3) / 23)
      Repeater {
        model: 24
        Rectangle {
          required property int index
          readonly property var levels: Cava.levels
          readonly property real v: levels.length === 12 ? levels[index < 12 ? 11 - index : index - 12] / 100 : 0
          anchors.horizontalCenter: parent.horizontalCenter
          // a gentle curve lifts quiet passages without flattening loud ones
          width: 2 + Math.pow(v, 0.7) * 82
          height: 3
          radius: 1.5
          color: Theme.accent
          opacity: 0.45 + v * 0.55
          Behavior on width { NumberAnimation { duration: 60 } }
        }
      }
    }
  }
}
