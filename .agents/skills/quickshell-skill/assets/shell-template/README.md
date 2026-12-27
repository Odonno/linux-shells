# A quickshell starter shell

A minimal, idiomatic multi-file quickshell config you can copy and grow.

## Files
- `shell.qml` — `ShellRoot` entry point.
- `manifest.conf` — quickshell manifest mapping `default` → this folder.
- `Bar.qml` — per-monitor panel (one `PanelWindow` per screen via `Variants`).
- `ClockWidget.qml` — a small widget that consumes the `Time` singleton.
- `Time.qml` — `pragma Singleton` clock (pure JS `Date`, updates every second).

## Run it
```bash
# from the folder containing shell.qml:
qs -p .
# or, after copying into ~/.config/quickshell/<name>/, just:
qs -c <name>
```
Quickshell live-reloads on save. Tail logs in another terminal: `qs log -f`.

## Things to try
- Add `Button`s from `QtQuick.Controls` (pick a style or theme).
- Swap the clock source for a `Process { command: ["date"]; stdout: SplitParser {...} }`.
- Add a `PopupWindow` anchored to a tray icon (see references/patterns.md #4).
- Bind to a service singleton: `Pipewire.defaultAudioSink.audio.volume`, `Mpris.players`, …
