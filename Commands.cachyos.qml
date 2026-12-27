import QtQuick

QtObject {
  readonly property list<string> menu:
    ["wofi", "--show", "drun"]

  // shortcut: bluetoothctl is a REPL (no BT GUI installed), install blueman and use ["blueman-manager"]
  readonly property list<string> bluetooth:
    ["ghostty", "-e", "bluetoothctl"]

  readonly property list<string> wifi:
    ["ghostty", "-e", "nmtui"]

  readonly property list<string> sound:
    ["pavucontrol"]

  readonly property list<string> metrics:
    ["ghostty", "-e", "btop"]

  // no polkit agent on this system, so sudo asks for the password inside the terminal
  readonly property list<string> timeSelect:
    ["ghostty", "-e", "sh", "-c", "tz=$(timedatectl list-timezones | wofi --dmenu -p Timezone); [ -n \"$tz\" ] && sudo timedatectl set-timezone \"$tz\""]

  readonly property list<string> update:
    ["ghostty", "--wait-after-command=true", "-e", "paru", "-Syu"]
}
