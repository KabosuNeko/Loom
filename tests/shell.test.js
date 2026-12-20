// node tests/shell.test.js: the shell's pure JS (lib/), its pages and IPC, the root scripts in SetPower.qml
const fs = require("fs"), assert = require("assert")
const src = f => fs.readFileSync(__dirname + "/../home/.config/loom-shell/" + f, "utf8")
const lib = f => src("lib/" + f)
const Qt = { Key_Up: 1, Key_Down: 2, Key_Left: 3, Key_Right: 4, Key_Tab: 5, Key_Backtab: 6, Key_Return: 7, Key_Enter: 8,
             Key_Escape: 9, Key_Space: 10, ShiftModifier: 0x02000000 }
eval(lib("palette.js") + lib("xrandr.js") + lib("mimeapps.js") + lib("rank.js") + lib("nav.js") + lib("nmcli.js") + lib("calc.js") + lib("link.js") + lib("weather.js") + lib("calendar.js") + lib("notify.js"))

// pywal16's output for a dark, muted wallpaper
const wal = ["#161009", "#4F5532", "#3D4944", "#495651", "#55676A", "#616960", "#6A7B86", "#c4c3c1",
             "#6c6359", "#4F5532", "#3D4944", "#495651", "#55676A", "#616960", "#6A7B86", "#c4c3c1"]
const p = palette(wal)
assert.strictEqual(p.length, 16)
assert(p.every(c => /^#[0-9a-f]{6}$/.test(c)))
const lum = h => { const c = rgb(h); return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b }
for (const i of [0, 7, 8, 15]) assert.strictEqual(p[i], wal[i].toLowerCase(), "background, foreground and dim kept")
for (let i = 1; i <= 14; i++) if (i !== 7 && i !== 8) assert(lum(p[i]) > lum(p[0]) + 0.3, "accent " + i + " readable on bg")
for (let i = 1; i <= 6; i++) assert(Math.abs(toHsl(rgb(p[i])).h - toHsl(rgb(wal[i])).h) < 0.02, "hue kept")
assert.deepStrictEqual(palette([]), [])
assert.deepStrictEqual(palette(wal.slice(1)), [])
assert.deepStrictEqual(palette(wal.map(() => "red")), [])
for (const [name, t] of Object.entries(themes)) {
  assert.strictEqual(t.colors.length, 16, name)
  assert.ok(t.colors.concat([t.accent]).every(c => /^#[0-9a-f]{6}$/.test(c)), name)
}
console.log("palette.js: ok")

assert.deepStrictEqual(nmFields("Cafe\\: 5G:1234-ab:802-11-wireless:yes"), ["Cafe: 5G", "1234-ab", "802-11-wireless", "yes"])
assert.deepStrictEqual(nmFields("back\\\\slash::"), ["back\\slash", "", ""])
const devs = nmDevices("GENERAL.DEVICE:wlan0\nGENERAL.CONNECTION:Home\nIP4.ADDRESS[1]:192.168.1.5/24\nIP4.DNS[1]:1.1.1.1\nIP4.DNS[2]:8.8.8.8\n"
  + "IP6.ADDRESS[1]:fe80\\:\\:1/64\n\nGENERAL.DEVICE:lo\nGENERAL.CONNECTION:--\n")
assert.strictEqual(devs.length, 2)
assert.strictEqual(devs[0]["IP4.DNS"], "1.1.1.1, 8.8.8.8")
assert.strictEqual(devs[0]["IP6.ADDRESS"], "fe80::1/64")
assert.strictEqual(devs[1]["GENERAL.CONNECTION"], undefined)
assert.deepStrictEqual(nmKeys("ipv4.method:manual\nipv4.dns[1]:1.1.1.1\nipv4.dns[2]:9.9.9.9\nipv4.gateway:--"),
  { "ipv4.method": "manual", "ipv4.dns": "1.1.1.1, 9.9.9.9" })
assert(ipv4("192.168.1.5") && !ipv4("256.1.1.1") && !ipv4("1.2.3") && !ipv4("1.2.3.4; rm"))
assert(cidr("10.0.0.2/24") && !cidr("10.0.0.2") && !cidr("10.0.0.2/33") && !cidr("10.0.0.2/24/1"))
assert.deepStrictEqual(dnsList(" 1.1.1.1, 8.8.8.8 "), ["1.1.1.1", "8.8.8.8"])
assert.strictEqual(dnsList("1.1.1.1 dns.google"), null)
assert.strictEqual(dnsList("  "), null)
assert.strictEqual(wifiQr("Cafe; 5G", 'p:a"ss'), 'WIFI:T:WPA;S:Cafe\\; 5G;P:p\\:a\\"ss;;')
assert.strictEqual(wifiQr("Open", ""), "WIFI:T:nopass;S:Open;;")
console.log("nmcli.js: ok")

assert.strictEqual(calc("2+3*4"), 14)
assert.strictEqual(calc("(2+3)*4"), 20)
assert.strictEqual(calc("2^3^2"), 512)
assert.strictEqual(calc("-2^2"), -4)
assert.strictEqual(calc("10 % 4 - -1"), 3)
assert.strictEqual(show(calc("0.1+0.2")), "0.3")
assert.strictEqual(calc("1/0"), null)
assert.strictEqual(calc("2+"), null)
assert.strictEqual(calc("(1"), null)
assert.strictEqual(calc("alert(1)"), null)
assert(looksLikeMath("12 * 7") && looksLikeMath("(1+2)/3") && !looksLikeMath("42") && !looksLikeMath("firefox") && !looksLikeMath("x1+1"))
console.log("calc.js: ok")

assert.strictEqual(link("https://youtu.be/x?t=1"), "https://youtu.be/x?t=1")
assert.strictEqual(link("  github.com/KabosuNeko/Loom "), "https://github.com/KabosuNeko/Loom")
assert.strictEqual(link("magnet:?xt=urn:btih:abc"), "magnet:?xt=urn:btih:abc")
assert.strictEqual(link("localhost:3000"), "")
assert.strictEqual(link("firefox"), "")
assert.strictEqual(link("how to exit vim"), "")
assert.strictEqual(link("1.5"), "")
console.log("link.js: ok")

assert.deepStrictEqual([0, 1, 3, 48, 53, 67, 82, 86, 99].map(c => wmo(c).text),
  ["Clear", "Clear", "Overcast", "Fog", "Drizzle", "Rain", "Showers", "Snow showers", "Thunderstorm"])
const hours = { time: ["2026-12-16T22:00", "2026-12-16T23:00", "2026-12-17T00:00", "2026-12-17T01:00"],
                weather_code: [0, 1, 2, 3], temperature_2m: [10, 11, 12, 13] }
assert.deepStrictEqual(nextHours(hours, "2026-12-16T22:15", 2, 6),
  [{ time: "23:00", code: 1, temp: 11 }, { time: "01:00", code: 3, temp: 13 }])
assert.deepStrictEqual(nextHours(hours, "2026-12-17T01:00", 1, 6), [])
assert.deepStrictEqual([0, 44, 200, 350].map(compass), ["N", "NE", "S", "N"])
console.log("weather.js: ok")

const lunarOf = (y, m, d) => { const l = lunar(new Date(y, m - 1, d)); return l.day + "/" + l.month + (l.leap ? " leap" : "") }
for (const [y, m, d] of [[2024, 2, 10], [2025, 1, 29], [2026, 2, 17], [2027, 2, 6]]) assert.strictEqual(lunarOf(y, m, d), "1/1", "Tet " + y)
for (const [y, m, d] of [[1985, 1, 21], [2007, 2, 17]]) assert.strictEqual(lunarOf(y, m, d), "1/1", "Tet " + y + ", not on China's day")
assert.strictEqual(lunarOf(2025, 7, 25), "1/6 leap")
assert.strictEqual(lunarOf(2025, 8, 23), "1/7")
assert.deepStrictEqual([[2026, 12, 16], [2021, 1, 3], [2024, 12, 30]].map(([y, m, d]) => week(new Date(y, m - 1, d))), [51, 53, 1])
console.log("calendar.js: ok")

const note = (id, summary) => ({ id, appName: "dwm", summary, body: "" })
assert.deepStrictEqual(groups([note(1, "restarted"), note(2, "failed"), note(3, "restarted")]).map(g => g.all.map(n => n.id)), [[3, 1], [2]])
console.log("notify.js: ok")

const x = parseXrandr([
  "Screen 0: minimum 320 x 200, current 3840 x 1080, maximum 16384 x 16384",
  "eDP-1 connected primary 1920x1080+0+0 (normal left inverted right x axis y axis) 344mm x 193mm",
  "   1920x1080    144.00*+ 144.00    60.00  ",
  "   1680x1050    144.00  ",
  "HDMI-1 disconnected (normal left inverted right x axis y axis)",
  "DP-1 connected 1080x1920+1920+0 left (normal left inverted right x axis y axis) 600mm x 340mm",
  "   1920x1080     60.00*+  50.00  ",
  "DP-2 connected (normal left inverted right x axis y axis)",
  "   2560x1440     59.95 +",
].join("\n"))
assert.strictEqual(x.length, 4)
assert.deepStrictEqual([x[0].name, x[0].primary, x[0].enabled, x[0].mode, x[0].rate], ["eDP-1", true, true, "1920x1080", "144.00"])
assert.deepStrictEqual(x[0].modes[0].rates, ["144.00", "144.00", "60.00"])
assert.strictEqual(x[1].connected, false)
assert.deepStrictEqual([x[2].x, x[2].rotation, x[2].primary], [1920, "left", false])
assert.deepStrictEqual([x[3].enabled, x[3].mode, x[3].modes[0].rates], [false, "", ["59.95"]])
assert.deepStrictEqual(outputArgs({ name: "DP-1", enabled: false }), ["--output", "DP-1", "--off"])
assert.deepStrictEqual(outputArgs({ name: "DP-1", enabled: true, mode: "1920x1080", rate: "60.00", rotation: "normal", primary: true, place: "right-of", of: "eDP-1" }),
  ["--output", "DP-1", "--mode", "1920x1080", "--rate", "60.00", "--rotate", "normal", "--primary", "--right-of", "eDP-1"])
assert.deepStrictEqual(outputArgs({ name: "eDP-1", enabled: true, mode: "1920x1080", rate: "144.00", rotation: "left", primary: false, place: "", x: 0, y: 1080 }),
  ["--output", "eDP-1", "--mode", "1920x1080", "--rate", "144.00", "--rotate", "left", "--pos", "0x1080"])
console.log("xrandr.js: ok")

const m0 = "[Added Associations]\ntext/plain=nvim.desktop;\n\n[Default Applications]\ntext/html=old.desktop;\ninode/directory=thunar.desktop;\n"
assert.strictEqual(defaultFor(m0, "text/html"), "old.desktop")
assert.strictEqual(defaultFor(m0, "text/plain"), "", "Added Associations is not a default")
const m1 = setDefaults(m0, ["text/html", "x-scheme-handler/http"], "firefox.desktop")
assert.strictEqual(defaultFor(m1, "text/html"), "firefox.desktop")
assert.strictEqual(defaultFor(m1, "x-scheme-handler/http"), "firefox.desktop")
assert.strictEqual(defaultFor(m1, "inode/directory"), "thunar.desktop")
assert(m1.includes("[Added Associations]\ntext/plain=nvim.desktop;"))
assert.strictEqual(defaultFor(setDefaults("", ["a/b"], "x.desktop"), "a/b"), "x.desktop")
const m2 = setDefaults("[Default Applications]\na/b=y.desktop;\n\n[Other]\nk=v\n", ["a/b"], "x.desktop")
assert.strictEqual(m2, "[Default Applications]\na/b=x.desktop;\n\n[Other]\nk=v\n")
console.log("mimeapps.js: ok")

// pages and IPC that keys and buttons name must exist: controlcenter/Cc<Name>.qml / settings/Set<Name>.qml are loaded by name
const dir = __dirname + "/../home/.config/loom-shell/"
const qml = fs.readdirSync(dir, { recursive: true }).filter(f => f.endsWith(".qml")).map(f => fs.readFileSync(dir + f, "utf8")).join("\n")
const dwmConf = fs.readFileSync(__dirname + "/../Suckless/dwm/config.def.h", "utf8")
const pageIds = file => [...src(file).matchAll(/\{ id: "([a-z]+)", icon:/g)].map(m => m[1])
for (const [win, prefix] of [["ControlCenter", "controlcenter/Cc"], ["SettingsWindow", "settings/Set"]])
  for (const m of src("windows/" + win + ".qml").matchAll(/\{ id: "[a-z]+", icon: "[^"]*", name: "([^"]+)"/g))
    assert(fs.existsSync(dir + prefix + m[1].replace(/ /g, "") + ".qml"), "no file for the page " + m[1])
for (const f of fs.readdirSync(dir + "settings"))
  assert(src("windows/SettingsWindow.qml").includes(`name: "${f.slice(3, -4)}"`), "no way to open settings/" + f)
const ccPages = pageIds("windows/ControlCenter.qml"), setPages = pageIds("windows/SettingsWindow.qml")
const used = re => [...(qml + dwmConf).matchAll(re)].map(m => m[1])
for (const id of used(/(?:Panels\.toggle\("|ccPage = "|LOOM\("cc", "open )([a-z]+)/g)) assert(ccPages.includes(id), "no control center page " + id)
for (const id of used(/(?:Panels\.openSettings\("|LOOM\("settings", "open )([a-z]+)/g)) assert(setPages.includes(id), "no settings page " + id)
const ipc = {}
for (const m of src("shell.qml").matchAll(/target: "(\w+)"([\s\S]*?)\n  \}/g)) ipc[m[1]] = [...m[2].matchAll(/function (\w+)\(/g)].map(f => f[1])
for (const m of dwmConf.matchAll(/LOOM\("(\w+)", "(\w+)/g)) assert((ipc[m[1]] ?? []).includes(m[2]), "no IPC " + m[1] + " " + m[2])
console.log("pages and IPC: ok")

const apps = [{ name: "Brave Origin", key: "brave" }, { name: "Firefox", key: "firefox", sub: "Web browser" }, { name: "Files", key: "files" }, { name: "kitty", key: "kitty" }]
assert.strictEqual(fuzzy("ff", "Firefox") > 0, true)
assert.strictEqual(fuzzy("xz", "Firefox"), -1)
assert.ok(fuzzy("fi", "Files") > fuzzy("fi", "Firefox") - 1, "runs score")
assert.deepStrictEqual(rank(apps, "ff", {}).map(a => a.name), ["Firefox"])
assert.deepStrictEqual(rank(apps, "", {}).map(a => a.name), ["Brave Origin", "Firefox", "Files", "kitty"], "empty query keeps order")
assert.deepStrictEqual(rank(apps, "", { kitty: 5 })[0].name, "kitty", "most used first")
assert.deepStrictEqual(rank(apps, "browser", {}).map(a => a.name), ["Firefox"], "description matches")
assert.deepStrictEqual(rank(apps, "fi", { files: 3 })[0].name, "Files")
assert.deepStrictEqual(rank(apps, "fire fox", {}).map(a => a.name), ["Firefox"], "spaces only part words")
assert.deepStrictEqual(rank([{ name: "Thunar", keywords: "file manager folder" }, { name: "kitty" }], "file manager", {}).map(a => a.name), ["Thunar"], "keywords match")
const day = 24 * 3600, now = 1000 * day
assert.ok(Math.abs(weight([8, now - 4 * day], now) - 4) < 1e-9, "half after 4 days")
assert.deepStrictEqual(touch([8, now - 4 * day], now), [5, now])
assert.strictEqual(weight(undefined, now), 0)
assert.strictEqual(rank(apps, "", { kitty: [20, now - 40 * day], files: [2, now] }, now)[0].name, "Files", "lately used beats long ago")
console.log("rank.js: ok")

{
  // a focus chain: panel, page loader, two controls; activeFocus follows forceActiveFocus
  let focus = null
  const item = name => ({ name, get activeFocus() { return focus === this }, forceActiveFocus() { focus = this } })
  const panel = item("panel"), page = item("page"), a = item("a"), b = item("b")
  page.nextItemInFocusChain = () => a
  // two controls: either way from one is the other
  a.nextItemInFocusChain = () => b
  b.nextItemInFocusChain = () => a
  let stepped = 0, closed = false
  const press = (k, mods = 0) => key(k, mods, panel, page, focus, d => stepped += d, () => closed = true)
  focus = panel
  assert(press(Qt.Key_Down) && stepped === 1 && focus === panel, "Down on the pages steps")
  assert(press(Qt.Key_Right) && focus === a, "Right goes into the page")
  assert(press(Qt.Key_Down) && focus === b && stepped === 1, "Down inside walks, the page stays")
  assert(press(Qt.Key_Tab, Qt.ShiftModifier) && focus === a, "Shift+Tab walks back")
  assert(!press(Qt.Key_Space), "keys a control uses are left to it")
  assert(press(Qt.Key_Left) && focus === panel, "Left comes back to the pages")
  press(Qt.Key_Return); assert(press(Qt.Key_Escape) && focus === panel && !closed, "Esc inside comes back")
  assert(press(Qt.Key_Escape) && closed, "Esc on the pages closes")
}
console.log("nav.js: ok")

// the scripts Settings > Power runs as root, against a fake /etc and /sys
{
  const { execFileSync } = require("child_process")
  const power = src("settings/SetPower.qml")
  const script = name => eval(power.match(new RegExp("property string " + name + ": ('[^\\n]*'(?:\\n\\s*\\+ '[^\\n]*')*)"))[1])
  const root = fs.mkdtempSync(require("os").tmpdir() + "/loom-root-")
  const fake = s => s.replaceAll("/etc/", root + "/etc/").replaceAll("/sys/", root + "/sys/").replace("systemctl reload", "true")
  const run = (name, ...args) => { try { execFileSync("sh", ["-c", fake(script(name)), "sh", ...args]); return 0 } catch (e) { return e.status } }
  const read = f => fs.readFileSync(root + f, "utf8")
  fs.mkdirSync(root + "/sys/class/power_supply/BAT0", { recursive: true })
  fs.mkdirSync(root + "/etc/udev/rules.d", { recursive: true })
  const limit = "/sys/class/power_supply/BAT0/charge_control_end_threshold", rule = "/etc/udev/rules.d/99-loom-charge-limit.rules"
  fs.writeFileSync(root + limit, "100\n")
  assert.strictEqual(run("chargeScript", "80"), 0)
  assert.strictEqual(read(limit), "80\n")
  assert.strictEqual(read(rule), 'ACTION=="add", SUBSYSTEM=="power_supply", KERNEL=="BAT[0-9]*", ATTR{charge_control_end_threshold}="80"\n')
  assert.strictEqual(run("chargeScript", "100"), 0)
  assert(!fs.existsSync(root + rule), "100 leaves no rule")
  assert.strictEqual(run("chargeScript", "80; rm -rf /"), 2, "a limit that is not a number is refused")
  assert.strictEqual(read(limit), "100\n")
  assert.strictEqual(run("logindScript", "suspend", "lock", "poweroff"), 0)
  assert.strictEqual(read("/etc/systemd/logind.conf.d/50-loom.conf"),
    "[Login]\nHandleLidSwitch=suspend\nHandleLidSwitchExternalPower=lock\nHandlePowerKey=poweroff\n")
  fs.rmSync(root, { recursive: true })
}
console.log("power scripts: ok")

// the saved display layout replays only while every output it names is connected
{
  const { execFileSync } = require("child_process")
  const session = src("services/Session.qml")
  const script = eval(session.match(/property string replayDisplay: ('[^\n]*'(?:\n\s*\+ '[^\n]*')*)/)[1])
  const bin = fs.mkdtempSync(require("os").tmpdir() + "/loom-xrandr-")
  fs.writeFileSync(bin + "/xrandr", '#!/bin/sh\nif [ "$1" = --query ]; then printf "eDP-1 connected primary 1920x1080+0+0\\nHDMI-1 disconnected\\n"; else echo "set $*"; fi\n', { mode: 0o755 })
  const run = (...args) => execFileSync("sh", ["-c", script, "sh", ...args], { env: { PATH: bin + ":/usr/bin:/bin" } }).toString()
  assert.strictEqual(run("--output", "eDP-1", "--mode", "1920x1080"), "set --output eDP-1 --mode 1920x1080\n")
  assert.strictEqual(run("--output", "HDMI-1", "--auto", "--output", "eDP-1", "--off"), "", "an unplugged output skips the layout")
  assert.strictEqual(run("--output", "eDP-1", "--rate", "144", "--output", "HDMI-1", "--off"), "set --output eDP-1 --rate 144 --output HDMI-1 --off\n",
    "an unplugged output the layout turns off is no reason to skip it")
  assert.strictEqual(run("--output", "eDP-1", "--auto", "--output", "HDMI-1"), "", "an unplugged output named last skips it too")
  fs.rmSync(bin, { recursive: true })
}
console.log("display replay: ok")

// the wallpaper palette scan is reused while the picture is unchanged
{
  const { execFileSync } = require("child_process")
  const scheme = src("services/Scheme.qml")
  const script = eval(scheme.match(/property string scanScript: ('[^\n]*'(?:\n\s*\+ '[^\n]*')*)/)[1])
  const home = fs.mkdtempSync(require("os").tmpdir() + "/loom-scan-")
  const bin = home + "/bin"
  const calls = home + "/calls", pic = home + "/pic.png"
  fs.mkdirSync(bin)
  fs.writeFileSync(pic, "x")
  fs.writeFileSync(bin + "/wal", '#!/bin/sh\nwhile [ $# -gt 0 ]; do [ "$1" = -i ] && p=$2; shift; done\n'
    + 'echo "$p" >> "$CALLS"\nmkdir -p "$PYWAL_CACHE_DIR"\nprintf \'{"wallpaper":"%s","colors":{}}\\n\' "$p" > "$PYWAL_CACHE_DIR/colors.json"\n', { mode: 0o755 })
  const run = () => execFileSync("sh", ["-c", script, "sh", pic], { env: { HOME: home, CALLS: calls, PATH: bin + ":/usr/bin:/bin" } }).toString()
  const want = JSON.stringify({ wallpaper: pic, colors: {} }) + "\n"
  const scans = () => fs.readFileSync(calls, "utf8").trim().split("\n").length
  assert.strictEqual(run(), want)
  assert.strictEqual(run(), want, "unchanged wallpaper uses the cached answer")
  assert.strictEqual(scans(), 1, "wal ran once")
  // moved over the name with an older mtime, as mv does
  fs.writeFileSync(home + "/older.png", "y")
  fs.utimesSync(home + "/older.png", 1, 1)
  fs.renameSync(home + "/older.png", pic)
  assert.strictEqual(run(), want)
  assert.strictEqual(scans(), 2, "a replaced picture rescans")
  fs.rmSync(home, { recursive: true })
}
console.log("palette scan cache: ok")

// folder icons follow the accent; the theme is written once per colour
{
  const { execFileSync } = require("child_process")
  const sh = folderShades("#c18a74")
  assert.strictEqual(sh.length, 6)
  assert.deepStrictEqual(sh.filter((_, i) => i % 2 === 0), folderYellows)
  for (let i = 1; i < 6; i += 2) assert(Math.abs(toHsl(rgb(sh[i])).h - toHsl(rgb("#c18a74")).h) < 0.02, "accent hue")
  assert.deepStrictEqual(folderShades(""), [])
  const script = eval(src("services/Scheme.qml").match(/property string folderScript: ('[^\n]*'(?:\n\s*\+ '[^\n]*')*)/)[1])
  const home = fs.mkdtempSync(require("os").tmpdir() + "/loom-icons-"), adw = home + "/adw"
  fs.mkdirSync(adw)
  fs.writeFileSync(adw + "/folder.svg", '<path fill="#f5aa1e"/><path fill="#FFC841"/>')
  const run = (...a) => execFileSync("sh", ["-c", script, "sh", adw, ...a], { env: { HOME: home, PATH: "/usr/bin:/bin" } })
  const out = home + "/.local/share/icons/Reversal-Loom"
  run(...sh)
  assert.strictEqual(fs.readFileSync(out + "/scalable/places/folder.svg", "utf8"), `<path fill="${sh[3]}"/><path fill="${sh[1]}"/>`)
  assert.match(fs.readFileSync(out + "/index.theme", "utf8"), /^Inherits=Reversal-dark/m)
  const t = fs.statSync(out + "/index.theme").mtimeMs
  run(...sh)
  assert.strictEqual(fs.statSync(out + "/index.theme").mtimeMs, t, "same colours: nothing written")
  run(...folderShades("#e0789f"))
  assert.notStrictEqual(fs.statSync(out + "/index.theme").mtimeMs, t, "new colours: written again")
  // no Reversal: only the index, which hands every icon to Adwaita
  execFileSync("sh", ["-c", script, "sh", home + "/none", ...sh], { env: { HOME: home, PATH: "/usr/bin:/bin" } })
  assert.match(fs.readFileSync(out + "/index.theme", "utf8"), /Adwaita/)
  assert.deepStrictEqual(fs.readdirSync(out + "/scalable/places"), [], "no Reversal: no icons of its own")
  fs.rmSync(home, { recursive: true })
}
console.log("folder icons: ok")
