import QtQuick

// A panel's entrance and exit: fades while sliding `from` px (down from the bar by default); instant under reduce motion.
// `shown` follows the panel's open flag; PanelLoader keeps the window loaded until the exit has played.
Translate {
  id: root
  required property Item target
  property real from: -8
  property bool shown: true

  Component.onCompleted: if (!Settings.s.reduceMotion) enter.start()
  onShownChanged: {
    if (Settings.s.reduceMotion) return
    enter.stop(); leave.stop()
    ;(shown ? enter : leave).start()
  }

  property ParallelAnimation enter: ParallelAnimation {
    NumberAnimation { target: root; property: "y"; from: root.from; to: 0; duration: 140; easing.type: Easing.OutCubic }
    NumberAnimation { target: root.target; property: "opacity"; from: 0; to: 1; duration: 140 }
  }
  property ParallelAnimation leave: ParallelAnimation {
    NumberAnimation { target: root; property: "y"; to: root.from; duration: 120; easing.type: Easing.InCubic }
    NumberAnimation { target: root.target; property: "opacity"; to: 0; duration: 120 }
  }
}
