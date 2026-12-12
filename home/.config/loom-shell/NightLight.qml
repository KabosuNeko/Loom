pragma Singleton
import QtQuick
import Quickshell

// One-shot redshift: no location or daemon, just a warmer gamma while on
Singleton {
  property bool on: false
  readonly property int temperature: 4500

  onOnChanged: Quickshell.execDetached(on ? ["redshift", "-P", "-O", String(temperature)] : ["redshift", "-x"])
}
