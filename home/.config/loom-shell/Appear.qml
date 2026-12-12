import QtQuick

// A panel's entrance: fades in while sliding `from` px into place (down from the bar by default); instant under reduce motion.
// shortcut: entrance only, closing is instant because the LazyLoader unloads the window; delay the unload to animate it out.
Translate {
  id: root
  required property Item target
  property real from: -8

  Component.onCompleted: if (!Settings.s.reduceMotion) anim.start()

  property ParallelAnimation anim: ParallelAnimation {
    NumberAnimation { target: root; property: "y"; from: root.from; to: 0; duration: 140; easing.type: Easing.OutCubic }
    NumberAnimation { target: root.target; property: "opacity"; from: 0; to: 1; duration: 140 }
  }
}
