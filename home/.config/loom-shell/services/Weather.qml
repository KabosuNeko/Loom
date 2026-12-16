pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../lib/weather.js" as Wmo

// Open-Meteo's weather for the city in Settings, else the one this computer's timezone is named after
Singleton {
  id: root

  property string zoneCity: ""
  readonly property string city: Settings.s.weatherLocation || zoneCity
  // the city last found: its name and "lat:lon" (the night light follows it)
  property string found: ""
  property string place: ""
  property string latlon: ""
  // Open-Meteo's answer as it comes; kept when a later refresh fails
  property var forecast: null
  readonly property var current: forecast?.current ?? null
  readonly property var kind: current ? Wmo.wmo(current.weather_code) : null
  property string error: ""
  property bool offline: false

  onCityChanged: refresh()

  // Open-Meteo answers in Celsius
  function temp(c) { return Math.round(Settings.s.weatherUnit === "F" ? c * 9 / 5 + 32 : c) + "°" }

  function get(url, done) {
    const req = new XMLHttpRequest()
    req.onreadystatechange = () => {
      if (req.readyState !== XMLHttpRequest.DONE) return
      root.offline = req.status !== 200
      if (!root.offline) done(JSON.parse(req.responseText))
      else root.error = "Weather unavailable (" + (req.status || "offline") + ")"
    }
    req.open("GET", url)
    req.send()
  }

  function refresh() {
    const wanted = city
    if (wanted === "") { error = "No city set (Settings > Bar)"; return }
    if (wanted === found) { fetchForecast(); return }
    get("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + encodeURIComponent(wanted), j => {
      if (wanted !== city) return
      const r = j.results?.[0]
      if (!r) { error = "No city named " + wanted; return }
      found = wanted
      place = [r.name, r.country].filter(Boolean).join(", ")
      latlon = r.latitude + ":" + r.longitude
      fetchForecast()
    })
  }

  function fetchForecast() {
    const at = latlon, [lat, lon] = at.split(":")
    get("https://api.open-meteo.com/v1/forecast?latitude=" + lat + "&longitude=" + lon + "&timezone=auto&forecast_days=6"
      + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m,wind_direction_10m,uv_index"
      + "&hourly=temperature_2m,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset", j => {
      if (at !== latlon) return
      forecast = j
      error = ""
    })
  }

  // ".../zoneinfo/Asia/Ho_Chi_Minh" -> "Ho Chi Minh"; UTC and the like name no city
  Process {
    running: true
    command: ["readlink", "/etc/localtime"]
    stdout: StdioCollector {
      onStreamFinished: {
        const zone = text.trim().split("/zoneinfo/")[1] ?? ""
        if (zone.includes("/") && !zone.startsWith("Etc/")) root.zoneCity = zone.split("/").pop().replace(/_/g, " ")
      }
    }
  }

  // sooner after a failure: the network is often not up yet at login
  Timer {
    running: true
    repeat: true
    interval: (root.offline ? 1 : Math.max(10, Settings.s.weatherMinutes)) * 60000
    onTriggered: root.refresh()
  }
  Component.onCompleted: refresh()
}
