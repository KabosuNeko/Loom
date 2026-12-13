pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// redshift following the sun at the weather location, or between set hours, or always; on from login.
// Following the sun, it waits for wttr.in's place (a fixed warm gamma meanwhile flashed on every shell reload by day),
// and takes the fixed gamma only if no place comes
Singleton {
  id: root

  readonly property bool on: Settings.s.nightLight
  readonly property int temperature: Settings.s.nightTemperature
  readonly property var schedule: [Settings.s.nightSchedule, Settings.s.nightStart, Settings.s.nightEnd]
  function toggle() { Settings.s.nightLight = !Settings.s.nightLight }

  function apply() {
    proc.running = false
    if (!on) {
      Quickshell.execDetached(["redshift", "-x"])
      return
    }
    const s = Settings.s
    if (s.nightSchedule === "sun" && Weather.latlon === "" && !noPlace.fired) { noPlace.restart(); return }
    // one night light only: a redshift left behind by a killed shell would fight this one
    if (s.nightSchedule === "hours")
      // set hours need a config file: redshift takes dawn-time and dusk-time nowhere else
      proc.command = ["sh", "-c", 'f="$HOME/.local/state/loom-shell/redshift.conf"; mkdir -p "${f%/*}"; '
        + 'printf "[redshift]\\ntemp-day=6500\\ntemp-night=%s\\ndawn-time=%s\\ndusk-time=%s\\n" "$1" "$2" "$3" > "$f"; '
        + 'pkill -x redshift; exec redshift -P -c "$f"', "sh", String(temperature), s.nightEnd, s.nightStart]
    else
      proc.command = ["sh", "-c", 'pkill -x redshift; exec redshift -P "$@"', "sh"].concat(s.nightSchedule === "sun" && Weather.latlon !== ""
        ? ["-l", Weather.latlon, "-t", "6500:" + temperature]
        : ["-O", String(temperature)])
    proc.running = true
  }

  onOnChanged: apply()
  onTemperatureChanged: if (on) apply()
  onScheduleChanged: if (on) apply()
  Component.onCompleted: apply()

  Connections {
    target: Weather
    function onLatlonChanged() { if (root.on && Settings.s.nightSchedule === "sun") root.apply() }
  }

  Process { id: proc }
  Timer { id: noPlace; property bool fired: false; interval: 30000; onTriggered: { fired = true; if (root.on) root.apply() } }
}
