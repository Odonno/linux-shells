import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

// Now-playing pill for the MPRIS player named in Settings.musicPlayer, with a hover card
// (artwork, seek, shuffle/repeat, volume), everything tinted with the cover's dominant color.
// Click the pill to pin the card open; without a player the pill becomes its launcher.
Rectangle {
  id: root

  readonly property MprisPlayer player: {
    for (const p of Mpris.players.values)
      if (p.dbusName === Settings.musicPlayer)
        return p
    return null
  }

  readonly property bool hasTrack: !!player && player.trackTitle !== ""

  // artwork behind the current track: a local file, or the http(s) address apple-music-rust serves ("" when none)
  readonly property string artPath: {
    const url = player ? player.trackArtUrl : ""
    return url.startsWith("file://") ? decodeURIComponent(url.slice(7)) : url
  }

  // extractor output per artwork path or URL: "#rrggbb", "" for greyscale covers, undefined until extracted
  property var artColors: ({})

  // greyscale covers fall back to the theme accent, unknown ones to the bar color
  readonly property color songColor: {
    const c = artColors[artPath]
    if (c === undefined)
      return Theme.backgroundColor
    return c === "" ? Theme.primaryColor : c
  }

  property color songTextColor: {
    const hex = songColor.toString()
    const c = Colors.hexToRgb(hex.length === 9 ? "#" + hex.slice(3) : hex) // drop the #AARRGGBB alpha
    return (0.299 * c.r + 0.587 * c.g + 0.114 * c.b) / 255 > 0.6 ? "black" : "white"
  }

  // Pillow: most frequent saturated bucket of an 8-color quantization; "-" when the cover is greyscale
  readonly property string colorScript: `
import sys, colorsys, urllib.request
from PIL import Image
src = sys.argv[1]
im = Image.open(urllib.request.urlopen(src) if src.startswith("http") else src).convert("RGB").resize((64, 64))
q = im.quantize(colors=8)
pal = q.getpalette()
best, score = None, -1
for n, i in sorted(q.getcolors(), reverse=True):
    r, g, b = pal[3*i:3*i+3]
    s, v = colorsys.rgb_to_hsv(r/255, g/255, b/255)[1:]
    if s < 0.25 or v < 0.2:
        continue
    if n * s > score:
        best, score = (r, g, b), n * s
print(sys.argv[1], "-" if best is None else "#%02x%02x%02x" % best)
`

  // quickshell refreshes player.position only on events (seeks, property changes), so in between
  // it is advanced by the wall clock: right however long the card stayed hidden, and drift-free
  property real anchorPosition: 0
  property real anchorTime: 0
  property real trackPosition: 0
  // never show the elapsed time running past a report that has not arrived yet
  readonly property real elapsed: player && player.length > 0 ? Math.min(trackPosition, player.length) : trackPosition
  property var seenPlayer: null
  property bool pinned: false
  property real lastVolume: 1

  color: songColor
  radius: Theme.radius
  border.width: pinned ? 1 : 0
  border.color: songTextColor
  Layout.preferredWidth: row.implicitWidth + 16
  Layout.preferredHeight: 26

  Behavior on Layout.preferredWidth {
    NumberAnimation { duration: 300; easing.type: Easing.OutCirc }
  }

  Behavior on color {
    ColorAnimation { duration: 300; easing.type: Easing.InOutExpo }
  }

  Behavior on songTextColor {
    ColorAnimation { duration: 300; easing.type: Easing.InOutExpo }
  }

  // below the row so the buttons still get their clicks
  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onClicked: {
      if (!hasTrack) {
        if (player)
          raise()
        else
          Quickshell.execDetached(Settings.musicPlayerCommand)
        return
      }
      pinned = !pinned
      if (pinned)
        popup.visible = true
    }
    onEntered: { hideTimer.stop(); if (hasTrack) popup.visible = true }
    onExited: hideTimer.restart()
  }

  component Button: Rectangle {
    id: button
    property string glyph
    property bool active: true
    property bool on: true
    property bool pressed: false
    property real glyphSize: Theme.fontSize
    signal clicked()

    implicitWidth: glyphSize + 6
    implicitHeight: 26
    color: "transparent"

    Text {
      anchors.centerIn: parent
      text: button.glyph
      color: root.songTextColor
      // pressed 60 %, disabled 30 %, toggled off 60 %
      opacity: button.pressed ? 0.6 : !button.active ? 0.3 : button.on ? 1 : 0.6
      font { family: Theme.fontFamily; pixelSize: button.glyphSize; bold: true }
    }

    MouseArea {
      anchors.fill: parent
      enabled: button.active
      onPressed: button.pressed = true
      onReleased: button.pressed = false
      onExited: button.pressed = false
      onClicked: button.clicked()
    }
  }

  // thin seek/volume bar: click or drag to move
  component Slider: Item {
    id: bar
    property real value: 0
    property real maximum: 1
    property bool active: true
    signal moved(real v)

    implicitHeight: 14

    function setFrom(x) {
      moved(Math.min(1, Math.max(0, x / width)) * maximum)
    }

    Rectangle {
      id: track
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width
      height: 4
      radius: 2
      color: root.songTextColor
      opacity: 0.25
    }

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      width: track.width * Math.min(1, maximum > 0 ? value / maximum : 0)
      height: 4
      radius: 2
      color: root.songTextColor
    }

    MouseArea {
      anchors.fill: parent
      enabled: bar.active && bar.maximum > 0
      onPressed: mouse => bar.setFrom(mouse.x)
      onPositionChanged: mouse => { if (pressed) bar.setFrom(mouse.x) }
    }
  }

  RowLayout {
    id: row
    anchors.centerIn: parent
    spacing: 8

    // launcher state: nothing to show, a click opens the player
    Text {
      visible: !root.hasTrack
      text: "\uf001"
      color: root.songTextColor
      font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
    }

    Text {
      visible: root.hasTrack
      // elide needs a width: cap it, the full implicitWidth is what the layout shrinks from
      Layout.preferredWidth: Math.min(implicitWidth, 180)
      text: player ? player.trackTitle : ""
      elide: Text.ElideRight
      color: root.songTextColor
      font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
    }

    Button { visible: root.hasTrack; glyph: "\uf048"; active: player ? player.canGoPrevious : false; onClicked: player.previous() }
    Button { visible: root.hasTrack; glyph: player && player.isPlaying ? "\uf04c" : "\uf04b"; active: player ? player.canTogglePlaying : false; onClicked: player.togglePlaying() }
    Button { visible: root.hasTrack; glyph: "\uf051"; active: player ? player.canGoNext : false; onClicked: player.next() }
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
      color: root.songColor
      radius: Theme.radius
      // unfold from under the pill
      opacity: popup.visible ? 1 : 0
      scale: popup.visible ? 1 : 0.96
      transformOrigin: Item.Top

      Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
      Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
      Behavior on color { ColorAnimation { duration: 300; easing.type: Easing.InOutExpo } }

      // keeps the card open while the pointer is over it (controls sit above and still get their clicks)
      MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered: hideTimer.stop()
        onExited: hideTimer.restart()
      }

      RowLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 12
        spacing: 16

        ClippingRectangle {
          // square, as tall as the controls column
          Layout.preferredWidth: column.implicitHeight
          Layout.preferredHeight: column.implicitHeight
          radius: Theme.radius

          Image {
            anchors.fill: parent
            source: root.player ? root.player.trackArtUrl : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
          }

          MouseArea { anchors.fill: parent; onClicked: root.raise() }
        }

        ColumnLayout {
          id: column
          Layout.minimumWidth: 240
          spacing: 2

          Text {
            Layout.preferredWidth: Math.min(implicitWidth, 240)
            text: root.player ? root.player.trackTitle : ""
            elide: Text.ElideRight
            color: root.songTextColor
            font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }

            MouseArea { anchors.fill: parent; onClicked: root.raise() }
          }

          Text {
            Layout.preferredWidth: Math.min(implicitWidth, 240)
            text: root.player ? root.player.trackArtist : ""
            elide: Text.ElideRight
            opacity: 0.8
            color: root.songTextColor
            font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
          }

          Text {
            Layout.preferredWidth: Math.min(implicitWidth, 240)
            text: root.player ? root.player.trackAlbum : ""
            elide: Text.ElideRight
            opacity: 0.6
            color: root.songTextColor
            font { family: Theme.fontFamily; pixelSize: Theme.fontSize; bold: true }
          }

          RowLayout {
            Layout.topMargin: 6
            Layout.fillWidth: true
            spacing: 8
            visible: root.player && root.player.lengthSupported && root.player.length > 0

            Text {
              text: fmtTime(elapsed)
              color: root.songTextColor
              opacity: 0.8
              font { family: Theme.fontFamily; pixelSize: 11; bold: true }
            }

            Slider {
              Layout.fillWidth: true
              value: elapsed
              maximum: root.player ? root.player.length : 0
              active: root.player && root.player.canSeek
              onMoved: v => seekTo(v)
            }

            Text {
              text: root.player ? fmtTime(root.player.length) : ""
              color: root.songTextColor
              opacity: 0.8
              font { family: Theme.fontFamily; pixelSize: 11; bold: true }
            }
          }

          RowLayout {
            Layout.topMargin: 6
            Layout.alignment: Qt.AlignHCenter
            spacing: 12

            Button {
              implicitHeight: 22
              glyphSize: 14
              visible: root.player && root.player.shuffleSupported
              glyph: "\uf074"
              active: root.player && root.player.canControl && root.player.shuffleSupported
              on: root.player && root.player.shuffle
              onClicked: root.player.shuffle = !root.player.shuffle
            }
            Button { implicitHeight: 22; glyphSize: 18; glyph: "\uf048"; active: root.player ? root.player.canGoPrevious : false; onClicked: root.player.previous() }
            Button { implicitHeight: 22; glyphSize: 22; glyph: root.player && root.player.isPlaying ? "\uf04c" : "\uf04b"; active: root.player ? root.player.canTogglePlaying : false; onClicked: root.player.togglePlaying() }
            Button { implicitHeight: 22; glyphSize: 18; glyph: "\uf051"; active: root.player ? root.player.canGoNext : false; onClicked: root.player.next() }
            Button {
              implicitHeight: 22
              glyphSize: 14
              visible: root.player && root.player.loopSupported
              // off / repeat all / repeat one
              glyph: root.player && root.player.loopState === MprisLoopState.Track ? "\uf365" : "\uf363"
              active: root.player && root.player.canControl && root.player.loopSupported
              on: root.player && root.player.loopState !== MprisLoopState.None
              onClicked: root.player.loopState = root.player.loopState === MprisLoopState.None ? MprisLoopState.Playlist
                : root.player.loopState === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None
            }
          }

          RowLayout {
            Layout.topMargin: 6
            Layout.fillWidth: true
            spacing: 8
            visible: root.player && root.player.volumeSupported

            Button {
              implicitHeight: 14
              glyphSize: 12
              glyph: root.player && root.player.volume > 0 ? (root.player.volume < 0.5 ? "\uf027" : "\uf028") : "\uf026"
              active: root.player && root.player.canControl
              onClicked: toggleMute()
            }

            Slider {
              Layout.fillWidth: true
              value: root.player ? root.player.volume : 0
              active: root.player && root.player.canControl
              onMoved: v => {
                root.player.volume = v
                if (v > 0)
                  lastVolume = v
              }
            }
          }
        }
      }
    }
  }

  Process {
    id: colorProc
    stdout: StdioCollector {
      onStreamFinished: {
        const i = text.lastIndexOf(" ")
        const color = text.slice(i + 1).trim()
        if (i < 0 || !color)
          return
        const colors = Object.assign({}, root.artColors)
        colors[text.slice(0, i)] = color === "-" ? "" : color
        root.artColors = colors
      }
    }
  }

  Timer {
    id: hideTimer
    interval: 200
    onTriggered: if (!pinned) popup.visible = false
  }

  // refresh the display every second while the card shows; also at once when it opens
  Timer {
    interval: 1000
    running: root.hasTrack && root.player.isPlaying && popup.visible
    repeat: true
    triggeredOnStart: true
    onTriggered: root.trackPosition = root.livePosition()
  }

  Connections {
    target: root.player
    // a seek, or a track start at 0: the reported position is fresh here (own seeks anchor at once)
    function onPositionChanged() { root.anchor(root.player.position) }
    function onTrackChanged() { root.anchor(0) }
    // pausing freezes the live value; resuming must not count the pause
    function onIsPlayingChanged() { root.anchor(root.player.isPlaying ? root.trackPosition : root.livePosition()) }
  }

  onPlayerChanged: {
    if (!player)
      anchor(0)
    else if (player !== seenPlayer) { // first sighting: the reported position is still fresh
      seenPlayer = player
      anchor(player.position)
    }
  }

  onArtPathChanged: extractColor()

  onHasTrackChanged: if (!hasTrack) { popup.visible = false; pinned = false }

  // exec() stops a still running extraction, so a quick track change cannot misattribute a color
  function extractColor() {
    if (artPath && artColors[artPath] === undefined)
      colorProc.exec(["python3", "-c", colorScript, artPath])
  }

  // straight to the bus: quickshell caches canRaise, which apple-music-rust only sets while hidden and
  // never signals, so player.raise() would refuse; the app's own Raise is a no-op when already visible
  function raise() {
    if (player)
      Quickshell.execDetached(["busctl", "--user", "call", Settings.musicPlayer, "/org/mpris/MediaPlayer2", "org.mpris.MediaPlayer2", "Raise"])
  }

  function seekTo(sec) {
    if (!player || !player.canSeek)
      return
    if (player.positionSupported)
      player.position = sec
    else
      player.seek(sec - livePosition())
    anchor(sec)
  }

  // the position is pos now; livePosition() gives the current one while playing
  function anchor(pos) {
    anchorPosition = pos
    anchorTime = Date.now()
    trackPosition = pos
  }

  // at the song's speed: Rate is apple-music-rust's sped-up / slowed setting
  function livePosition() {
    return anchorPosition + (Date.now() - anchorTime) / 1000 * (player ? player.rate : 1)
  }

  function toggleMute() {
    if (!player || !player.canControl || !player.volumeSupported)
      return
    if (player.volume > 0) {
      lastVolume = player.volume
      player.volume = 0
    } else {
      player.volume = lastVolume || 0.5
    }
  }

  function fmtTime(sec) {
    const s = Math.max(0, Math.floor(sec))
    const h = Math.floor(s / 3600)
    const m = Math.floor(s / 60) % 60
    return (h ? h + ":" + String(m).padStart(2, "0") : m) + ":" + String(s % 60).padStart(2, "0")
  }
}
