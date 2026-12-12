import QtQuick
import Quickshell
import qs.services

// A LazyLoader that keeps its panel loaded a moment after `open` drops, so the panel's Appear can play its exit
LazyLoader {
  id: root
  required property bool open
  property bool keep: false

  active: keep
  Component.onCompleted: keep = open
  onOpenChanged: {
    if (open) { linger.stop(); keep = true }
    else if (Settings.s.reduceMotion) keep = false
    else linger.restart()
  }

  property Timer linger: Timer { interval: 140; onTriggered: root.keep = false }
}
