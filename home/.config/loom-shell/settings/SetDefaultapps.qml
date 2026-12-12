import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../lib/mimeapps.js" as Mime
import qs.components

// ~/.config/mimeapps.list [Default Applications], read and written in place (other sections kept)
ColumnLayout {
  id: page
  readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay)
    .sort((a, b) => a.name.localeCompare(b.name)).map(a => ({ value: a.id + ".desktop", label: a.name }))
  spacing: 10

  FileView {
    id: list
    path: Quickshell.env("HOME") + "/.config/mimeapps.list"
    watchChanges: true
    onFileChanged: reload()
    printErrors: false
  }

  Repeater {
    model: [
      { name: "Web browser", mimes: ["x-scheme-handler/http", "x-scheme-handler/https", "text/html"] },
      { name: "File manager", mimes: ["inode/directory"] },
      { name: "Text editor", mimes: ["text/plain"] },
      { name: "Images", mimes: ["image/png", "image/jpeg", "image/gif", "image/webp"] },
      { name: "Video", mimes: ["video/mp4", "video/x-matroska", "video/webm"] },
      { name: "Music", mimes: ["audio/mpeg", "audio/flac", "audio/ogg"] },
      { name: "PDF", mimes: ["application/pdf"] },
      { name: "Archives", mimes: ["application/zip", "application/x-7z-compressed", "application/x-tar"] },
      { name: "Email", mimes: ["x-scheme-handler/mailto"] }
    ]
    Setting {
      id: row
      required property var modelData
      label: modelData.name
      Select {
        options: page.apps
        current: Mime.defaultFor(list.text(), row.modelData.mimes[0])
        placeholder: "Not set"
        onPicked: v => list.setText(Mime.setDefaults(list.text(), row.modelData.mimes, v))
      }
    }
  }
  Item { Layout.fillHeight: true }
}
