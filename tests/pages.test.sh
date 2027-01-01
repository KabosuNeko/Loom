#!/bin/sh
# sh tests/pages.test.sh: panels and Settings pages offscreen, with stand-ins for the tools, windows and network they use
set -eu
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir -p "$t/cfg/fake" "$t/home/.local/state/loom-shell" "$t/home/.local/bin" "$t/bin"
for d in services lib components controlcenter settings windows; do cp -R "home/.config/loom-shell/$d" "$t/cfg/"; done
echo '{}' > "$t/home/.local/state/loom-shell/settings.json"
bin() { cat > "$1"; chmod +x "$1"; }
printf '#!/bin/sh\n' > "$t/bin/nmcli"; chmod +x "$t/bin/nmcli"
# one picture per text
bin "$t/bin/qrencode" <<'SH'
#!/bin/sh
cat
SH
# an old version of an installed package, and an uninstalled one that only -u finds
bin "$t/bin/paccache" <<SH
#!/bin/sh
case \$* in *u*) f=gone ;; *) f=old ;; esac
printf '==> Candidate packages:\n%s\n\n==> finished dry run: 1 candidates (disk space saved: 1.00 MiB)\n' "$t/\$f.pkg.tar.zst"
SH
head -c 1048576 /dev/zero > "$t/old.pkg.tar.zst"; head -c 2097152 /dev/zero > "$t/gone.pkg.tar.zst"
bin "$t/home/.local/bin/loom-windows" <<'SH'
#!/bin/sh
printf '0x1a\t2\tkitty\tone\n'
SH
# the index of ~ is done only after the launcher left Files
printf '#!/bin/sh\nsleep 0.9\n' > "$t/bin/updatedb"; chmod +x "$t/bin/updatedb"
bin "$t/home/.local/bin/loom-autostart" < home/.local/bin/loom-autostart

# a panel needs X: a plain window takes its place
cat > "$t/cfg/fake/PanelWindow.qml" <<'QML'
import QtQuick
import Quickshell
FloatingWindow {
  component Sides: QtObject { property bool top; property bool bottom; property bool left; property bool right }
  property Sides anchors: Sides {}
  property int exclusionMode
  property bool focusable
}
QML
sed -i 's/^import Quickshell$/&\nimport qs.fake as Fake/; s/^PanelWindow {/Fake.PanelWindow {/' "$t/cfg/components/Overlay.qml" "$t/cfg/windows/PolkitPopup.qml"
# never the real agent: it would answer for the session the tests run in
printf 'pragma Singleton\nimport QtQuick\nQtObject { property var flow: null; property bool registered: false }\n' > "$t/cfg/services/Polkit.qml"
cat > "$t/cfg/fake/Networking.qml" <<'QML'
pragma Singleton
import QtQuick
QtObject {
  id: root
  property bool wifiEnabled: true
  readonly property QtObject wifi: QtObject {
    property int type: 1
    property bool connected: true
    property bool scannerEnabled: false
    property QtObject networks: QtObject { property var values: [] }
  }
  property QtObject devices: QtObject { property var values: [root.wifi] }
}
QML
printf 'pragma Singleton\nimport QtQuick\nQtObject { readonly property int wifi: 1; readonly property int wired: 2 }\n' > "$t/cfg/fake/Type.qml"
sed -i 's/^import Quickshell.Networking$/import qs.fake/; s/DeviceType.Wifi/Type.wifi/; s/DeviceType.Wired/Type.wired/' "$t/cfg/controlcenter/CcNetwork.qml"

cat > "$t/cfg/shell.qml" <<'QML'
import QtQuick
import QtTest
import Quickshell
import qs.components
import qs.fake
import qs.services
import qs.windows
ShellRoot {
  id: root
  function all(o, type) {
    const out = [], walk = o => {
      if (o.toString().startsWith(type)) out.push(o)
      for (const c of [...(o.data ?? []), o.item, o.contentItem]) if (c) walk(c)
    }
    walk(o)
    return out
  }
  function check(ok, what) { if (!ok) console.log("FAILED: " + what) }
  property string firstQr

  FloatingWindow {
    TestCase { id: keys; when: false }
    Field { id: field; property string saved: "one"; text: saved }
    Loader { id: apps; source: "settings/SetApps.qml" }
    Loader { id: network; source: "settings/SetNetwork.qml" }
    Loader { id: system; source: "settings/SetSystem.qml" }
    Loader { id: updates; source: "settings/SetUpdates.qml" }
    Loader { id: panel; source: "controlcenter/CcNetwork.qml" }
  }
  QtObject {
    id: flow
    property string message: "Run a tool"
    property string actionId: "org.test"
    property string inputPrompt: "Password: "
    property string supplementaryMessage
    property bool supplementaryIsError: false
    property bool isResponseRequired: true
    property bool responseVisible: false
    property bool failed: false
    property var identities: [{ string: "root", isGroup: false }, { string: SysInfo.user, isGroup: false }]
    property var selectedIdentity: identities[0]
    property var calls: []
    function submit(v) { calls.push(v); isResponseRequired = false }
    function cancelAuthenticationRequest() { calls.push("cancelled") }
  }
  LazyLoader { id: polkit; active: Polkit.flow !== null; PolkitPopup { flow: Polkit.flow } }
  LazyLoader { id: qr; active: Panels.qr !== null; QrPopup {} }
  LazyLoader { id: picker; active: Panels.picker !== ""; Picker {} }

  Timer {
    interval: 700; running: true
    onTriggered: {
      const input = root.all(field, "QQuickTextInput")[0]
      input.forceActiveFocus()
      keys.keyClick(Qt.Key_X)
      root.check(input.text === "onex", "a key did not reach the field: " + input.text)
      keys.keyClick(Qt.Key_Escape)
      field.saved = "two"
      root.check(input.text === "two", "after Esc a field no longer follows its setting: " + input.text)

      // after the keys: a panel's window would take them
      Panels.qr = { title: "", text: "one", hint: "" }
      Panels.picker = "files"
      Polkit.flow = flow
    }
  }
  Timer {
    interval: 1500; running: true
    onTriggered: {
      apps.item.add("Percent", "date +%F")

      root.check(root.all(system.item, "T").concat(root.all(system.item, "Setting")).some(o => /\b3([.,]0)?M to free/.test(o.hint ?? o.text)),
                 "the package cache's size leaves out uninstalled packages")

      Updates.repo = []; Updates.aur = []; Updates.loomBehind = 2
      root.check(!root.all(updates.item, "Section").some(s => s.text === "Pending" && s.visible), "Pending with nothing under it")

      const box = polkit.item.contentItem, pw = root.all(box, "QQuickTextInput")[0]
      root.check(!picker.item.visible, "the launcher covers the admin password or takes its keyboard")
      root.check(flow.selectedIdentity.string === SysInfo.user, "the password asked for is not the user's own")
      root.check(pw.echoMode === TextInput.Password, "the admin password is readable")
      pw.insert(0, "pw"); pw.accepted()
      root.check(pw.text === "", "the admin password stays in the field")
      flow.isResponseRequired = true
      root.check(!pw.canUndo, "undo brings the admin password back")
      flow.isResponseRequired = false
      pw.text = "early"; pw.accepted()
      flow.failed = true; flow.isResponseRequired = true
      root.check(root.all(box, "T").some(o => o.visible && o.text.startsWith("Wrong password")), "a wrong admin password says nothing")
      root.all(box, "Button").find(b => b.text === "Cancel").clicked()
      root.check(flow.calls.join() === "pw,cancelled", "polkit got " + flow.calls.join())
      Polkit.flow = null
      root.check(picker.item.visible, "the launcher is gone once the admin password is done")

      panel.source = ""
      root.check(Networking.wifi.scannerEnabled, "the control center's page stopped the scan of the one in Settings")

      root.firstQr = qr.item.png
      Panels.qr = { title: "", text: "two", hint: "" }

      root.all(picker.item.contentItem, "QQuickTextInput")[0].text = "abc"
      Panels.picker = "windows"
      root.all(picker.item.contentItem, "QQuickTextInput")[0].text = "one"
    }
  }
  Timer {
    interval: 2500; running: true
    onTriggered: {
      root.check(root.firstQr !== "" && qr.item.png !== root.firstQr, "a second QR code shows the first one")
      root.check(picker.item.lines.length === 1, "a file search emptied the window list")
      network.source = ""
      root.check(!Networking.wifi.scannerEnabled, "Wi-Fi scans on with no page open")
      console.log("pages ran")
      Qt.quit()
    }
  }
}
QML
HOME="$t/home" XDG_RUNTIME_DIR="$t" USER=tester PATH="$t/bin:$PATH" QT_QPA_PLATFORM=offscreen timeout 20 qs -p "$t/cfg" > "$t/log" 2>&1 || true
grep -q "pages ran" "$t/log" || { cat "$t/log"; echo "pages: did not run"; exit 1; }
if grep "FAILED" "$t/log"; then exit 1; fi

mkdir "$t/run"
HOME="$t/home" LOOM_XDG_AUTOSTART=/nonexistent sh -c 'cd "$1" && sed -i "s|^Exec=.*|& > day|" "$HOME/.config/autostart/percent.desktop" && "$HOME/.local/bin/loom-autostart"' sh "$t/run"
sleep 0.3
[ "$(cat "$t/run/day")" = "$(date +%F)" ] || { echo "pages: a startup command lost its %F: $(cat "$t/run/day")"; exit 1; }
echo "pages: ok"
