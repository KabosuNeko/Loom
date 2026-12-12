pragma Singleton
import QtQuick
import Quickshell

// Which panel is open; the bar, the IPC and the panels all go through here
Singleton {
  property bool ccOpen: false
  property string ccPage: "home"

  function toggle(page) {
    if (ccOpen && (page === undefined || page === ccPage)) { ccOpen = false; return }
    if (page !== undefined) ccPage = page
    ccOpen = true
  }
}
