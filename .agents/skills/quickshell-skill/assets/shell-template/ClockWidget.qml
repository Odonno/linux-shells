import QtQuick

// A reusable widget. It reads the Time singleton directly, so the bar doesn't
// need to thread the value in. (See references/patterns.md #2.)
Text {
	color: "#cdd6f4"
	font.weight: Font.DemiBold

	text: Time.time
}
