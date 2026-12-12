pragma Singleton
import QtQuick
import Quickshell

// wttr.in for one place (or where the IP says), refreshed every Settings.s.weatherMinutes
Singleton {
  id: root

  readonly property string location: Settings.s.weatherLocation
  onLocationChanged: refresh()
  property var current: null
  property var days: []
  // "lat:lon" of the place wttr.in resolved, for the night light
  property string latlon: ""
  property string error: ""

  // a wttr.in temperature (key "temp_", "FeelsLike", "mintemp", "maxtemp") in the chosen unit
  function deg(o, key) { return o ? o[key + (Settings.s.weatherUnit === "F" ? "F" : "C")] + "°" : "" }

  function icon(code) {
    const c = Number(code)
    if (c === 113) return "󰖙"
    if (c === 116) return "󰖕"
    if (c === 119 || c === 122) return "󰖐"
    if ([143, 248, 260].includes(c)) return "󰖑"
    if ([200, 386, 389, 392, 395].includes(c)) return "󰖓"
    if ([179, 227, 230, 323, 326, 329, 332, 335, 338, 368, 371].includes(c)) return "󰖘"
    return "󰖗"
  }

  function refresh() {
    const req = new XMLHttpRequest()
    req.onreadystatechange = () => {
      if (req.readyState !== XMLHttpRequest.DONE) return
      try {
        const j = JSON.parse(req.responseText)
        root.current = j.current_condition[0]
        root.days = j.weather
        root.latlon = j.nearest_area[0].latitude + ":" + j.nearest_area[0].longitude
        root.error = ""
      } catch (e) {
        root.error = "weather unavailable (" + (req.status || "offline") + ")"
      }
    }
    req.open("GET", "https://wttr.in/" + encodeURIComponent(location) + "?format=j1")
    req.send()
  }

  Timer { running: true; repeat: true; triggeredOnStart: true; interval: Math.max(10, Settings.s.weatherMinutes) * 60000; onTriggered: root.refresh() }
}
