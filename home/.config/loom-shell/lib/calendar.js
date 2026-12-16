// ISO week number and the Vietnamese lunar date, both from a plain Date

function week(date) {
  // the week belongs to the year its Thursday is in
  const thu = new Date(date.getFullYear(), date.getMonth(), date.getDate() + 3 - (date.getDay() + 6) % 7)
  const jan1 = new Date(thu.getFullYear(), 0, 1)
  return 1 + Math.floor(Math.round((thu - jan1) / 86400000) / 7)
}

// Ho Ngoc Duc's algorithm (https://www.informatik.uni-leipzig.de/~duc/amlich/), Meeus' series in it.
// Days are Julian day numbers at UTC+7: China counts at UTC+8, so a few months start a day apart
const ZONE = 7 / 24, MONTH = 29.530588853
const sin = degrees => Math.sin(degrees * Math.PI / 180)

function dayNumber(date) { return Math.floor(Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()) / 86400000) + 2440588 }

// the day of the k-th new moon since 1900
function newMoon(k) {
  const t = k / 1236.85, t2 = t * t, t3 = t2 * t
  const m = 359.2242 + 29.10535608 * k - 0.0000333 * t2 - 0.00000347 * t3
  const p = 306.0253 + 385.81691806 * k + 0.0107306 * t2 + 0.00001236 * t3
  const f = 21.2964 + 390.67050646 * k - 0.0016528 * t2 - 0.00000239 * t3
  const mean = 2415020.75933 + 29.53058868 * k + 0.0001178 * t2 - 0.000000155 * t3 + 0.00033 * sin(166.56 + 132.87 * t - 0.009173 * t2)
  const shift = (0.1734 - 0.000393 * t) * sin(m) + 0.0021 * sin(2 * m) - 0.4068 * sin(p) + 0.0161 * sin(2 * p) - 0.0004 * sin(3 * p)
    + 0.0104 * sin(2 * f) - 0.0051 * sin(m + p) - 0.0074 * sin(m - p) + 0.0004 * sin(2 * f + m) - 0.0004 * sin(2 * f - m)
    - 0.0006 * sin(2 * f + p) + 0.0010 * sin(2 * f - p) + 0.0005 * sin(2 * p + m)
  const deltaT = -0.000278 + 0.000265 * t + 0.000262 * t2
  return Math.floor(mean + shift - deltaT + 0.5 + ZONE)
}

// which twelfth of its yearly path the sun is in as the day starts, 0 from the March equinox
function sunSector(day) {
  const t = (day - 0.5 - ZONE - 2451545) / 36525, t2 = t * t
  const m = 357.5291 + 35999.0503 * t - 0.0001559 * t2 - 0.00000048 * t * t2
  const l = 280.46645 + 36000.76983 * t + 0.0003032 * t2 + (1.9146 - 0.004817 * t - 0.000014 * t2) * sin(m)
    + (0.019993 - 0.000101 * t) * sin(2 * m) + 0.00029 * sin(3 * m)
  return Math.floor((l % 360 + 360) % 360 / 30)
}

// the first day of the 11th lunar month, the one that holds the winter solstice
function month11(year) {
  const k = Math.floor((dayNumber(new Date(year, 11, 31)) - 2415021) / MONTH)
  return sunSector(newMoon(k)) >= 9 ? newMoon(k - 1) : newMoon(k)
}

// the leap month, counted from the 11th: the first one in which the sun stays in its sector
function leapOffset(start) {
  const k = Math.floor((start - 2415021.076998695) / MONTH + 0.5)
  let i = 1
  while (i < 14 && sunSector(newMoon(k + i)) !== sunSector(newMoon(k + i + 1))) i++
  return i
}

function lunar(date) {
  const day = dayNumber(date), year = date.getFullYear()
  const k = Math.floor((day - 2415021.076998695) / MONTH)
  const start = newMoon(k + 1) > day ? newMoon(k) : newMoon(k + 1)
  const after = month11(year) < start
  const from = after ? month11(year) : month11(year - 1), to = after ? month11(year + 1) : month11(year)
  const n = Math.floor((start - from) / 29)
  const leapAt = to - from > 365 ? leapOffset(from) : 99
  return { day: day - start + 1, month: (n - (n >= leapAt ? 1 : 0) + 10) % 12 + 1, leap: n === leapAt }
}
