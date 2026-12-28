import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

Rectangle {
  id: root

  // like the weather pill: hidden until the first successful fetch
  visible: Quotas.loaded

  color: Theme.backgroundColor
  radius: Theme.radius
  Layout.preferredWidth: row.implicitWidth + 16
  Layout.preferredHeight: 26

  Behavior on Layout.preferredWidth {
    NumberAnimation {
      duration: 300
      easing.type: Easing.OutCirc
    }
  }

  RowLayout {
    id: row
    anchors.centerIn: parent
    spacing: 10

    Repeater {
      model: Quotas.windows.length

      RowLayout {
        readonly property var w: Quotas.windows[index] ?? {}
        spacing: 5

        QuotaRing {
          percent: w.percent ?? 0

          Text {
            anchors.centerIn: parent
            text: w.label ?? ""
            color: Theme.textColor
            opacity: 0.6
            font { family: Theme.fontFamily; pixelSize: 8; bold: true }
          }
        }

        Text {
          text: Math.round(w.percent ?? 0) + "%"
          color: Theme.textColor
          font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
        }
      }
    }
  }

  // hover card floating 6px below the pill, right-aligned with it
  PopupWindow {
    id: popup
    anchor.item: root
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Left
    anchor.adjustment: PopupAdjustment.FlipX | PopupAdjustment.SlideX
    visible: false
    color: "transparent"
    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight + 6

    Rectangle {
      id: card
      anchors.right: parent.right
      anchors.bottom: parent.bottom
      implicitWidth: content.implicitWidth + 24
      implicitHeight: content.implicitHeight + 24
      color: Theme.backgroundColor
      radius: Theme.radius
      // float in: fade + unfold from under the pill
      opacity: popup.visible ? 1 : 0
      scale: popup.visible ? 1 : 0.96
      transformOrigin: Item.Top

      Behavior on opacity {
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
      }

      Behavior on scale {
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
      }

      ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        Text {
          Layout.bottomMargin: 4
          text: "Z.ai" + (Quotas.level ? " " + Quotas.level : "")
          color: Theme.textColor
          opacity: 0.6
          font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
        }

        Repeater {
          model: Quotas.windows.length

          RowLayout {
            readonly property var w: Quotas.windows[index] ?? {}
            readonly property string resets: Quotas.countdown((w.resetsAt ?? 0) - Quotas.now.getTime())
            spacing: 12

            QuotaRing {
              size: 34
              percent: w.percent ?? 0

              Column {
                anchors.centerIn: parent

                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  text: w.label ?? ""
                  color: Theme.textColor
                  opacity: 0.6
                  font { family: Theme.fontFamily; pixelSize: 8; bold: true }
                }

                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  text: Math.round(w.percent ?? 0) + "%"
                  color: Theme.textColor
                  font { family: Theme.fontFamily; pixelSize: 11; bold: true }
                }
              }
            }

            ColumnLayout {
              spacing: 2

              Text {
                visible: w.limit > 0
                text: w.used + " / " + w.limit
                color: Theme.textColor
                font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
              }

              Text {
                visible: !!resets
                text: "resets in " + resets
                color: Theme.textColor
                opacity: 0.6
                font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
              }
            }
          }
        }
      }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    onEntered: { hideTimer.stop(); popup.visible = true }
    onExited: hideTimer.restart()
  }

  Timer {
    id: hideTimer
    interval: 200
    onTriggered: popup.visible = false
  }
}
