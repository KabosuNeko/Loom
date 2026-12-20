pragma Singleton
import QtQuick
import Quickshell

// redshift following the sun at the weather's city, or between set hours, or always; on from login.
// Following the sun, it waits for the city: warm gamma before that would flash by day. With no city after 30 s it
// stays warm. redshift runs detached: it outlives a shell reload
Singleton {
  id: root

  readonly property bool on: Settings.s.nightLight
  readonly property int temperature: Settings.s.nightTemperature
  readonly property var schedule: [Settings.s.nightSchedule, Settings.s.nightStart, Settings.s.nightEnd]
  function toggle() { Settings.s.nightLight = !Settings.s.nightLight }

  function apply() {
    // the old redshift is killed, not stopped: stopped, it fades back to neutral for seconds while the new one fades in
    if (!on) {
      Quickshell.execDetached(["sh", "-c", "pkill -KILL -x redshift; redshift -x"])
      return
    }
    const s = Settings.s
    if (s.nightSchedule === "sun" && Weather.latlon === "" && !noPlace.fired) { noPlace.restart(); return }
    let cmd
    if (s.nightSchedule === "hours")
      // set hours need a config file: redshift takes dawn-time and dusk-time nowhere else
      cmd = ["sh", "-c", 'f="$HOME/.local/state/loom-shell/redshift.conf"; mkdir -p "${f%/*}"; '
        + 'printf "[redshift]\\ntemp-day=6500\\ntemp-night=%s\\ndawn-time=%s\\ndusk-time=%s\\n" "$1" "$2" "$3" > "$f"; '
        + 'pkill -KILL -x redshift; exec redshift -P -r -c "$f"', "sh", String(temperature), s.nightEnd, s.nightStart]
    else
      cmd = ["sh", "-c", 'pkill -KILL -x redshift; exec redshift -P -r "$@"', "sh"].concat(s.nightSchedule === "sun" && Weather.latlon !== ""
        ? ["-l", Weather.latlon, "-t", "6500:" + temperature]
        : ["-O", String(temperature)])
    Quickshell.execDetached(cmd)
  }

  onOnChanged: apply()
  onTemperatureChanged: if (on) apply()
  onScheduleChanged: if (on) apply()
  Component.onCompleted: apply()

  Connections {
    target: root.on && Settings.s.nightSchedule === "sun" ? Weather : null
    function onLatlonChanged() { if (root.on && Settings.s.nightSchedule === "sun") root.apply() }
  }

  Timer { id: noPlace; property bool fired: false; interval: 30000; onTriggered: { fired = true; if (root.on) root.apply() } }
}
