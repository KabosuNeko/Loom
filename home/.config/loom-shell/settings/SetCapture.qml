import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.components
import qs.services

// Screenshots (maim) and screen recording (gpu-screen-recorder). Monitors, audio devices and video codecs
// come from gpu-screen-recorder on this machine; Session writes the values for the two scripts.
ColumnLayout {
  id: page
  readonly property var s: Settings.s
  spacing: 10

  // what this machine offers, read once when the page opens
  property var monitors: []
  property var devices: []
  property var codecs: ["h264"]
  property int maxFps: 60

  Process {
    running: true
    command: ["sh", "-c", 'command -v gpu-screen-recorder >/dev/null || exit 0; '
      + 'gpu-screen-recorder --list-monitors 2>/dev/null | sed "s/^/monitor|/"; '
      + 'gpu-screen-recorder --list-audio-devices 2>/dev/null | sed "s/^/audio|/"; '
      + 'gpu-screen-recorder --info 2>/dev/null | sed -n "/^section=video_codecs/,/^section=/{/^section=/d;s/^/codec|/p}"; '
      + 'xrandr --current 2>/dev/null | grep -oE "[0-9.]+\\*" | tr -d "*" | sed "s/^/hz|/"']
    stdout: StdioCollector {
      onStreamFinished: {
        const rows = text.split("\n").filter(l => l !== "").map(l => l.split("|"))
        page.monitors = rows.filter(r => r[0] === "monitor").map(r => ({ value: r[1], label: r[1] + "  " + r[2] }))
        // default_output / default_input already have their own choices
        page.devices = rows.filter(r => r[0] === "audio" && !r[1].startsWith("default_")).map(r => ({ value: r[1], label: r[2] }))
        const found = rows.filter(r => r[0] === "codec" && !r[1].includes("_")).map(r => r[1])
        if (found.length > 0) page.codecs = found
        page.maxFps = Math.max(60, ...rows.filter(r => r[0] === "hz").map(r => Math.round(Number(r[1]))))
      }
    }
  }

  T { text: "Screenshots"; font.bold: true }
  Setting {
    label: "Folder"
    hint: "Super+S or Print: a region, Ctrl+Print: every screen"
    Field { text: page.s.screenshotDir; placeholder: "~/Pictures/Screenshots"; onAccepted: t => page.s.screenshotDir = t }
  }
  Setting {
    label: "File name"
    hint: "strftime: %Y year, %m month, %d day, %H%M%S time"
    Field { text: page.s.screenshotName; placeholder: "%Y%m%d_%H%M%S"; onAccepted: t => page.s.screenshotName = t || "%Y%m%d_%H%M%S" }
  }
  Setting {
    label: "Format"
    Select {
      options: [{ value: "png", label: "PNG (lossless)" }, { value: "jpg", label: "JPEG (smaller)" }]
      current: page.s.screenshotFormat
      onPicked: v => page.s.screenshotFormat = v
    }
  }
  Setting {
    label: "Delay"
    hint: "After the area is picked, to open a menu first"
    Range { value: page.s.screenshotDelay; from: 0; to: 10; suffix: " s"; onMoved: v => page.s.screenshotDelay = v }
  }
  Setting {
    label: "Include the cursor"
    Toggle { checked: page.s.screenshotCursor; onToggled: c => page.s.screenshotCursor = c }
  }
  Setting {
    label: "Copy to the clipboard"
    Toggle { checked: page.s.screenshotClipboard; onToggled: c => page.s.screenshotClipboard = c }
  }
  Setting {
    label: "Notify"
    hint: "With a preview of the picture"
    Toggle { checked: page.s.screenshotNotify; onToggled: c => page.s.screenshotNotify = c }
  }

  T { text: "Screen recording"; font.bold: true; Layout.topMargin: 6 }
  Setting {
    label: "Folder"
    hint: "Super+Shift+R, Super+F11 or the bar's record button starts and stops it"
    Field { text: page.s.recordDir; placeholder: "~/Videos"; onAccepted: t => page.s.recordDir = t }
  }
  Setting {
    label: "File name"
    hint: "strftime, as for screenshots"
    Field { text: page.s.recordName; placeholder: "screencast_%F_%H-%M-%S"; onAccepted: t => page.s.recordName = t || "screencast_%F_%H-%M-%S" }
  }
  Setting {
    label: "Record"
    hint: "Region: pick it with the mouse when recording starts"
    Select {
      options: [{ value: "screen", label: "Every screen" }].concat(page.monitors)
        .concat([{ value: "region", label: "A region" }, { value: "focused", label: "The focused window" }])
      current: page.s.recordWhat
      onPicked: v => page.s.recordWhat = v
    }
  }
  Setting {
    label: "Audio"
    Select {
      options: [{ value: "system", label: "System sound" }, { value: "mic", label: "Microphone" },
                { value: "both", label: "System and microphone" }, { value: "none", label: "None" }].concat(page.devices)
      current: page.s.recordAudio
      onPicked: v => page.s.recordAudio = v
    }
  }
  Setting {
    label: "Frame rate"
    hint: "Up to the screen's refresh rate (" + page.maxFps + " Hz)"
    Select {
      options: [30, 60, 120, 144, 165, 240].filter(f => f <= page.maxFps).map(f => ({ value: f, label: f + " fps" }))
      current: page.s.recordFps
      onPicked: v => page.s.recordFps = v
    }
  }
  Setting {
    label: "Quality"
    Select {
      options: [{ value: "medium", label: "Medium" }, { value: "high", label: "High" },
                { value: "very_high", label: "Very high" }, { value: "ultra", label: "Ultra (large files)" }]
      current: page.s.recordQuality
      onPicked: v => page.s.recordQuality = v
    }
  }
  Setting {
    label: "Video codec"
    hint: "What this GPU encodes; h264 plays everywhere, hevc is smaller"
    Select {
      options: page.codecs.map(c => ({ value: c, label: c }))
      current: page.s.recordCodec
      onPicked: v => page.s.recordCodec = v
    }
  }
  Setting {
    label: "Container"
    hint: "mkv survives a crash mid-recording; mp4 opens everywhere"
    Select {
      options: ["mp4", "mkv", "webm"]
      current: page.s.recordContainer
      onPicked: v => page.s.recordContainer = v
    }
  }
  Setting {
    label: "Audio codec"
    Select {
      options: [{ value: "aac", label: "AAC (plays everywhere)" }, { value: "opus", label: "Opus (smaller)" }, { value: "flac", label: "FLAC (lossless)" }]
      current: page.s.recordAudioCodec
      onPicked: v => page.s.recordAudioCodec = v
    }
  }
  Setting {
    label: "Record the cursor"
    Toggle { checked: page.s.recordCursor; onToggled: c => page.s.recordCursor = c }
  }

  Item { Layout.fillHeight: true }
}
