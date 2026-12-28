import Quickshell
import QtQuick
import QtQuick.Shapes

// ring gauge: faint track + colored arc from 12 o'clock; children are layered on top
Item {
  property real percent: 0
  property int size: 22
  readonly property int stroke: 3
  readonly property color usageColor: percent >= 85 ? "#ff4444" : percent >= 60 ? "#ffbb00" : Theme.primaryColor

  implicitWidth: size
  implicitHeight: size

  Rectangle {
    anchors.fill: parent
    radius: width / 2
    color: "transparent"
    border.color: Theme.textColor
    border.width: stroke
    opacity: 0.15
  }

  Shape {
    anchors.fill: parent

    ShapePath {
      strokeWidth: stroke
      capStyle: ShapePath.RoundCap
      fillColor: "transparent"
      strokeColor: usageColor

      Behavior on strokeColor {
        ColorAnimation { duration: 300; easing.type: Easing.InOutExpo }
      }

      PathAngleArc {
        centerX: size / 2
        centerY: size / 2
        radiusX: (size - stroke) / 2
        radiusY: (size - stroke) / 2
        startAngle: -90
        sweepAngle: 360 * Math.min(100, percent) / 100

        Behavior on sweepAngle {
          NumberAnimation { duration: 300; easing.type: Easing.OutCirc }
        }
      }
    }
  }
}
