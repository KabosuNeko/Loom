import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.components
import qs.services

ColumnLayout {
  id: page
  readonly property var s: Settings.s
  property var themes: ({ gtk: [], icons: [], cursors: [] })
  spacing: 10

  // installed themes: gtk-3.0 dirs, icon themes (index.theme without being cursor-only), cursor themes
  Process {
    running: true
    command: ["sh", "-c", 'for d in /usr/share/themes ~/.themes ~/.local/share/themes; do for t in "$d"/*/gtk-3.0; do [ -d "$t" ] && { t=${t%/gtk-3.0}; echo "gtk	${t##*/}"; }; done; done; '
      + 'for d in /usr/share/icons ~/.icons ~/.local/share/icons; do for t in "$d"/*/; do t=${t%/}; '
      + '[ -d "$t/cursors" ] && echo "cursors	${t##*/}"; [ -f "$t/index.theme" ] && [ "$(ls "$t" | grep -vxE "cursors|index.theme|cursor.theme" | head -n1)" ] && echo "icons	${t##*/}"; done; done']
    stdout: StdioCollector {
      onStreamFinished: {
        const t = { gtk: [], icons: [], cursors: [] }
        for (const l of text.split("\n")) {
          const f = l.split("\t")
          if (f.length === 2 && t[f[0]] && !t[f[0]].includes(f[1]) && f[1] !== "default") t[f[0]].push(f[1])
        }
        for (const k in t) t[k].sort()
        page.themes = t
      }
    }
  }

  T { text: "Wallpaper"; font.bold: true }
  Loader {
    Layout.fillWidth: true
    Layout.preferredHeight: 300
    source: "../controlcenter/CcWallpaper.qml"
  }
  Setting {
    label: "Folder"
    Field { text: page.s.wallpaperDir; placeholder: "~/Pictures/Wallpapers"; onAccepted: t => page.s.wallpaperDir = t }
  }
  Setting {
    label: "Fit"
    Select { options: Wallpaper.fits; current: page.s.wallpaperFit; onPicked: v => page.s.wallpaperFit = v }
  }
  Setting {
    label: "Colour theme"
    hint: "The shell, dwm's borders, kitty and fish use it"
    Select {
      options: [{ value: "", label: "From wallpaper" }].concat(Object.keys(Scheme.themes))
      current: page.s.theme
      onPicked: v => page.s.theme = v
    }
  }
  Setting {
    label: "Palette"
    Row {
      spacing: 2
      Repeater {
        model: Scheme.colors
        Rectangle { required property var modelData; width: 13; height: 20; radius: 2; color: modelData }
      }
    }
  }
  Setting {
    label: "Panel opacity"
    hint: "The bar, control center, settings, launcher and popups"
    Range { value: Settings.s.panelOpacity; from: 0.5; to: 1; step: 0.05; decimals: 2; onMoved: v => Settings.s.panelOpacity = v }
  }

  T { text: "Text"; font.bold: true; Layout.topMargin: 6 }
  Setting {
    label: "Font"
    hint: "The shell, and GTK apps started after the change"
    Select { options: Qt.fontFamilies(); current: page.s.font; onPicked: v => page.s.font = v }
  }
  Setting {
    label: "Size"
    Range { value: page.s.fontSize; from: 9; to: 18; suffix: " px"; onMoved: v => page.s.fontSize = v }
  }

  T { text: "Applications"; font.bold: true; Layout.topMargin: 6 }
  Setting {
    label: "GTK theme"
    hint: "Written to gtk-3.0 and gtk-4.0 settings.ini; apps pick it up when they start"
    Select { options: page.themes.gtk; current: page.s.gtkTheme; onPicked: v => page.s.gtkTheme = v }
  }
  Setting {
    label: "Icon theme"
    Select { options: page.themes.icons; current: page.s.iconTheme; onPicked: v => page.s.iconTheme = v }
  }
  Setting {
    label: "Cursor theme"
    Select { options: page.themes.cursors; current: page.s.cursorTheme; onPicked: v => page.s.cursorTheme = v }
  }
  Setting {
    label: "Cursor size"
    Range { value: page.s.cursorSize; from: 16; to: 64; step: 8; suffix: " px"; onMoved: v => page.s.cursorSize = v }
  }
  Setting {
    label: "Reduce motion"
    hint: "No scrolling titles, no visualizer, no switch animations"
    Toggle { checked: page.s.reduceMotion; onToggled: c => page.s.reduceMotion = c }
  }
  Item { Layout.fillHeight: true }
}
