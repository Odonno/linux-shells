pragma Singleton

import Quickshell
import QtQuick

Singleton {
  property string osName: "omarchy"

  Loader {
    id: loader
    source: {
      switch (osName) {
        case "omarchy":
          return "Commands.omarchy.qml"
        default:
          return "Commands.omarchy.qml" // no default?
      }
    }
  }

  readonly property var menu: loader.item?.bluetooth ?? []
  readonly property var bluetooth: loader.item?.bluetooth ?? []
  readonly property var wifi: loader.item?.wifi ?? []
  readonly property var sound: loader.item?.sound ?? []
  readonly property var metrics: loader.item?.metrics ?? []
  readonly property var timeSelect: loader.item?.timeSelect ?? []
  readonly property var update: loader.item?.update ?? []
  readonly property var checkUpdates: loader.item?.checkUpdates ?? []
}