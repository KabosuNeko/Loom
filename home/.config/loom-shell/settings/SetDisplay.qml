import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../lib/xrandr.js" as X
import qs.components
import qs.services

// xrandr: per output on/off, mode, rate, rotation, placement and primary. Applying asks to keep
// the result and reverts after 15 s otherwise; kept arguments are replayed at login.
ColumnLayout {
  id: page

  property var outputs: []      // parsed, as found
  property var edits: ({})      // name -> chosen state
  property var previous: []     // arguments that restore what was there before Apply
  property var applied: []      // the arguments Apply ran: what Keep saves, whatever was picked since
  property int countdown: 0
  // the page left before Keep: nothing would count down any more
  Component.onDestruction: if (countdown > 0) Quickshell.execDetached(["xrandr"].concat(previous))
  spacing: 10

  function stateOf(o) {
    return { name: o.name, enabled: o.enabled, mode: o.mode || (o.modes[0]?.size ?? ""), rate: o.rate || (o.modes[0]?.rates[0] ?? ""),
             rotation: o.rotation, primary: o.primary, place: "", of: "", x: o.x, y: o.y }
  }
  function set(name, key, value) {
    const e = Object.assign({}, edits[name])
    e[key] = value
    if (key === "mode") e.rate = outputs.find(o => o.name === name).modes.find(m => m.size === value)?.rates[0] ?? e.rate
    if (key === "primary" && value) for (const n in edits) if (n !== name) edits[n].primary = false
    edits = Object.assign({}, edits, { [name]: e })
  }
  function argsFor(states) { return states.reduce((a, st) => a.concat(X.outputArgs(st)), []) }
  function apply() {
    const connected = outputs.filter(o => o.connected)
    previous = argsFor(connected.map(stateOf))
    applied = argsFor(connected.map(o => edits[o.name]))
    Quickshell.execDetached(["xrandr"].concat(applied))
    countdown = 15
  }
  function keep() {
    Settings.s.displayArgs = applied
    countdown = 0
    query.running = true
  }
  function revert() {
    Quickshell.execDetached(["xrandr"].concat(previous))
    countdown = 0
    revertedQuery.restart()
  }

  Process {
    id: query
    running: true
    command: ["xrandr", "--query"]
    stdout: StdioCollector {
      onStreamFinished: {
        page.outputs = X.parseXrandr(text)
        const e = {}
        for (const o of page.outputs) if (o.connected) e[o.name] = page.stateOf(o)
        page.edits = e
      }
    }
  }
  Timer { id: revertedQuery; interval: 1000; onTriggered: query.running = true }
  Timer {
    running: page.countdown > 0
    interval: 1000
    repeat: true
    onTriggered: if (--page.countdown === 0) page.revert()
  }

  Rectangle {
    visible: page.countdown > 0
    Layout.fillWidth: true
    implicitHeight: 40
    radius: Theme.radius
    color: Theme.surface2
    RowLayout {
      anchors { fill: parent; margins: 8 }
      T { Layout.fillWidth: true; text: "Keep this display layout? Reverting in " + page.countdown + " s" }
      Button { text: "Revert"; onClicked: page.revert() }
      Button { text: "Keep"; accent: true; onClicked: page.keep() }
    }
  }

  Repeater {
    model: page.outputs.filter(o => o.connected)

    ColumnLayout {
      id: card
      required property var modelData
      readonly property var e: page.edits[modelData.name] ?? {}
      readonly property var mode: modelData.modes.find(m => m.size === e.mode)
      Layout.fillWidth: true
      spacing: 8

      T { text: "󰍹  " + card.modelData.name + (card.modelData.primary ? "  (primary)" : ""); font.bold: true; Layout.topMargin: 4 }
      Setting {
        label: "Enabled"
        Toggle { checked: card.e.enabled ?? false; onToggled: c => page.set(card.modelData.name, "enabled", c) }
      }
      Setting {
        visible: card.e.enabled ?? false
        label: "Resolution"
        Select { options: card.modelData.modes.map(m => m.size); current: card.e.mode; onPicked: v => page.set(card.modelData.name, "mode", v) }
      }
      Setting {
        visible: card.e.enabled ?? false
        label: "Refresh rate"
        Select { options: (card.mode?.rates ?? []).filter((r, i, a) => a.indexOf(r) === i).map(r => ({ value: r, label: r + " Hz" }))
                 current: card.e.rate; onPicked: v => page.set(card.modelData.name, "rate", v) }
      }
      Setting {
        visible: card.e.enabled ?? false
        label: "Rotation"
        Select { options: ["normal", "left", "right", "inverted"]; current: card.e.rotation; onPicked: v => page.set(card.modelData.name, "rotation", v) }
      }
      Setting {
        visible: (card.e.enabled ?? false) && page.outputs.filter(o => o.connected).length > 1
        label: "Position"
        RowLayout {
          spacing: 6
          Select {
            implicitWidth: 130
            options: [{ value: "", label: "Keep" }, { value: "left-of", label: "Left of" }, { value: "right-of", label: "Right of" },
                      { value: "above", label: "Above" }, { value: "below", label: "Below" }]
            current: card.e.place
            onPicked: v => page.set(card.modelData.name, "place", v)
          }
          Select {
            implicitWidth: 110
            visible: (card.e.place ?? "") !== ""
            options: page.outputs.filter(o => o.connected && o.name !== card.modelData.name).map(o => o.name)
            current: card.e.of
            onPicked: v => page.set(card.modelData.name, "of", v)
          }
        }
      }
      Setting {
        visible: card.e.enabled ?? false
        label: "Primary"
        Toggle { checked: card.e.primary ?? false; onToggled: c => page.set(card.modelData.name, "primary", c) }
      }
    }
  }

  RowLayout {
    Layout.topMargin: 6
    spacing: 8
    Button { text: "Apply"; accent: true; enabled: page.countdown === 0; onClicked: page.apply() }
    Button { text: "Reload"; onClicked: query.running = true }
    Button { text: "Forget saved layout"; enabled: Settings.s.displayArgs.length > 0; onClicked: Settings.s.displayArgs = [] }
  }
  T {
    Layout.fillWidth: true
    text: Settings.s.displayArgs.length > 0 ? "Saved, replayed at login: xrandr " + Settings.s.displayArgs.join(" ") : "Nothing saved: X picks the layout at login"
    color: Theme.dim
    size: -2
    wrapMode: Text.Wrap
    elide: Text.ElideNone
  }

  Section { text: "Brightness and scale" }
  Setting {
    visible: Osd.brightnessLevel >= 0
    label: "Brightness"
    hint: "The built-in screen (brightnessctl)"
    // from 1, never fully dark: a black screen hides the slider that would bring it back
    Range {
      value: Math.round(Osd.brightnessLevel * 100)
      from: 1; to: 100; suffix: "%"
      onMoved: v => {
        Osd.brightnessLevel = v / 100
        Quickshell.execDetached(["brightnessctl", "-q", "set", v + "%"])
      }
    }
  }
  Setting {
    label: "Scale"
    hint: "Text and controls of GTK and Qt apps opened after the change (Xft.dpi)"
    Select {
      options: [96, 108, 120, 144, 168, 192].map(d => ({ value: d, label: Math.round(d / 96 * 100) + "%" }))
      current: Settings.s.dpi
      onPicked: v => Settings.s.dpi = v
    }
  }

  Section { text: "Night light" }
  Setting {
    label: "Night light"
    hint: "Warmer colours at night (redshift)"
    Toggle { checked: Settings.s.nightLight; onToggled: c => Settings.s.nightLight = c }
  }
  Setting {
    label: "Night temperature"
    Range { value: Settings.s.nightTemperature; from: 2500; to: 6000; step: 100; suffix: " K"; onMoved: v => Settings.s.nightTemperature = v }
  }
  Setting {
    label: "When"
    hint: Settings.s.nightSchedule === "sun" ? "Sunrise and sunset at the place in Settings > Bar" : ""
    Select {
      options: [{ value: "sun", label: "Sunset to sunrise" }, { value: "hours", label: "Set hours" }, { value: "always", label: "Always" }]
      current: Settings.s.nightSchedule
      onPicked: v => Settings.s.nightSchedule = v
    }
  }
  Setting {
    visible: Settings.s.nightSchedule === "hours"
    label: "From and to"
    hint: "24-hour HH:MM, applied on Enter"
    RowLayout {
      spacing: 8
      // checked here: the times go into redshift's config file
      Field { implicitWidth: 80; text: Settings.s.nightStart; onAccepted: t => { if (/^([01]\d|2[0-3]):[0-5]\d$/.test(t.trim())) Settings.s.nightStart = t.trim() } }
      T { text: "to"; color: Theme.dim }
      Field { implicitWidth: 80; text: Settings.s.nightEnd; onAccepted: t => { if (/^([01]\d|2[0-3]):[0-5]\d$/.test(t.trim())) Settings.s.nightEnd = t.trim() } }
    }
  }
  Item { Layout.fillHeight: true }
}
