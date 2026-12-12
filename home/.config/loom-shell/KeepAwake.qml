pragma Singleton
import QtQuick
import Quickshell

// No screen blanking and no xss-lock lock while on; off puts the power settings back
Singleton {
  property bool on: false

  onOnChanged: on ? Quickshell.execDetached(["xset", "s", "off", "-dpms"]) : Session.applyPower()
}
