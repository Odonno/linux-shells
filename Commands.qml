pragma Singleton

import Quickshell
import QtQuick

Singleton {
  property string osName: "cachyos"

  Loader {
    id: loader
    source: `Commands.${osName}.qml`
  }

  readonly property var menu: loader.item?.menu ?? []
  readonly property var bluetooth: loader.item?.bluetooth ?? []
  readonly property var wifi: loader.item?.wifi ?? []
  readonly property var sound: loader.item?.sound ?? []
  readonly property var metrics: loader.item?.metrics ?? []
  readonly property var timeSelect: loader.item?.timeSelect ?? []
  readonly property var update: loader.item?.update ?? []
  readonly property var checkUpdates: loader.item?.checkUpdates ?? []
}
