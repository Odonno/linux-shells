import QtQuick

QtObject {
  readonly property list<string> menu:
    ["omarchy-menu"]

  readonly property list<string> bluetooth:
    ["omarchy-launch-bluetooth"]

  readonly property list<string> wifi:
    ["omarchy-launch-wifi"]

  readonly property list<string> sound:
    ["omarchy-launch-or-focus-tui", "wiremix"]

  readonly property list<string> metrics:
    ["omarchy-launch-or-focus-tui", "btop"]

  readonly property list<string> timeSelect:
    ["omarchy-launch-floating-terminal-with-presentation", "omarchy-tz-select"]

  readonly property list<string> update:
    ["omarchy-launch-floating-terminal-with-presentation", "omarchy-update"]

  readonly property list<string> checkUpdates:
    ["omarchy-update-available"]
}