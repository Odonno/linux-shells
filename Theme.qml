pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  readonly property string fontFamily: "JetBrainsMono Nerd Font"
  readonly property int fontSize: 13
  readonly property int radius: 8
  readonly property string backgroundColor: "black"
  readonly property string textColor: "white"
  property string primaryColor: "cyan"
  readonly property string inactiveColor: "#444b6a"

  Process {
    id: syncPrimaryColorProc
    running: true
    command: ["hyprctl", "getoption", "general:col.active_border"]
    stdout: StdioCollector {
      onStreamFinished: {
        // Hyprland 0.55+: "gradient data: ee33ccff ee00ff99 45deg"; older: "custom type: ee33ccff". Hex is #AARRGGBB.
        const m = this.text.match(/(?:gradient data|custom type):\s+([0-9a-f]{8})/)
        if (m) primaryColor = "#" + m[1]
      }
    }
    Component.onCompleted: running = true
  }

  function syncHyprland() {
    syncPrimaryColorProc.running = true
  }
}