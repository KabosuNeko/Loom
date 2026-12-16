// Open-Meteo's WMO weather code -> { icon, text, rain }; codes between two listed ones read as the lower
function wmo(code) {
  const kinds = [[0, "󰖙", "Clear"], [2, "󰖕", "Partly cloudy"], [3, "󰖐", "Overcast"], [45, "󰖑", "Fog"],
                 [51, "󰖗", "Drizzle", true], [61, "󰖗", "Rain", true], [71, "󰖘", "Snow"], [80, "󰖗", "Showers", true],
                 [85, "󰖘", "Snow showers"], [95, "󰖓", "Thunderstorm", true]]
  const k = kinds.filter(k => k[0] <= code).pop()
  return { icon: k[1], text: k[2], rain: k[3] === true }
}

function compass(degrees) { return ["N", "NE", "E", "SE", "S", "SW", "W", "NW"][Math.round(degrees / 45) % 8] }

// `count` rows of Open-Meteo's hourly lists, `step` hours apart, from the first hour after `now`.
// Times are the place's own "YYYY-MM-DDTHH:MM", which sort as text: no Date, whose zone is this computer's
function nextHours(hourly, now, step, count) {
  const first = hourly.time.findIndex(t => t > now)
  const out = []
  for (let i = first; first >= 0 && i < hourly.time.length && out.length < count; i += step)
    out.push({ time: hourly.time[i].slice(11), code: hourly.weather_code[i], temp: hourly.temperature_2m[i] })
  return out
}
