pragma Singleton

import Quickshell
import QtQuick

// One global clock. `pragma Singleton` + a Singleton {} root make `Time` reachable
// by name from any file (e.g. `Time.time` in ClockWidget.qml).
Singleton {
	property var date: new Date()

	// toLocaleTimeString keeps it locale-aware; re-evaluated when `date` changes.
	property string time: date.toLocaleTimeString(Qt.locale())

	Timer {
		interval: 1000
		running: true
		repeat: true
		onTriggered: date = new Date()
	}
}
