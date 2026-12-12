pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// redshift following the sun at the weather location (on at login, as old Loom's `redshift &`);
// a fixed warm gamma until wttr.in has answered
Singleton {
  id: root

  readonly property bool on: Settings.s.nightLight
  readonly property int temperature: Settings.s.nightTemperature
  function toggle() { Settings.s.nightLight = !Settings.s.nightLight }

  function apply() {
    proc.running = false
    if (!on) {
      Quickshell.execDetached(["redshift", "-x"])
      return
    }
    // one night light only: a redshift left behind by a killed shell would fight this one
    proc.command = ["sh", "-c", 'pkill -x redshift; exec redshift -P "$@"', "sh"].concat(Weather.latlon !== ""
      ? ["-l", Weather.latlon, "-t", "6500:" + temperature]
      : ["-O", String(temperature)])
    proc.running = true
  }

  onOnChanged: apply()
  onTemperatureChanged: if (on) apply()
  Component.onCompleted: apply()

  Connections {
    target: Weather
    function onLatlonChanged() { if (root.on) root.apply() }
  }

  Process { id: proc }
}
