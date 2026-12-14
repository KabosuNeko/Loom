import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../lib/nmcli.js" as Nm
import qs.components
import qs.services

// Wi-Fi in range (the control center's list), then what the control center leaves out: the connection's
// addresses, its DNS and IP settings, and every saved network. Changes go through nmcli; NetworkManager asks
// polkit for the admin password when a saved connection belongs to the system.
ColumnLayout {
  id: page
  // devices with a connection, loopback and Wi-Fi P2P left out
  property var devices: []
  property var saved: []
  // ipv4.* of the first connected device's connection
  property var conf: ({})
  readonly property var active: devices[0] ?? null
  property string error: ""
  property string confirm: ""
  readonly property var dnsPresets: [
    { value: "auto", label: "Automatic" },
    { value: "1.1.1.1 1.0.0.1", label: "Cloudflare" },
    { value: "8.8.8.8 8.8.4.4", label: "Google" },
    { value: "9.9.9.9 149.112.112.112", label: "Quad9" },
    { value: "custom", label: "Custom" }
  ]
  readonly property string dnsNow: conf["ipv4.dns"] ? (Nm.dnsList(conf["ipv4.dns"]) ?? []).join(" ") : "auto"
  property bool customDns: false
  property bool manualIp: false
  spacing: 10

  function refresh() { devs.running = true; list.running = true }
  // nmcli connection modify <uuid> <settings...>, then reapply on the device so it takes effect without a reconnect
  function modify(settings) {
    if (!active) return
    run.command = ["sh", "-c", 'u=$1; d=$2; shift 2; nmcli connection modify "$u" "$@" && nmcli device reapply "$d"',
      "sh", active["GENERAL.CON-UUID"], active["GENERAL.DEVICE"]].concat(settings)
    run.running = true
  }
  function nmcli(args) { run.command = ["nmcli"].concat(args); run.running = true }

  Component.onCompleted: refresh()
  onActiveChanged: { manualIp = false; if (active) { conf = ({}); cfg.running = true } }
  Timer { interval: 5000; running: true; repeat: true; onTriggered: page.refresh() }
  Timer { id: unconfirm; interval: 3000; onTriggered: page.confirm = "" }

  Process {
    id: devs
    command: ["nmcli", "-t", "-f", "GENERAL.DEVICE,GENERAL.TYPE,GENERAL.CONNECTION,GENERAL.CON-UUID,IP4.ADDRESS,IP4.GATEWAY,IP4.DNS", "device", "show"]
    stdout: StdioCollector {
      onStreamFinished: {
        const d = Nm.nmDevices(text).filter(o => o["GENERAL.CON-UUID"] && !["loopback", "wifi-p2p"].includes(o["GENERAL.TYPE"]))
        if (JSON.stringify(d) !== JSON.stringify(page.devices)) page.devices = d
      }
    }
  }
  Process {
    id: cfg
    command: ["nmcli", "-t", "-f", "ipv4.method,ipv4.addresses,ipv4.gateway,ipv4.dns", "connection", "show", page.active?.["GENERAL.CON-UUID"] ?? ""]
    stdout: StdioCollector { onStreamFinished: page.conf = Nm.nmKeys(text) }
  }
  Process {
    id: list
    command: ["nmcli", "-t", "-f", "NAME,UUID,TYPE,AUTOCONNECT,ACTIVE", "connection", "show"]
    stdout: StdioCollector {
      onStreamFinished: page.saved = text.split("\n").map(Nm.nmFields).filter(f => f.length === 5 && f[2] === "802-11-wireless")
        .map(f => ({ name: f[0], uuid: f[1], auto: f[3] === "yes", active: f[4] === "yes" }))
        .sort((a, b) => (b.active - a.active) || a.name.localeCompare(b.name))
    }
  }
  // the connected Wi-Fi's name and key, nmcli -g escaped like terse output, for a QR code a phone joins with
  Process {
    id: share
    stdout: StdioCollector {
      onStreamFinished: {
        const v = text.split("\n").map(l => l.replace(/\\(.)/g, "$1"))
        Panels.qr = { title: "Wi-Fi " + v[0], text: Nm.wifiQr(v[0], v[1] ?? ""), hint: "Scan with a phone camera to join this network" }
      }
    }
  }
  Process {
    id: run
    stderr: StdioCollector { id: err }
    onExited: code => {
      page.error = code === 0 ? "" : (err.text.trim() || "nmcli failed")
      page.refresh()
      if (page.active) cfg.running = true
    }
  }

  Loader {
    Layout.fillWidth: true
    // the list scrolls inside: the page around it scrolls too
    Layout.preferredHeight: 260
    source: "../controlcenter/CcNetwork.qml"
  }

  T { Layout.fillWidth: true; visible: page.error !== ""; text: page.error; color: Theme.danger; size: -1; wrapMode: Text.Wrap; elide: Text.ElideNone }

  T { text: "Connection"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
  T { visible: page.active === null; text: "Not connected"; color: Theme.dim }
  Repeater {
    model: page.devices
    Setting {
      required property var modelData
      label: modelData["GENERAL.CONNECTION"]
      hint: [modelData["GENERAL.DEVICE"], "IP " + (modelData["IP4.ADDRESS"] ?? "none"), "gateway " + (modelData["IP4.GATEWAY"] ?? "none"),
        "DNS " + (modelData["IP4.DNS"] ?? "none")].join("  ·  ")
      RowLayout {
        spacing: 8
        Button {
          visible: modelData["GENERAL.TYPE"] === "wifi"
          text: "Share"
          onClicked: share.exec(["nmcli", "-s", "-g", "802-11-wireless.ssid,802-11-wireless-security.psk", "connection", "show", modelData["GENERAL.CON-UUID"]])
        }
        T { text: modelData["GENERAL.TYPE"] === "wifi" ? "󰖩" : "󰈀"; color: Theme.dim }
      }
    }
  }

  Setting {
    visible: page.active !== null
    label: "DNS"
    hint: page.dnsNow === "auto" ? "From the network (DHCP)" : "Used instead of the network's: " + page.dnsNow
    Select {
      options: page.dnsPresets
      current: page.customDns ? "custom" : page.dnsPresets.some(p => p.value === page.dnsNow) ? page.dnsNow : "custom"
      onPicked: v => {
        page.customDns = v === "custom"
        if (v === "auto") page.modify(["ipv4.dns", "", "ipv4.ignore-auto-dns", "no"])
        else if (v !== "custom") page.modify(["ipv4.dns", v, "ipv4.ignore-auto-dns", "yes"])
      }
    }
  }
  RowLayout {
    Layout.fillWidth: true
    visible: page.active !== null && (page.customDns || !page.dnsPresets.some(p => p.value === page.dnsNow))
    spacing: 8
    Field { id: dns; Layout.fillWidth: true; placeholder: "DNS servers, e.g. 1.1.1.1 9.9.9.9"; text: page.dnsNow === "auto" ? "" : page.dnsNow }
    Button {
      text: "Apply"
      enabled: Nm.dnsList(dns.value) !== null
      onClicked: if (enabled) { page.modify(["ipv4.dns", Nm.dnsList(dns.value).join(" "), "ipv4.ignore-auto-dns", "yes"]); page.customDns = false }
    }
  }

  Setting {
    visible: page.active !== null
    label: "IP address"
    hint: page.conf["ipv4.method"] === "manual" ? "Fixed: " + (page.conf["ipv4.addresses"] ?? "") : "Given by the network (DHCP)"
    Select {
      options: [{ value: "auto", label: "Automatic" }, { value: "manual", label: "Manual" }]
      current: page.manualIp || page.conf["ipv4.method"] === "manual" ? "manual" : "auto"
      onPicked: v => {
        page.manualIp = v === "manual"
        if (v === "auto" && page.conf["ipv4.method"] === "manual") page.modify(["ipv4.method", "auto", "ipv4.addresses", "", "ipv4.gateway", ""])
      }
    }
  }
  RowLayout {
    Layout.fillWidth: true
    visible: page.active !== null && (page.manualIp || page.conf["ipv4.method"] === "manual")
    spacing: 8
    Field { id: addr; Layout.fillWidth: true; placeholder: "Address, e.g. 192.168.1.50/24"; text: page.conf["ipv4.addresses"] ?? page.active?.["IP4.ADDRESS"] ?? "" }
    Field { id: gw; Layout.fillWidth: true; placeholder: "Gateway"; text: page.conf["ipv4.gateway"] ?? page.active?.["IP4.GATEWAY"] ?? "" }
    Button {
      text: "Apply"
      enabled: Nm.cidr(addr.value.trim()) && Nm.ipv4(gw.value.trim())
      onClicked: if (enabled) { page.modify(["ipv4.method", "manual", "ipv4.addresses", addr.value.trim(), "ipv4.gateway", gw.value.trim()]); page.manualIp = false }
    }
  }

  T { text: "Saved networks"; font.bold: true; color: Theme.accent; size: 1; Layout.topMargin: 16 }
  T { visible: page.saved.length === 0; text: "None"; color: Theme.dim }
  Repeater {
    model: page.saved
    Setting {
      id: row
      required property var modelData
      label: modelData.name
      hint: (modelData.active ? "Connected · " : "") + (modelData.auto ? "Joins on its own" : "Joins only when picked")
      RowLayout {
        spacing: 8
        Toggle { checked: row.modelData.auto; onToggled: c => page.nmcli(["connection", "modify", row.modelData.uuid, "connection.autoconnect", c ? "yes" : "no"]) }
        // two presses: forgetting drops the saved password
        Button {
          text: page.confirm === row.modelData.uuid ? "Sure?" : "Forget"
          onClicked: {
            if (page.confirm !== row.modelData.uuid) { page.confirm = row.modelData.uuid; unconfirm.restart(); return }
            page.confirm = ""
            page.nmcli(["connection", "delete", row.modelData.uuid])
          }
        }
      }
    }
  }
  Item { Layout.fillHeight: true }
}
