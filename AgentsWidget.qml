import Quickshell
import QtQuick
import QtQuick.Layouts

// Pills counting the hc agents per status (the block hides with none), with a hover card listing
// them: a row shows that agent in Herdr, the pill raises its window.
// shortcut: the card is as wide as its longest line, elided past ~360 px; upgrade when rows need more
Rectangle {
  id: root

  visible: Agents.count > 0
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

  onVisibleChanged: if (!visible) popup.visible = false

  RowLayout {
    id: row
    anchors.centerIn: parent
    spacing: 4

    Repeater {
      model: Agents.pillOrder

      Rectangle {
        readonly property var st: Agents.statuses[modelData]
        readonly property var rows: Agents.group(modelData)

        visible: rows.length > 0
        color: st.color
        radius: 9
        implicitWidth: label.implicitWidth + 12
        implicitHeight: 18

        Text {
          id: label
          anchors.centerIn: parent
          text: st.glyph + " " + rows.length
          color: "black"
          font { family: Theme.fontFamily; pixelSize: 12; bold: true }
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

      // keeps the card open while the pointer is over it (the rows sit above and keep their clicks)
      MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered: hideTimer.stop()
        onExited: hideTimer.restart()
      }

      ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        Repeater {
          model: Agents.cardOrder

          ColumnLayout {
            readonly property var st: Agents.statuses[modelData]
            readonly property var rows: Agents.group(modelData)

            visible: rows.length > 0
            spacing: 4

            RowLayout {
              spacing: 6

              Text {
                text: st.glyph
                color: st.color
                font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
              }

              Text {
                text: st.label
                color: Theme.textColor
                opacity: 0.6
                font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
              }

              Text {
                text: rows.length
                color: Theme.textColor
                opacity: 0.6
                font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
              }
            }

            Repeater {
              model: rows.length

              // a plain rectangle (not anchored inside the layout) so the click area can fill it
              Rectangle {
                readonly property var a: rows[index] ?? {}

                color: "transparent"
                implicitWidth: lines.implicitWidth
                implicitHeight: lines.implicitHeight
                opacity: mouse.containsMouse ? 0.6 : 1

                ColumnLayout {
                  id: lines
                  spacing: 2

                  RowLayout {
                    spacing: 8

                    Text {
                      text: a.address ?? ""
                      color: Theme.textColor
                      font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
                    }

                    Text {
                      text: (a.status?.app ?? "") + " \u00b7 " + (a.labels?.where ?? a.cwd ?? "")
                      color: Theme.textColor
                      opacity: 0.6
                      elide: Text.ElideRight
                      Layout.preferredWidth: Math.min(implicitWidth, 260)
                      font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                      text: Agents.elapsed(a.status_ms)
                      color: Theme.textColor
                      opacity: 0.6
                      font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
                    }
                  }

                  // only agents that say what they wait for (permission, question...) have this line
                  Text {
                    visible: !!a.status?.msg
                    text: (a.status?.kind ? a.status.kind + " \u00b7 " : "") + (a.status?.msg ?? "")
                    color: Theme.textColor
                    opacity: 0.6
                    elide: Text.ElideRight
                    Layout.preferredWidth: Math.min(implicitWidth, 336)
                    font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
                  }
                }

                MouseArea {
                  id: mouse
                  anchors.fill: parent
                  hoverEnabled: true
                  onClicked: {
                    popup.visible = false
                    Quickshell.execDetached(["sh", "-c", "herdr-app do agent.focus --terminal '" + a.address + "'; herdr-app"])
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onClicked: {
      popup.visible = false
      Quickshell.execDetached(["herdr-app"])
    }
    onEntered: { hideTimer.stop(); popup.visible = true }
    onExited: hideTimer.restart()
  }

  Timer {
    id: hideTimer
    interval: 200
    onTriggered: popup.visible = false
  }
}
