import Quickshell
import QtQuick

// Per-monitor bar. One PanelWindow is created per screen via Variants.
// State that must outlive a single window instance lives on this Scope (or a singleton).
Scope {
	id: root

	Variants {
		model: Quickshell.screens

		PanelWindow {
			property var modelData
			screen: modelData

			anchors {
				top: true
				left: true
				right: true
			}

			height: 30
			color: "#1e1e2e"

			ClockWidget {
				anchors.centerIn: parent
			}
		}
	}
}
