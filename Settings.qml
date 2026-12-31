pragma Singleton

import Quickshell
import QtQuick

Singleton {
  // MPRIS bus name of the player the music widget controls (see `busctl --user list | grep mpris`).
  property string musicPlayer: "org.mpris.MediaPlayer2.apple_music_rust"
  // launched when that player is not running and the pill is clicked
  property list<string> musicPlayerCommand: ["apple-music-rust"]
}
