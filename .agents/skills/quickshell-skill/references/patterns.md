# Quickshell patterns & recipes

Idiomatic, working snippets for the recurring quickshell tasks. Each is self-contained or
notes which file it lives in. Look up unfamiliar types with `./scripts/qs_lookup.py <Type>`.

## 1. Per-monitor bar with a live clock

State (`time`) is lifted onto the root so the `Process`/`Timer` (which live outside the
`Variants` component) can write to it, and every clock instance reads it reactively.

```qml
// shell.qml
import Quickshell
import Quickshell.Io
import QtQuick

ShellRoot {
  property string time

  Variants {
    model: Quickshell.screens
    PanelWindow {                       // implicit Component; Variants.delegate is default
      property var modelData
      screen: modelData
      anchors { top: true; left: true; right: true }
      height: 30
      Text { anchors.centerIn: parent; text: time }
    }
  }

  Process {
    id: dateProc
    command: ["date"]
    running: true
    stdout: SplitParser { onRead: d => time = d }
  }

  Timer { interval: 1000; running: true; repeat: true; onTriggered: dateProc.running = true }
}
```

### Same clock, no external process (pure JS `Date`)
```qml
pragma Singleton
import Quickshell
import QtQuick

Singleton {
  property var date: new Date()
  property string time: date.toLocaleTimeString(Qt.locale())
  Timer { interval: 1000; repeat: true; running: true; onTriggered: date = new Date() }
}
```

## 2. Multi-file split + a Singleton

Splitting into files keeps things manageable. Uppercase filenames are auto-imported types.

```qml
// shell.qml
import Quickshell
ShellRoot { Bar {} }
```
```qml
// Bar.qml
import Quickshell
import QtQuick
Scope {                                   // non-visual grouping container
  Variants {
    model: Quickshell.screens
    PanelWindow {
      property var modelData; screen: modelData
      anchors { top: true; left: true; right: true }; height: 30
      ClockWidget { anchors.centerIn: parent }   // reads Time.time itself
    }
  }
}
```
```qml
// ClockWidget.qml
import QtQuick
Text { text: Time.time }                  // uses the Time singleton directly
```
```qml
// Time.qml
pragma Singleton
import Quickshell
Singleton {
  property var date: new Date()
  property string time: date.toLocaleTimeString(Qt.locale())
  Timer { interval: 1000; repeat: true; running: true; onTriggered: date = new Date() }
}
```

## 3. Passing a value into a component (don't self-bind)

Inside a component, an unqualified name resolves to the *root*, so `time: time` binds the
property to itself. Qualify it:
```qml
// Bar.qml
Scope {
  id: root
  property string time
  PanelWindow {
    ClockWidget { time: root.time }       // ✅ root.time, not bare `time`
  }
}
```

## 4. Popup menu / tooltip anchored to an item

`PopupWindow.anchor` positions relative to an item (or window). Set `edges` (anchor point)
and `gravity` (expansion direction); `adjustment` keeps it on screen.

```qml
import Quickshell
import QtQuick

ShellRoot {
  PanelWindow {
    anchors { top: true; left: true; right: true }; height: 40
    Rectangle {
      id: trigger
      width: 60; height: 30; color: "steelblue"
      Text { anchors.centerIn: parent; text: "menu" }

      MouseArea { anchors.fill: parent; onClicked: popup.visible = true }
    }
    PopupWindow {
      id: popup
      anchor.item: trigger
      anchor.edges: Edges.Bottom          // attach to bottom of the trigger
      anchor.gravity: Edges.Bottom        // grow downward
      anchor.adjustment: PopupAdjustment.All
      width: 160; height: 120; color: "#222"
      ColumnLayout { /* menu items */ }
    }
  }
}
```

## 5. Click-through overlay (e.g. "Activate Linux")

An empty `Region` mask lets clicks pass through; `color: "transparent"` for a see-through
window. `WlrLayershell.layer: WlrLayer.Overlay` renders above fullscreen windows.

```qml
import Quickshell
import Quickshell.Wayland
import QtQuick.Layouts
import QtQuick

ShellRoot {
  Variants {
    model: Quickshell.screens
    PanelWindow {
      property var modelData; screen: modelData
      anchors { right: true; bottom: true }
      margins { right: 50; bottom: 50 }
      implicitWidth: content.width; implicitHeight: content.height
      color: "transparent"
      mask: Region {}                      // empty = click-through
      WlrLayershell.layer: WlrLayer.Overlay
      ColumnLayout {
        id: content
        Text { text: "Activate Linux"; color: "#50ffffff"; font.pointSize: 22 }
        Text { text: "Go to Settings to activate Linux"; color: "#50ffffff"; font.pointSize: 14 }
      }
    }
  }
}
```

## 6. Volume OSD (Pipewire, show-then-hide, lazy-loaded)

Bind a node with `PwObjectTracker`, react to `audio.volumeChanged`, and lazily create the
window only while visible.

```qml
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

Scope {
  id: root
  PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }
  Connections {
    target: Pipewire.defaultAudioSink?.audio
    function onVolumeChanged() { root.shouldShowOsd = true; hideTimer.restart() }
  }
  property bool shouldShowOsd: false
  Timer { id: hideTimer; interval: 1000; onTriggered: root.shouldShowOsd = false }

  LazyLoader {
    active: root.shouldShowOsd
    PanelWindow {
      anchors.bottom: true; margins.bottom: screen.height / 5; exclusiveZone: 0
      implicitWidth: 400; implicitHeight: 50; color: "transparent"; mask: Region {}
      Rectangle {
        anchors.fill: parent; radius: height / 2; color: "#80000000"
        IconImage { implicitSize: 30; source: Quickshell.iconPath("audio-volume-high-symbolic") }
        Rectangle { /* volume bar */ implicitWidth: parent.width * (Pipewire.defaultAudioSink?.audio.volume ?? 0) }
      }
    }
  }
}
```

## 7. Audio mixer (enumerate pipewire nodes)

`PwNodeLinkTracker` gives the link groups feeding a node; `Repeater` renders rows. Note the
`required property PwLinkGroup modelData` — typed, so the agent/IDE knows the shape.

```qml
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
  required property PwNode node
  PwObjectTracker { objects: [ node ] }

  Label { text: node.properties["application.name"] ?? node.description ?? node.name }
  Button { text: node.audio.muted ? "unmute" : "mute"; onClicked: node.audio.muted = !node.audio.muted }
  Slider { Layout.fillWidth: true; value: node.audio.volume; onValueChanged: node.audio.volume = value }

  // elsewhere, to list sources feeding the default sink:
  // PwNodeLinkTracker { id: lt; node: Pipewire.defaultAudioSink }
  // Repeater { model: lt.linkGroups; MixerEntry { required property PwLinkGroup modelData; node: modelData.source } }
}
```

## 8. System tray

`SystemTray.items` is a reactive list. Each item has `icon`, `title`, `tooltip`, a
`menu` (`DBusMenuHandle` → render via `QsMenuAnchor`/`QsMenuOpener`), and `activated`/
`clicked` signals.

```qml
import Quickshell
import Quickshell.Services.SystemTray
import QtQuick

Repeater {
  model: SystemTray.items
  Item {
    required property SystemTrayItem modelData
    width: 24; height: 24
    Image { anchors.fill: parent; source: `image://icon/${modelData.icon}` }
    MouseArea {
      anchors.fill: parent
      onClicked: modelData.activate(0, 0)      // or open modelData.menu
    }
  }
}
```

## 9. Notification daemon

You implement the *server*; quickshell hands you `Notification` objects.

```qml
import Quickshell
import Quickshell.Services.Notifications
import QtQuick

ShellRoot {
  NotificationServer {
    id: server
    onNotification: n => {       // n: Notification
      console.log(`${n.appName}: ${n.summary} — ${n.body}`)
      // build your UI; call n.dismiss() / n.close(reason) when done
    }
  }
}
```
Look up `Notification`, `NotificationAction`, `NotificationUrgency`, `NotificationCloseReason`.

## 10. Inter-process IPC

Expose functions to other quickshell instances (or the `qs` CLI) with `IpcHandler`.

```qml
import Quickshell.Io

IpcHandler {
  target: "myshell"
  function greet(name: string): string { return `hi ${name}` }
  function setVolume(v: real) { /* ... */ }
}
```
```bash
qs ipc show                       # list targets/functions
qs ipc call myshell greet dustin  # => hi dustin
qs ipc call myshell setVolume 0.5
qs ipc listen myshell someSignal  # stream a signal
```

## 11. Lockscreen (Wayland session lock + PAM)

`WlSessionLock` locks the session; render a `WlSessionLockSurface` per screen. Always
unlock before quitting.

```qml
// shell.qml
import Quickshell
import Quickshell.Wayland
ShellRoot {
  LockContext { id: ctx; onUnlocked: { lock.locked = false; Qt.quit() } }
  WlSessionLock {
    id: lock; locked: true
    WlSessionLockSurface { LockSurface { anchors.fill: parent; context: ctx } }
  }
}
```
```qml
// LockContext.qml
import Quickshell
import Quickshell.Services.Pam
Scope {
  id: root
  signal unlocked(); signal failed()
  property string currentText: ""
  property bool unlockInProgress: false
  property bool showFailure: false
  onCurrentTextChanged: showFailure = false
  function tryUnlock() { if (currentText === "") return; root.unlockInProgress = true; pam.start() }
  PamContext {
    id: pam
    configDirectory: "pam"; config: "password.conf"
    onPamMessage: { if (this.responseRequired) this.respond(root.currentText) }
    onCompleted: result => {
      if (result == PamResult.Success) root.unlocked()
      else { root.currentText = ""; root.showFailure = true }
      root.unlockInProgress = false
    }
  }
}
```
```
# pam/password.conf
auth required pam_unix.so
```
(Put custom pam configs in their own dir; see the PAM module notes for `sufficient`/`required`
rules, e.g. fingerprint-then-password fallback.)

## 12. Hyprland / i3 event socket

Read the compositor's event socket with `Socket` + `SplitParser`; parse lines with a regex.

```qml
import Quickshell
import Quickshell.Io
ShellRoot {
  Socket {
    path: `/tmp/hypr/${Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")}/.socket2.sock`
    connected: true
    parser: SplitParser {
      property var regex: new RegExp("focusedmon>>(.+),.*")
      onRead: msg => {
        const m = regex.exec(msg)
        if (m) panel.screen = Quickshell.screens.filter(s => s.name == m[1])[0]
      }
    }
  }
  PanelWindow { id: panel; anchors { left: true; top: true; bottom: true } }
}
```
(The `Quickshell.Hyprland` module also provides typed IPC — `Hyprland`, `HyprlandMonitor`,
`HyprlandWorkspace`, `GlobalShortcut`, `HyprlandFocusGrab` — prefer it for structured data.)

## 13. Launching a desktop entry / running a process detached

```qml
import Quickshell
// DesktopEntries.byId("firefox").execute()
Process { id: p; command: ["sh", "-c", cmd] }
function exec() { p.startDetached(); Qt.quit() }
```

## 14. Graceful reload failure handling

Suppress the default reload-error popup and show your own; restore it after.

```qml
import Quickshell
ShellRoot {
  Component.onCompleted: Quickshell.inhibitReloadPopup()
  Connections {
    target: Quickshell
    function onReloadFailed() { /* show your error UI */ }
    function onReloadCompleted() { /* hide it */ }
  }
}
```

## 15. Persistent state across reloads

`PersistentProperties` survives config reloads (but not restarts). For data that must
outlive restarts, write to `Quickshell.configDir` / `stateDir` / `dataDir` / `cacheDir`
with `FileView`.

```qml
PersistentProperties {
  id: props
  target: QtObject { property int counter: 0 }
}
Button { text: `clicked ${props.target.counter}`; onClicked: props.target.counter += 1 }
```
