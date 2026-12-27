# Quickshell Type Reference

Generated from the quickshell type data. Types are grouped by module. Each type lists its import line, supertype, flags (singleton / uncreatable / enum / default property), properties, signals, functions and enum variants.

Singletons are accessed by name without creating an instance (e.g. `Quickshell.screens`, `Pipewire.defaultAudioSink`). `uncreatable` types are instantiated only by quickshell and handed to you (e.g. `ShellScreen`, `DesktopEntry`); do not construct them in QML.

## Module index

- **Quickshell** — Core Quickshell types
- **Quickshell.Bluetooth** — Bluetooth API
- **Quickshell.DBusMenu** — Types related to DBusMenu (used in system tray)
- **Quickshell.Hyprland** — Hyprland specific Quickshell types
- **Quickshell.I3** — I3 specific Quickshell types
- **Quickshell.Io** — Io types
- **Quickshell.Networking** — Network API
- **Quickshell.Services.Greetd** — Greetd integration
- **Quickshell.Services.Mpris** — Mpris Service
- **Quickshell.Services.Notifications** — Types for implementing a notification daemon
- **Quickshell.Services.Pam** — Pam authentication
- **Quickshell.Services.Pipewire** — Pipewire API
- **Quickshell.Services.Polkit** — Polkit Agent
- **Quickshell.Services.SystemTray** — Types for implementing a system tray
- **Quickshell.Services.UPower** — UPower Service
- **Quickshell.Wayland** — Wayland specific Quickshell types
- **Quickshell.Widgets** — Bundled widgets
- **Quickshell.WindowManager** — Window manager interface


---

## Quickshell

### `BoundComponent`
*import Quickshell* : `Item`

Component loader that allows setting initial properties.

**Properties:**
- `implicitHeight`: `real` *[readonly]*
- `item`: `QtObject` *[readonly]*

  The loaded component. Will be null until it has finished loading.
- `source`: `string`

  The source to load, as a Url.
- `implicitWidth`: `real` *[readonly]*
- `sourceComponent`: `Component`

  The source to load, as a Component.
- `bindValues`: `bool`

  If property values should be bound after they are initially set. Defaults to `true`.

**Details:**

```
Component loader that allows setting initial properties, primarily useful for
escaping cyclic dependency errors.

Properties defined on the BoundComponent will be applied to its loaded component,
including required properties, and will remain reactive. Functions created with
the names of signal handlers will also be attached to signals of the loaded component.

```qml {filename="MyComponent.qml"}
MouseArea {
  required property color color;
  width: 100
  height: 100

  Rectangle {
    anchors.fill: parent
    color: parent.color
  }
}
```

```qml
BoundComponent {
  source: "MyComponent.qml"

  // this is the same as assigning to `color` on MyComponent if loaded normally.
  property color color: "red";

  // this will be triggered when the `clicked` signal from the MouseArea is sent.
  function onClicked() {
    color = "blue";
  }
}
```
```

### `ColorQuantizer`
*import Quickshell* : `QtObject`

Color Quantization Utility

**Properties:**
- `imageRect`: `rect`

  Rectangle that the source image is cropped to.
  
  Can be set to `undefined` to reset.
- `rescaleSize`: `real`

  The size to rescale the image to, when rescaleSize is 0 then no scaling will be done.
  > [!NOTE]
  > Results from color quantization doesn't suffer much when rescaling, it's
  > recommended to rescale, otherwise the quantization process will take much longer.
- `colors`: `list&lt;`color`&gt;` *[readonly]*

  Access the colors resulting from the color quantization performed.
  > [!NOTE]
  > The amount of colors returned from the quantization is determined by
  > the property depth, specifically 2ⁿ where n is the depth.
- `source`: `unknown`

  Path to the image you'd like to run the color quantization on.
- `depth`: `real`

  Max depth for the color quantization. Each level of depth represents another
  binary split of the color space

**Details:**

```
A color quantization utility used for getting prevalent colors in an image, by
averaging out the image's color data recursively.

#### Example
```qml
ColorQuantizer {
  id: colorQuantizer
  source: Qt.resolvedUrl("./yourImage.png")
  depth: 3 // Will produce 8 colors (2³)
  rescaleSize: 64 // Rescale to 64x64 for faster processing
}
```
```

### `DesktopAction`
*import Quickshell* : `QtObject` *[uncreatable]*

**Properties:**
- `command`: `list&lt;`string`&gt;`

  The parsed `Exec` command in the action.
  
  The entry can be run with `Quickshell.DesktopAction.execute()`, or by using this command in
  `Quickshell.Quickshell.execDetached()` or `Quickshell.Io.Process`.
  If used in `execDetached` or a `Process`, `Quickshell.DesktopEntry.workingDirectory` should also be passed to
  the invoked process.
  
  > [!NOTE]
  > The provided command does not invoke a terminal even if `Quickshell.DesktopAction.runInTerminal` is true.
- `icon`: `string`
- `name`: `string`
- `execString`: `string`

  The raw `Exec` string from the action.
  
  > [!WARNING]
  > This cannot be reliably run as a command. See `Quickshell.DesktopAction.command` for one you can run.
- `id`: `string` *[readonly]*

**Functions:**
- `void` `execute()`

  Run the application. Currently ignores `Quickshell.DesktopEntry.runInTerminal` and field codes.
  
  This is equivalent to calling `Quickshell.Quickshell.execDetached()` with `Quickshell.DesktopAction.command`
  and `Quickshell.DesktopEntry.workingDirectory`.

**Details:**

```
An action of a `Quickshell.DesktopEntry`.
```

### `DesktopEntries`
*import Quickshell* : `QtObject` *[singleton]*

Desktop entry index.

**Properties:**
- `applications`: `Quickshell.ObjectModel&lt;`Quickshell.DesktopEntry`&gt;` *[readonly]*

  All desktop entries of type Application that are not Hidden or NoDisplay.

**Signals:**
- `applicationsChanged()`

**Functions:**
- `Quickshell.DesktopEntry` `byId(`id`: `string`)`

  Look up a desktop entry by name. Includes NoDisplay entries. May return null.
  
  While this function requires an exact match, `Quickshell.DesktopEntries.heuristicLookup()` will correctly
  find an entry more often and is generally more useful.
- `Quickshell.DesktopEntry` `heuristicLookup(`name`: `string`)`

  Look up a desktop entry by name using heuristics. Unlike `Quickshell.DesktopEntries.byId()`,
  if no exact matches are found this function will try to guess - potentially incorrectly.
  May return null.

**Details:**

```
Index of desktop entries according to the [desktop entry specification].

Primarily useful for looking up icons and metadata from an id, as there is
currently no mechanism for usage based sorting of entries and other launcher niceties.

[desktop entry specification]: https://specifications.freedesktop.org/desktop-entry-spec/latest/
```

### `DesktopEntry`
*import Quickshell* : `QtObject` *[uncreatable]*

**Properties:**
- `name`: `string`
- `runInTerminal`: `bool`

  If the application should run in a terminal.
- `categories`: `list&lt;`string`&gt;`
- `genericName`: `string`

  Short description of the application, such as "Web Browser". May be empty.
- `actions`: `list&lt;`Quickshell.DesktopAction`&gt;` *[readonly]*
- `execString`: `string`

  The raw `Exec` string from the desktop entry.
  
  > [!WARNING]
  > This cannot be reliably run as a command. See `Quickshell.DesktopEntry.command` for one you can run.
- `noDisplay`: `bool`

  If true, this application should not be displayed in menus and launchers.
- `id`: `string` *[readonly]*
- `startupClass`: `string`

  Initial class or app id the app intends to use. May be useful for matching running apps
  to desktop entries.
- `comment`: `string`

  Long description of the application, such as "View websites on the internet". May be empty.
- `icon`: `string`

  Name of the icon associated with this application. May be empty.
- `workingDirectory`: `string`

  The working directory to execute from.
- `keywords`: `list&lt;`string`&gt;`
- `command`: `list&lt;`string`&gt;`

  The parsed `Exec` command in the desktop entry.
  
  The entry can be run with `Quickshell.DesktopEntry.execute()`, or by using this command in
  `Quickshell.Quickshell.execDetached()` or `Quickshell.Io.Process`.
  If used in `execDetached` or a `Process`, `Quickshell.DesktopEntry.workingDirectory` should also be passed to
  the invoked process. See `Quickshell.DesktopEntry.execute()` for details.
  
  > [!NOTE]
  > The provided command does not invoke a terminal even if `Quickshell.DesktopEntry.runInTerminal` is true.

**Functions:**
- `void` `execute()`

  Run the application. Currently ignores `Quickshell.DesktopEntry.runInTerminal` and field codes.
  
  This is equivalent to calling `Quickshell.Quickshell.execDetached()` with `Quickshell.DesktopEntry.command`
  and `Quickshell.DesktopEntry.workingDirectory` as shown below:
  
  ```qml
  Quickshell.execDetached({
    command: desktopEntry.command,
    workingDirectory: desktopEntry.workingDirectory,
  });
  ```

**Details:**

```
A desktop entry. See `Quickshell.DesktopEntries` for details.
```

### `EasingCurve`
*import Quickshell* : `QtObject`

Easing curve.

**Properties:**
- `curve`: `Quickshell.EasingCurve`

  Easing curve settings. Works exactly the same as
  [PropertyAnimation.easing](https://doc.qt.io/qt-6/qml-qtquick-propertyanimation.html#easing-prop).

**Functions:**
- `real` `interpolate(`x`: `real`, `a`: `real`, `b`: `real`)`

  Interpolates between two values using the given X coordinate.
- `point` `interpolate(`x`: `real`, `a`: `point`, `b`: `point`)`

  Interpolates between two points using the given X coordinate.
- `rect` `interpolate(`x`: `real`, `a`: `rect`, `b`: `rect`)`

  Interpolates two rects using the given X coordinate.
- `real` `valueAt(`x`: `real`)`

  Returns the Y value for the given X value on the curve
  from 0.0 to 1.0.

**Details:**

```
Directly accessible easing curve as used in property animations.
```

### `Edges`
*import Quickshell*

Top Left Right Bottom flags.

**Variants:**
- `Right`
- `Bottom`
- `None`
- `Top`
- `Left`

**Details:**

```
Edge flags can be combined with the `|` operator.
```

### `ElapsedTimer`
*import Quickshell* : `QtObject`

Measures time between events

**Functions:**
- `real` `elapsed()`

  Return the number of seconds since the timer was last
  started or restarted, with nanosecond precision.
- `int` `elapsedMs()`

  Return the number of milliseconds since the timer was last
  started or restarted.
- `int` `elapsedNs()`

  Return the number of nanoseconds since the timer was last
  started or restarted.
- `real` `restart()`

  Restart the timer, returning the number of seconds since
  the timer was last started or restarted, with nanosecond precision.
- `int` `restartMs()`

  Restart the timer, returning the number of milliseconds since
  the timer was last started or restarted.
- `int` `restartNs()`

  Restart the timer, returning the number of nanoseconds since
  the timer was last started or restarted.

**Details:**

```
The ElapsedTimer measures time since its last restart, and is useful
for determining the time between events that don't supply it.
```

### `ExclusionMode`
*import Quickshell*

Panel exclusion mode

**Variants:**
- `Auto` — Decide the exclusion zone based on the window dimensions and anchors.
- `Normal` — Respect the exclusion zone of other shell layers and optionally set one
- `Ignore` — Ignore exclusion zones of other shell layers. You cannot set an exclusion zone in this mode.

**Details:**

```
See `Quickshell.PanelWindow.exclusionMode`.
```

### `FloatingWindow`
*import Quickshell* : `Quickshell.QsWindow`

Standard toplevel operating system window that looks like any other application.

**Properties:**
- `minimized`: `bool`

  Whether the window is currently minimized.
- `fullscreen`: `bool`

  Whether the window is currently fullscreen.
- `maximumSize`: `size`

  Maximum window size given to the window system.
- `minimumSize`: `size`

  Minimum window size given to the window system.
- `maximized`: `bool`

  Whether the window is currently maximized.
- `parentWindow`: `QtObject`

  The parent window of this window. Setting this makes the window a child of the parent,
  which affects window stacking behavior.
  
  > [!NOTE]
  > This property cannot be changed after the window is visible.
- `title`: `string`

  Window title.

**Functions:**
- `bool` `startSystemMove()`

  Start a system move operation. Must be called during a pointer press/drag.
- `bool` `startSystemResize(`edges`: `unknown`)`

  Start a system resize operation. Must be called during a pointer press/drag.

### `Intersection`
*import Quickshell*

Intersection strategy for Regions.

**Variants:**
- `Xor` — Create an intersection of this region and the other, leaving only
- `Combine` — Combine this region, leaving a union of this and the other region. (opposite of `Subtract`)
- `Subtract` — Subtract this region, cutting this region out of the other. (opposite of `Combine`)
- `Intersect` — Create an intersection of this region and the other, leaving only

**Details:**

```
See `Quickshell.Region.intersection`.
```

### `LazyLoader`
*import Quickshell* : `Quickshell.Reloadable`

Asynchronous component loader.

**Properties:**
- `active`: `bool`

  If the component is fully loaded.
  
  Setting this property to `true` will force the component to load to completion,
  blocking the UI, and setting it to `false` will destroy the component, requiring
  it to be loaded again.
  
  See also: `Quickshell.LazyLoader.activeAsync`.
- `activeAsync`: `bool`

  If the component is fully loaded.
  
  Setting this property to true will asynchronously load the component similarly to
  `Quickshell.LazyLoader.loading`. Reading it or setting it to false will behanve
  the same as `Quickshell.LazyLoader.active`.
- `loading`: `bool`

  If the loader is actively loading.
  
  If the component is not loaded, setting this property to true will start
  loading it asynchronously. If the component is already loaded, setting
  this property has no effect.
  
  See also: `Quickshell.LazyLoader.activeAsync`.
- `component`: `Component` *[default]*

  The component to load. Mutually exclusive to `Quickshell.LazyLoader.source`.
- `item`: `QtObject` *[readonly]*

  The fully loaded item if the loader is `Quickshell.LazyLoader.loading` or `Quickshell.LazyLoader.active`, or `null`
  if neither `Quickshell.LazyLoader.loading` nor `Quickshell.LazyLoader.active`.
  
  Note that the item is owned by the LazyLoader, and destroying the LazyLoader
  will destroy the item.
  
  > [!WARNING]
  > If you access the `item` of a loader that is currently loading,
  > it will block as if you had set `active` to true immediately beforehand.
  >
  > You can instead set `Quickshell.LazyLoader.loading` and listen to `Quickshell.LazyLoader.activeChanged()` signal to
  > ensure loading happens asynchronously.
- `source`: `string`

  The URI to load the component from. Mutually exclusive to `Quickshell.LazyLoader.component`.

**Details:**

```
The LazyLoader can be used to prepare components that don't need to be
created immediately, such as windows that aren't visible until triggered
by another action. It works on creating the component in the gaps between
frame rendering to prevent blocking the interface thread.
It can also be used to preserve memory by loading components only
when you need them and unloading them afterward.

Note that when reloading the UI due to changes, lazy loaders will always
load synchronously so windows can be reused.

#### Example
The following example creates a PopupWindow asynchronously as the bar loads.
This means the bar can be shown onscreen before the popup is ready, however
trying to show the popup before it has finished loading in the background
will cause the UI thread to block.

```qml
import QtQuick
import QtQuick.Controls
import Quickshell

ShellRoot {
  PanelWindow {
    id: window
    height: 50

    anchors {
      bottom: true
      left: true
      right: true
    }

    LazyLoader {
      id: popupLoader

      // start loading immediately
      loading: true

      // this window will be loaded in the background during spare
      // frame time unless active is set to true, where it will be
      // loaded in the foreground
      PopupWindow {
        // position the popup above the button
        parentWindow: window
        relativeX: window.width / 2 - width / 2
        relativeY: -height

        // some heavy component here

        width: 200
        height: 200
      }
    }

    Button {
      anchors.centerIn: parent
      text: "show popup"

      // accessing popupLoader.item will force the loader to
      // finish loading on the UI thread if it isn't finished yet.
      onClicked: popupLoader.item.visible = !popupLoader.item.visible
    }
  }
}
```

> [!WARNING]
> Components that internally load other components must explicitly
> support asynchronous loading to avoid blocking.
>
> Notably, `Quickshell.Variants` does not corrently support asynchronous
> loading, meaning using it inside a LazyLoader will block similarly to not
> having a loader to start with.
```

### `ObjectModel`
*import Quickshell* *[uncreatable]*

View into a list of objets

**Properties:**
- `values`: `list&lt;`QtObject`&gt;` *[readonly]*

  The content of the object model, as a QML list.
  The values of this property will always be of the type of the model.

**Signals:**
- `objectRemovedPost(`object`: `QtObject`, `index`: `int`)`

  Sent immediately after an object is removed from the list.
- `objectRemovedPre(`object`: `QtObject`, `index`: `int`)`

  Sent immediately before an object is removed from the list.
- `objectInsertedPost(`object`: `QtObject`, `index`: `int`)`

  Sent immediately after an object is inserted into the list.
- `objectInsertedPre(`object`: `QtObject`, `index`: `int`)`

  Sent immediately before an object is inserted into the list.

**Functions:**
- `int` `indexOf()`

**Details:**

```
Typed view into a list of objects.

An ObjectModel works as a QML [Data Model], allowing efficient interaction with
components that act on models. It has a single role named `modelData`, to match the
behavior of lists.
The same information contained in the list model is available as a normal list
via the `values` property.

#### Differences from a list
Unlike with a list, the following property binding will never be updated when `model[3]` changes.
```qml
// will not update reactively
property var foo: model[3]
```

You can work around this limitation using the `Quickshell.ObjectModel.values` property of the model to view it as a list.
```qml
// will update reactively
property var foo: model.values[3]
```

[Data Model]: https://doc.qt.io/qt-6/qtquick-modelviewsdata-modelview.html#qml-data-models
```

### `PanelWindow`
*import Quickshell* : `Quickshell.QsWindow`

Decorationless window attached to screen edges by anchors.

**Properties:**
- `anchors.bottom`: `bool`  
`anchors.right`: `bool`  
`anchors.left`: `bool`  
`anchors.top`: `bool`

  Anchors attach a shell window to the sides of the screen.
  By default all anchors are disabled to avoid blocking the entire screen due to a misconfiguration.
  
  > [!NOTE]
  > When two opposite anchors are attached at the same time, the corresponding dimension
  > (width or height) will be forced to equal the screen width/height.
  > Margins can be used to create anchored windows that are also disconnected from the monitor sides.
- `exclusionMode`: `Quickshell.ExclusionMode`

  Defaults to `ExclusionMode.Auto`.
- `focusable`: `bool`

  If the panel should accept keyboard focus. Defaults to false.
  
  Note: On Wayland this property corresponds to `Quickshell.Wayland.WlrLayershell.keyboardFocus`.
- `exclusiveZone`: `int`

  The amount of space reserved for the shell layer relative to its anchors.
  Setting this property sets `Quickshell.PanelWindow.exclusionMode` to `ExclusionMode.Normal`.
  
  > [!NOTE]
  > Either 1 or 3 anchors are required for the zone to take effect.
- `margins.bottom`: `int`  
`margins.left`: `int`  
`margins.top`: `int`  
`margins.right`: `int`

  Offsets from the sides of the screen.
  
  > [!NOTE]
  > Only applies to edges with anchors
- `aboveWindows`: `bool`

  If the panel should render above standard windows. Defaults to true.
  
  Note: On Wayland this property corresponds to `Quickshell.Wayland.WlrLayershell.layer`.

**Details:**

```
Decorationless window attached to screen edges by anchors.

#### Example
The following snippet creates a white bar attached to the bottom of the screen.

```qml
PanelWindow {
  anchors {
    left: true
    bottom: true
    right: true
  }

  Text {
    anchors.centerIn: parent
    text: "Hello!"
  }
}
```
```

### `PersistentProperties`
*import Quickshell* : `Quickshell.Reloadable`

Object that holds properties that can persist across a config reload.

**Signals:**
- `reloaded()`

  Called every time the properties are reloaded.
  Will not be called if no old instance was loaded.
- `loaded()`

  Called every time the reload stage completes.
  Will be called every time, including when nothing was loaded from an old instance.

**Details:**

```
PersistentProperties holds properties declated in it across a reload, which is
often useful for things like keeping expandable popups open and styling them.

Below is an example of using `PersistentProperties` to keep track of the state
of an expandable panel. When the configuration is reloaded, the `expanderOpen` property
will be saved and the expandable panel will stay in the open/closed state.

```qml
PersistentProperties {
  id: persist
  reloadableId: "persistedStates"

  property bool expanderOpen: false
}

Button {
  id: expanderButton
  anchors.centerIn: parent
  text: "toggle expander"
  onClicked: persist.expanderOpen = !persist.expanderOpen
}

Rectangle {
  anchors.top: expanderButton.bottom
  anchors.left: expanderButton.left
  anchors.right: expanderButton.right
  height: 100

  color: "lightblue"
  visible: persist.expanderOpen
}
```
```

### `PopupAdjustment`
*import Quickshell*

Adjustment strategy for popups that do not fit on screen.

**Variants:**
- `Flip` — Alias for `FlipX | FlipY`.
- `Resize` — Alias for `ResizeX | ResizeY`
- `ResizeX` — If the X axis is constrained, the width of the popup will be reduced to fit on screen.
- `Slide` — Alias for `SlideX | SlideY`.
- `SlideX` — If the X axis is constrained, the popup will slide along the X axis until it fits onscreen.
- `FlipX` — If the X axis is constrained, the popup will invert its horizontal gravity if any.
- `SlideY` — If the Y axis is constrained, the popup will slide along the Y axis until it fits onscreen.
- `None`
- `FlipY` — If the Y axis is constrained, the popup will invert its vertical gravity if any.
- `ResizeY` — If the Y axis is constrained, the height of the popup will be reduced to fit on screen.
- `All` — Alias for `Flip | Slide | Resize`.

**Details:**

```
Adjustment strategy for popups. See `Quickshell.PopupAnchor.adjustment`.

Adjustment flags can be combined with the `|` operator.

`Flip` will be applied first, then `Slide`, then `Resize`.
```

### `PopupAnchor`
*import Quickshell* : `QtObject` *[uncreatable]*

Anchorpoint or positioner for popup windows.

**Properties:**
- `item`: `Item`

  The item to anchor / attach the popup to. Setting this property unsets `Quickshell.PopupAnchor.window`.
  
  The popup's position relative to its parent window is only calculated when it is
  initially shown (directly before `Quickshell.PopupAnchor.anchoring()` is emitted), meaning its anchor
  rectangle will be set relative to the item's position in the window at that time.
  `Quickshell.PopupAnchor.updateAnchor()` can be called to update the anchor rectangle if the item's position
  has changed.
  
  > [!NOTE]
  > If a more flexible way to position a popup relative to an item is needed,
  > set `Quickshell.PopupAnchor.window` to the item's parent window, and handle the `Quickshell.PopupAnchor.anchoring` signal to
  > position the popup relative to the window's contentItem.
- `margins.left`: `int`  
`margins.right`: `int`  
`margins.bottom`: `int`  
`margins.top`: `int`

  A margin applied to the anchor rect.
  
  This is most useful when `Quickshell.PopupAnchor.item` is used and `Quickshell.PopupAnchor.rect` is left at its default
  value (matching the Item's dimensions).
- `window`: `QtObject`

  The window to anchor / attach the popup to. Setting this property unsets `Quickshell.PopupAnchor.item`.
- `edges`: `Quickshell.Edges`

  The point on the anchor rectangle the popup should anchor to.
  Opposing edges suchs as `Edges.Left | Edges.Right` are not allowed.
  
  Defaults to `Edges.Top | Edges.Left`.
- `gravity`: `Quickshell.Edges`

  The direction the popup should expand towards, relative to the anchorpoint.
  Opposing edges suchs as `Edges.Left | Edges.Right` are not allowed.
  
  Defaults to `Edges.Bottom | Edges.Right`.
- `rect.h`: `int`  
`rect.x`: `int`  
`rect.w`: `int`  
`rect.y`: `int`  
`rect.width`: `int`  
`rect.height`: `int`

  The anchorpoints the popup will attach to, relative to `Quickshell.PopupAnchor.item` or `Quickshell.PopupAnchor.window`.
  Which anchors will be used is determined by the `Quickshell.PopupAnchor.edges`, `Quickshell.PopupAnchor.gravity`, and `Quickshell.PopupAnchor.adjustment`.
  
  If using `Quickshell.PopupAnchor.item`, the default anchor rectangle matches the dimensions of the item.
  
  If you leave `Quickshell.PopupAnchor.edges`, `Quickshell.PopupAnchor.gravity` and `Quickshell.PopupAnchor.adjustment` at their default values,
  setting more than `x` and `y` does not matter. The anchor rect cannot
  be smaller than 1x1 pixels.
  
  [coordinate mapping functions]: https://doc.qt.io/qt-6/qml-qtquick-item.html#mapFromItem-method
- `adjustment`: `Quickshell.PopupAdjustment`

  The strategy used to adjust the popup's position if it would otherwise not fit on screen,
  based on the anchor `Quickshell.PopupAnchor.rect`, preferred `Quickshell.PopupAnchor.edges`, and `Quickshell.PopupAnchor.gravity`.
  
  See the documentation for `Quickshell.PopupAdjustment` for details.

**Signals:**
- `anchoring()`

  Emitted when this anchor is about to be used. Mostly useful for modifying
  the anchor `Quickshell.PopupAnchor.rect` using [coordinate mapping functions], which are not reactive.
  
  [coordinate mapping functions]: https://doc.qt.io/qt-6/qml-qtquick-item.html#mapFromItem-method

**Functions:**
- `void` `updateAnchor()`

  Update the popup's anchor rect relative to its parent window.
  
  If anchored to an item, popups anchors will not automatically follow
  the item if its position changes. This function can be called to
  recalculate the anchors.

### `PopupWindow`
*import Quickshell* : `Quickshell.QsWindow`

Popup window.

**Properties:**
- `parentWindow`: `QtObject`

  > [!ERROR]
  > Deprecated in favor of `anchor.window`.
  
  The parent window of this popup.
  
  Changing this property reparents the popup.
- `grabFocus`: `bool`

  If true, the popup window will be dismissed and `Quickshell.PopupWindow.visible` will change to false
  if the user clicks outside of the popup or it is otherwise closed.
  
  > [!WARNING]
  > Changes to this property while the window is open will only take
  > effect after the window is hidden and shown again.
  
  > [!NOTE]
  > Under Hyprland, `Quickshell.Hyprland.HyprlandFocusGrab` provides more advanced
  > functionality such as detecting clicks outside without closing the popup.
- `relativeX`: `int`

  > [!ERROR]
  > Deprecated in favor of `anchor.rect.x`.
  
  The X position of the popup relative to the parent window.
- `anchor`: `Quickshell.PopupAnchor` *[readonly]*

  The popup's anchor / positioner relative to another item or window. The popup will
  not be shown until it has a valid anchor relative to a window and `Quickshell.PopupWindow.visible` is true.
  
  You can set properties of the anchor like so:
  ```qml
  PopupWindow {
    anchor.window: parentwindow
    // or
    anchor {
      window: parentwindow
    }
  }
  ```
- `relativeY`: `int`

  > [!ERROR]
  > Deprecated in favor of `anchor.rect.y`.
  
  The Y position of the popup relative to the parent window.
- `visible`: `bool`

  If the window is shown or hidden. Defaults to false.
  
  The popup will not be shown until `Quickshell.PopupWindow.anchor` is valid, regardless of this property.
- `screen`: `Quickshell.ShellScreen` *[readonly]*

  The screen that the window currently occupies.
  
  This may be modified to move the window to the given screen.

**Details:**

```
Popup window that can display in a position relative to a floating
or panel window.

#### Example
The following snippet creates a panel with a popup centered over it.

```qml
PanelWindow {
  id: toplevel

  anchors {
    bottom: true
    left: true
    right: true
  }

  PopupWindow {
    anchor.window: toplevel
    anchor.rect.x: parentWindow.width / 2 - width / 2
    anchor.rect.y: parentWindow.height
    width: 500
    height: 500
    visible: true
  }
}
```
```

### `QsMenuAnchor`
*import Quickshell* : `QtObject`

Display anchor for platform menus.

**Properties:**
- `visible`: `bool` *[readonly]*

  If the menu is currently open and visible.
  
  See also: `Quickshell.QsMenuAnchor.open()`, `Quickshell.QsMenuAnchor.close()`.
- `menu`: `Quickshell.QsMenuHandle`

  The menu that should be displayed on this anchor.
  
  See also: `Quickshell.Services.SystemTray.SystemTrayItem.menu`.
- `anchor`: `Quickshell.PopupAnchor` *[readonly]*

  The menu's anchor / positioner relative to another window. The menu will not be
  shown until it has a valid anchor.
  
  > [!NOTE]
  > *The following is subject to change and NOT a guarantee of future behavior.*
  >
  > A snapshot of the anchor at the time `Quickshell.QsMenuAnchor.opened()` is emitted will be
  > used to position the menu. Additional changes to the anchor after this point
  > will not affect the placement of the menu.
  
  You can set properties of the anchor like so:
  ```qml
  QsMenuAnchor {
    anchor.window: parentwindow
    // or
    anchor {
      window: parentwindow
    }
  }
  ```

**Signals:**
- `opened()`

  Sent when the menu is displayed onscreen which may be after `Quickshell.QsMenuAnchor.visible`
  becomes true.
- `closed()`

  Sent when the menu is closed.

**Functions:**
- `void` `close()`

  Close the open menu.
- `void` `open()`

  Open the given menu on this menu Requires that `Quickshell.QsMenuAnchor.anchor` is valid.

### `QsMenuButtonType`
*import Quickshell* : `QtObject` *[enum]*

Button type associated with a QsMenuEntry.

**Functions:**
- `string` `toString(`value`: `Quickshell.QsMenuButtonType`)`

**Variants:**
- `CheckBox` — This menu item should draw a checkbox.
- `RadioButton` — This menu item should draw a radiobutton.
- `None` — This menu item does not have a checkbox or a radiobutton associated with it.

**Details:**

```
See `Quickshell.QsMenuEntry.buttonType`.
```

### `QsMenuEntry`
*import Quickshell* : `Quickshell.QsMenuHandle` *[uncreatable]*

**Properties:**
- `hasChildren`: `bool` *[readonly]*

  If this menu item has children that can be accessed through a `Quickshell.QsMenuOpener`.
- `enabled`: `bool` *[readonly]*
- `isSeparator`: `bool` *[readonly]*

  If this menu item should be rendered as a separator between other items.
  
  No other properties have a meaningful value when `Quickshell.QsMenuEntry.isSeparator` is true.
- `buttonType`: `Quickshell.QsMenuButtonType` *[readonly]*

  If this menu item has an associated checkbox or radiobutton.
- `checkState`: `unknown` *[readonly]*

  The check state of the checkbox or radiobutton if applicable, as a
  [Qt.CheckState](https://doc.qt.io/qt-6/qt.html#CheckState-enum).
- `icon`: `string` *[readonly]*

  Url of the menu item's icon or `""` if it doesn't have one.
  
  This can be passed to [Image.source](https://doc.qt.io/qt-6/qml-qtquick-image.html#source-prop)
  as shown below.
  
  ```qml
  Image {
    source: menuItem.icon
    // To get the best image quality, set the image source size to the same size
    // as the rendered image.
    sourceSize.width: width
    sourceSize.height: height
  }
  ```
- `text`: `string` *[readonly]*

  Text of the menu item.

**Signals:**
- `triggered()`

  Send a trigger/click signal to the menu entry.

**Functions:**
- `void` `display(`parentWindow`: `QtObject`, `relativeX`: `int`, `relativeY`: `int`)`

  Display a platform menu at the given location relative to the parent window.

### `QsMenuHandle`
*import Quickshell* : `QtObject` *[uncreatable]*

Menu handle for QsMenuOpener

**Signals:**
- `menuChanged()`

**Details:**

```
See `Quickshell.QsMenuOpener`.
```

### `QsMenuOpener`
*import Quickshell* : `QtObject`

Provides access to children of a QsMenuEntry

**Properties:**
- `menu`: `Quickshell.QsMenuHandle`

  The menu to retrieve children from.
- `children`: `Quickshell.ObjectModel&lt;`Quickshell.QsMenuEntry`&gt;` *[readonly]*

  The children of the given menu.

### `QsWindow`
*import Quickshell* : `Quickshell.Reloadable` *[uncreatable]*

Base class of Quickshell windows

**Properties:**
- `width`: `int`

  The window's actual width.
  
  Setting this property is deprecated. Set `Quickshell.QsWindow.implicitWidth` instead.
- `implicitHeight`: `int`

  The window's desired height.
- `color`: `color`

  The background color of the window. Defaults to white.
  
  > [!WARNING]
  > If the window color is opaque before it is made visible,
  > it will not be able to become transparent later unless `Quickshell.QsWindow.surfaceFormat`.opaque
  > is false.
- `contentItem`: `Item` *[readonly]*
- `surfaceFormat.opaque`: `bool`

  Set the surface format to request from the system.
  
  - `opaque` - If the requested surface should be opaque. Opaque windows allow
  the operating system to avoid drawing things behind them, or blending the window
  with those behind it, saving power and GPU load. If unset, this property defaults to
  true if `Quickshell.QsWindow.color` is opaque, or false if not. *You should not need to modify this
  property unless you create a surface that starts opaque and later becomes transparent.*
  
  > [!NOTE]
  > The surface format cannot be changed after the window is created.
- `backingWindowVisible`: `bool` *[readonly]*

  If the window is currently shown. You should generally prefer [visible](#prop.visible).
  
  This property is useful for ensuring windows spawn in a specific order, and you should
  not use it in place of [visible](#prop.visible).
- `visible`: `bool`

  If the window should be shown or hidden. Defaults to true.
- `devicePixelRatio`: `real` *[readonly]*

  The ratio between logical pixels and monitor pixels.
  
  Qt's coordinate system works in logical pixels, which equal N monitor pixels
  depending on scale factor. This property returns the amount of monitor pixels
  in a logical pixel for the current window.
- `data`: `list&lt;`QtObject`&gt;` *[default]* *[readonly]*
- `implicitWidth`: `int`

  The window's desired width.
- `windowTransform`: `QtObject` *[readonly]*

  Opaque property that will receive an update when factors that affect the window's position
  and transform changed.
  
  This property is intended to be used to force a binding update,
  along with map[To|From]Item (which is not reactive).
- `height`: `int`

  The window's actual height.
  
  Setting this property is deprecated. Set `Quickshell.QsWindow.implicitHeight` instead.
- `updatesEnabled`: `bool`

  If the window should receive render updates. Defaults to true.
  
  When set to false, the window will not re-render in response to animations
  or other visual updates from other windows. This is useful for static windows
  such as wallpapers that do not need to update frequently, saving GPU cycles.
  
  When set back to true, a new frame is rendered, including any changes made
  while updates were disabled.
- `screen`: `Quickshell.ShellScreen`

  The screen that the window currently occupies.
  
  This may be modified to move the window to the given screen.
- `mask`: `Quickshell.Region`

  The clickthrough mask. Defaults to null.
  
  If non null then the clickable areas of the window will be determined by the provided region.
  
  ```qml
  ShellWindow {
    // The mask region is set to `rect`, meaning only `rect` is clickable.
    // All other clicks pass through the window to ones behind it.
    mask: Region { item: rect }
  
    Rectangle {
      id: rect
  
      anchors.centerIn: parent
      width: 100
      height: 100
    }
  }
  ```
  
  If the provided region's intersection mode is `Combine` (the default),
  then the region will be used as is. Otherwise it will be applied on top of the window region.
  
  For example, setting the intersection mode to `Xor` will invert the mask and make everything in
  the mask region not clickable and pass through clicks inside it through the window.
  
  ```qml
  ShellWindow {
    // The mask region is set to `rect`, but the intersection mode is set to `Xor`.
    // This inverts the mask causing all clicks inside `rect` to be passed to the window
    // behind this one.
    mask: Region { item: rect; intersection: Intersection.Xor }
  
    Rectangle {
      id: rect
  
      anchors.centerIn: parent
      width: 100
      height: 100
    }
  }
  ```

**Signals:**
- `resourcesLost()`

  This signal is emitted when resources a window depends on to display are lost,
  or could not be acquired during window creation. The most common trigger for
  this signal is a lack of VRAM when creating or resizing a window.
  
  Following this signal, `Quickshell.QsWindow.closed()` will be sent.
- `closed()`

  This signal is emitted when the window is closed by the user, the display server,
  or an error. It is not emitted when `Quickshell.QsWindow.visible` is set to false.
- `windowConnected()`

**Functions:**
- `point` `itemPosition(`item`: `Item`)`

  Returns the given Item's position relative to the window. Does not update reactively.
  
  Equivalent to calling `window.contentItem.mapFromItem(item, 0, 0)`
  
  See also: `Item.mapFromItem()`
- `rect` `itemRect(`item`: `Item`)`

  Returns the given Item's geometry relative to the window. Does not update reactively.
  
  Equivalent to calling `window.contentItem.mapFromItem(item, 0, 0, 0, 0)`
  
  See also: `Item.mapFromItem()`
- `point` `mapFromItem(`item`: `Item`, `point`: `point`)`

  Maps the given point in the coordinate space of `item` to one in the coordinate space
  of this window. Does not update reactively.
  
  Equivalent to calling `window.contentItem.mapFromItem(item, point)`
  
  See also: `Item.mapFromItem()`
- `point` `mapFromItem(`item`: `Item`, `x`: `real`, `y`: `real`)`

  Maps the given point in the coordinate space of `item` to one in the coordinate space
  of this window. Does not update reactively.
  
  Equivalent to calling `window.contentItem.mapFromItem(item, x, y)`
  
  See also: `Item.mapFromItem()`
- `rect` `mapFromItem(`item`: `Item`, `rect`: `rect`)`

  Maps the given rect in the coordinate space of `item` to one in the coordinate space
  of this window. Does not update reactively.
  
  Equivalent to calling `window.contentItem.mapFromItem(item, rect)`
  
  See also: `Item.mapFromItem()`
- `rect` `mapFromItem(`item`: `Item`, `x`: `real`, `y`: `real`, `width`: `real`, `height`: `real`)`

  Maps the given rect in the coordinate space of `item` to one in the coordinate space
  of this window. Does not update reactively.
  
  Equivalent to calling `window.contentItem.mapFromItem(item, x, y, width, height)`
  
  See also: `Item.mapFromItem()`

**Details:**

```
Base class of Quickshell windows
### Attached properties
`QSWindow` can be used as an attached object of anything that subclasses `Item`.
It provides the following properties
- `window` - the `QSWindow` object.
- `contentItem` - the `contentItem` property of the window.

`Quickshell.QsWindow.itemPosition()`, `Quickshell.QsWindow.itemRect()`, and `Quickshell.QsWindow.mapFromItem()` can also be called directly
on the attached object.
```

### `Quickshell`
*import Quickshell* : `QtObject` *[singleton]*

**Properties:**
- `shellRoot`: `string` *[readonly]*

  > [!WARNING]
  > Deprecated: Renamed to `Quickshell.Quickshell.shellDir` for consistency.
- `watchFiles`: `bool`

  If true then the configuration will be reloaded whenever any files change.
  Defaults to true.
- `clipboardText`: `string`

  The system clipboard.
  
  > [!WARNING]
  > Under wayland the clipboard will be empty unless a quickshell window is focused.
- `shellDir`: `string` *[readonly]*

  The full path to the root directory of your shell.
  
  The root directory is the folder containing the entrypoint to your shell, often referred
  to as `shell.qml`.
- `workingDirectory`: `string`

  Quickshell's working directory. Defaults to whereever quickshell was launched from.
- `processId`: `int` *[readonly]*

  Quickshell's process id.
- `dataDir`: `string` *[readonly]*

  The per-shell data directory.
  
  Usually `~/.local/share/quickshell/by-shell/<shell-id>`
  
  Can be overridden using `//@ pragma DataDir $BASE/path` in the root qml file, where `$BASE`
  corresponds to `$XDG_DATA_HOME` (usually `~/.local/share`).
- `configDir`: `string` *[readonly]*

  > [!WARNING]
  > Deprecated: Renamed to `Quickshell.Quickshell.shellDir` for clarity.
- `stateDir`: `string` *[readonly]*

  The per-shell state directory.
  
  Usually `~/.local/state/quickshell/by-shell/<shell-id>`
  
  Can be overridden using `//@ pragma StateDir $BASE/path` in the root qml file, where `$BASE`
  corresponds to `$XDG_STATE_HOME` (usually `~/.local/state`).
- `cacheDir`: `string` *[readonly]*

  The per-shell cache directory.
  
  Usually `~/.cache/quickshell/by-shell/<shell-id>`
  
  Can be overridden using `//@ pragma CacheDir $BASE/path` in the root qml file, where `$BASE`
  corresponds to `$XDG_CACHE_HOME` (usually `~/.cache`).
- `screens`: `list&lt;`Quickshell.ShellScreen`&gt;` *[readonly]*

  All currently connected screens.
  
  This property updates as connected screens change.
  
  #### Reusing a window on every screen
  ```qml
  ShellRoot {
    Variants {
      // see Variants for details
      variants: Quickshell.screens
      PanelWindow {
        property var modelData
        screen: modelData
      }
    }
  }
  ```
  
  This creates an instance of your window once on every screen.
  As screens are added or removed your window will be created or destroyed on those screens.

**Signals:**
- `reloadFailed(`errorString`: `string`)`

  The reload sequence has failed.
- `lastWindowClosed()`

  Sent when the last window is closed.
  
  To make the application exit when the last window is closed run `Qt.quit()`.
- `reloadCompleted()`

  The reload sequence has completed successfully.

**Functions:**
- `string` `cachePath(`path`: `string`)`

  Equivalent to `${Quickshell.cacheDir}/${path}`
- `string` `configPath(`path`: `string`)`

  > [!WARNING]
  > Deprecated: Renamed to `Quickshell.Quickshell.shellPath()` for clarity.
- `string` `dataPath(`path`: `string`)`

  Equivalent to `${Quickshell.dataDir}/${path}`
- `variant` `env(`variable`: `string`)`

  Returns the string value of an environment variable or null if it is not set.
- `void` `execDetached(`context`: `unknown`)`

  Launch a process detached from Quickshell.
  
  The context parameter can either be a list of command arguments or a JS object with the following fields:
  - `command`: A list containing the command and all its arguments. See `Quickshell.Io.Process.command`.
  - `environment`: Changes to make to the process environment. See `Quickshell.Io.Process.environment`.
  - `clearEnvironment`: Removes all variables from the environment if true.
  - `workingDirectory`: The working directory the command should run in.
  
  > [!WARNING]
  > This does not run command in a shell. All arguments to the command
  > must be in separate values in the list, e.g. `["echo", "hello"]`
  > and not `["echo hello"]`.
  >
  > Additionally, shell scripts must be run by your shell,
  > e.g. `["sh", "script.sh"]` instead of `["script.sh"]` unless the script
  > has a shebang.
  
  > [!NOTE]
  > You can use `["sh", "-c", <your command>]` to execute your command with
  > the system shell.
  
  This function is equivalent to `Quickshell.Io.Process.startDetached()`.
- `bool` `hasQtVersion(`major`: `int`, `minor`: `int`)`

  Check if Qt's version is at least `major.minor`.
  
  > [!NOTE]
  > You can version gate code blocks using Quickshell's preprocessor which
  > has the same function available.
  >
  > ```qml
  > //@ if hasVersion(6, 10)
  > ...
  > //@ endif
  > ```
- `bool` `hasThemeIcon(`icon`: `string`)`

  Check if specified icon has an available icon in your icon theme
- `bool` `hasVersion(`major`: `int`, `minor`: `int`, `features`: `unknown`)`

  Check if Quickshell's version is at least `major.minor` and the listed
  unreleased features are available. If Quickshell is newer than the given version
  it is assumed that all unreleased features are present. The unreleased feature list
  may be omitted.
  
  > [!NOTE]
  > You can version gate code blocks using Quickshell's preprocessor which
  > has the same function available.
  >
  > ```qml
  > //@ if hasVersion(0, 3, ["feature"])
  > ...
  > //@ endif
  > ```
- `bool` `hasVersion(`major`: `int`, `minor`: `int`)`
- `string` `iconPath(`icon`: `string`)`

  Returns a string usable for a `Image.source` for a given system icon.
  
  > [!NOTE]
  > By default, icons are loaded from the theme selected by the qt platform theme,
  > which means they should match with all other qt applications on your system.
  >
  > If you want to use a different icon theme, you can put `//@ pragma IconTheme <name>`
  > at the top of your root config file or set the `QS_ICON_THEME` variable to the name
  > of your icon theme.
- `string` `iconPath(`icon`: `string`, `check`: `bool`)`

  Setting the `check` parameter of `iconPath` to true will return an empty string
  if the icon does not exist, instead of an image showing a missing texture.
- `string` `iconPath(`icon`: `string`, `fallback`: `string`)`

  Setting the `fallback` parameter of `iconPath` will attempt to load the fallback
  icon if the requested one could not be loaded.
- `void` `inhibitReloadPopup()`

  When called from `Quickshell.Quickshell.reloadCompleted()` or `Quickshell.Quickshell.reloadFailed()`, prevents the
  default reload popup from displaying.
  
  The popup can also be blocked by setting `QS_NO_RELOAD_POPUP=1`.
- `void` `reload(`hard`: `bool`)`

  Reload the shell.
  
  `hard` - perform a hard reload. If this is false, Quickshell will attempt to reuse windows
  that already exist. If true windows will be recreated.
  
  See `Quickshell.Reloadable` for more information on what can be reloaded and how.
- `string` `shellPath(`path`: `string`)`

  Equivalent to `${Quickshell.configDir}/${path}`
- `string` `statePath(`path`: `string`)`

  Equivalent to `${Quickshell.stateDir}/${path}`

### `QuickshellSettings`
*import Quickshell* : `QtObject` *[uncreatable]*

Accessor for some options under the Quickshell type.

**Properties:**
- `watchFiles`: `bool`

  If true then the configuration will be reloaded whenever any files change.
  Defaults to true.
- `workingDirectory`: `string`

  Quickshell's working directory. Defaults to whereever quickshell was launched from.

**Signals:**
- `lastWindowClosed()`

  Sent when the last window is closed.
  
  To make the application exit when the last window is closed run `Qt.quit()`.

### `Region`
*import Quickshell* : `QtObject`

A composable region used as a mask.

**Properties:**
- `radius`: `int`

  Corner radius for rounded rectangles. Only applies when `Quickshell.Region.shape` is `Rect`. Defaults to 0.
  
  Acts as the default for `Quickshell.Region.topLeftRadius`, `Quickshell.Region.topRightRadius`, `Quickshell.Region.bottomLeftRadius`,
  and `Quickshell.Region.bottomRightRadius`.
- `topLeftRadius`: `int`

  Top-left corner radius. Only applies when `Quickshell.Region.shape` is `Rect`.
  
  Defaults to `Quickshell.Region.radius`, and may be reset by assigning `undefined`.
- `width`: `int`

  Defaults to 0. Does nothing if `Quickshell.Region.item` is set.
- `bottomRightRadius`: `int`

  Bottom-right corner radius. Only applies when `Quickshell.Region.shape` is `Rect`.
  
  Defaults to `Quickshell.Region.radius`, and may be reset by assigning `undefined`.
- `x`: `int`

  Defaults to 0. Does nothing if `Quickshell.Region.item` is set.
- `topRightRadius`: `int`

  Top-right corner radius. Only applies when `Quickshell.Region.shape` is `Rect`.
  
  Defaults to `Quickshell.Region.radius`, and may be reset by assigning `undefined`.
- `y`: `int`

  Defaults to 0. Does nothing if `Quickshell.Region.item` is set.
- `shape`: `Quickshell.RegionShape`

  Defaults to `Rect`.
- `bottomLeftRadius`: `int`

  Bottom-left corner radius. Only applies when `Quickshell.Region.shape` is `Rect`.
  
  Defaults to `Quickshell.Region.radius`, and may be reset by assigning `undefined`.
- `regions`: `list&lt;`Quickshell.Region`&gt;` *[default]* *[readonly]*

  Regions to apply on top of this region.
  
  Regions can be nested to create a more complex region.
  For example this will create a square region with a cutout in the middle.
  ```qml
  Region {
    width: 100; height: 100;
  
    Region {
      x: 50; y: 50;
      width: 50; height: 50;
      intersection: Intersection.Subtract
    }
  }
  ```
- `intersection`: `Quickshell.Intersection`

  The way this region interacts with its parent region. Defaults to `Combine`.
- `item`: `Item`

  The item that determines the geometry of the region.
  `item` overrides `Quickshell.Region.x`, `Quickshell.Region.y`, `Quickshell.Region.width` and `Quickshell.Region.height`.
- `height`: `int`

  Defaults to 0. Does nothing if `Quickshell.Region.item` is set.

**Signals:**
- `changed()`

  Triggered when the region's geometry changes.
  
  In some cases the region does not update automatically.
  In those cases you can emit this signal manually.
- `childrenChanged()`

**Details:**

```
See `Quickshell.QsWindow.mask`.
```

### `RegionShape`
*import Quickshell*

Shape of a Region.

**Variants:**
- `Rect`
- `Ellipse`

**Details:**

```
See `Quickshell.Region.shape`.
```

### `Reloadable`
*import Quickshell* : `QtObject` *[uncreatable]*

The base class of all types that can be reloaded.

**Properties:**
- `reloadableId`: `string`

  An additional identifier that can be used to try to match a reloadable object to its
  previous state.
  
  Simply keeping a stable identifier across config versions (saves) is
  enough to help the reloader figure out which object in the old revision corresponds to
  this object in the current revision, and facilitate smoother reloading.
  
  Note that identifiers are scoped, and will try to do the right thing in context.
  For example if you have a `Quickshell.Variants` wrapping an object with an identified element inside,
  a scope is created at the variant level.
  
  ```qml
  Variants {
    // multiple variants of the same object tree
    variants: [ { foo: 1 }, { foo: 2 } ]
  
    // any non `Reloadable` object
    QtObject {
      FloatingWindow {
        // this FloatingWindow will now be matched to the same one in the previous
        // widget tree for its variant. "myFloatingWindow" refers to both the variant in
        // `foo: 1` and `foo: 2` for each tree.
        reloadableId: "myFloatingWindow"
  
        // ...
      }
    }
  }
  ```

**Details:**

```
Reloadables will attempt to take specific state from previous config revisions if possible.
Some examples are `Quickshell.ProxyWindowBase` and `Quickshell.PersistentProperties`
```

### `Retainable`
*import Quickshell* : `QtObject` *[uncreatable]*

Attached object for types that can have delayed destruction.

**Properties:**
- `retained`: `bool` *[readonly]*

  If the object is currently in a retained state.

**Signals:**
- `dropped()`

  This signal is sent when the object would normally be destroyed.
  
  If all signal handlers return and no locks are in place, the object will be destroyed.
  If at least one lock is present the object will be retained until all are removed.
- `aboutToDestroy()`

  This signal is sent immediately before the object is destroyed.
  At this point destruction cannot be interrupted.

**Functions:**
- `void` `forceUnlock()`

  Forcibly remove all locks, destroying the object.
  
  `Quickshell.Retainable.unlock()` should usually be preferred.
- `void` `lock()`

  Hold a lock on the object so it cannot be destroyed.
  
  A counter is used to ensure you can lock the object from multiple places
  and it will not be unlocked until the same number of unlocks as locks have occurred.
  
  > [!WARNING]
  > It is easy to forget to unlock a locked object.
  > Doing so will create what is effectively a memory leak.
  >
  > Using `Quickshell.RetainableLock` is recommended as it will help
  > avoid this scenario and make misuse more obvious.
- `void` `unlock()`

  Remove a lock on the object. See `Quickshell.Retainable.lock()` for more information.

**Details:**

```
Retainable works as an attached property that allows objects to be
kept around (retained) after they would normally be destroyed, which
is especially useful for things like exit transitions.

An object that is retainable will have `Quickshell.Retainable` as an attached property.
All retainable objects will say that they are retainable on their respective
typeinfo pages.

> [!NOTE]
> Working directly with `Quickshell.Retainable` is often overly complicated and
> error prone. For this reason `Quickshell.RetainableLock` should
> usually be used instead.
```

### `RetainableLock`
*import Quickshell* : `QtObject`

A helper for easily using Retainable.

**Properties:**
- `retained`: `bool` *[readonly]*

  If the object is currently in a retained state.
- `locked`: `bool`

  If the object should be locked.
- `object`: `QtObject`

  The object to lock. Must be `Quickshell.Retainable`.

**Signals:**
- `dropped()`

  Rebroadcast of the object's `Quickshell.Retainable.dropped()`.
- `aboutToDestroy()`

  Rebroadcast of the object's `Quickshell.Retainable.aboutToDestroy()`.

**Details:**

```
A RetainableLock provides extra safety and ease of use for locking
`Quickshell.Retainable` objects. A retainable object can be locked by multiple
locks at once, and each lock re-exposes relevant properties
of the retained objects.

#### Example
The code below will keep a retainable object alive for as long as the
RetainableLock exists.

```qml
RetainableLock {
  object: aRetainableObject
  locked: true
}
```
```

### `Scope`
*import Quickshell* : `Quickshell.Reloadable`

Scope that propagates reloads to child items in order.

**Properties:**
- `children`: `list&lt;`QtObject`&gt;` *[default]* *[readonly]*

**Details:**

```
Convenience type equivalent to setting `Quickshell.Reloadable.reloadableId` for all children.

Note that this does not work for visible `Item`s (all widgets).

```qml
ShellRoot {
  Variants {
    variants: ...

    Scope {
      // everything in here behaves the same as if it was defined
      // directly in `Variants` reload-wise.
    }
  }
}
```

### `ScriptModel`
*import Quickshell*

QML model reflecting a javascript expression

**Properties:**
- `values`: `list&lt;`unknown`&gt;`
- `objectProp`: `string`

  The property that javascript objects passed into the model will be compared with.
  
  For example, if `objectProp` is `"myprop"` then `{ myprop: "a", other: "y" }` and
  `{ myprop: "a", other: "z" }` will be considered equal.
  
  Defaults to `""`, meaning no key.

**Details:**

```
ScriptModel is a QML [Data Model] that generates model operations based on changes
to a javascript expression attached to `Quickshell.ScriptModel.values`.

### When should I use this
ScriptModel should be used when you would otherwise use a javascript expression as a model,
[QAbstractItemModel] is accepted, and the data is likely to change over the lifetime of the program.

When directly using a javascript expression as a model, types like `Repeater` or `ListView`
will destroy all created delegates, and re-create the entire list. In the case of `ListView` this
will also prevent animations from working. If you wrap your expression with ScriptModel, only new items
will be created, and ListView animations will work as expected.

### Example
```qml
// Will cause all delegates to be re-created every time filterText changes.
`Repeater` {
  model: myList.filter(entry => entry.name.startsWith(filterText))
  delegate: // ...
}

// Will add and remove delegates only when required.
`Repeater` {
  model: ScriptModel {
    values: myList.filter(entry => entry.name.startsWith(filterText))
  }

  delegate: // ...
}
```
[QAbstractItemModel]: https://doc.qt.io/qt-6/qabstractitemmodel.html
[Data Model]: https://doc.qt.io/qt-6/qtquick-modelviewsdata-modelview.html#qml-data-models
```

### `ShellRoot`
*import Quickshell* : `Quickshell.Scope`

Optional root config element, allowing some settings to be specified inline.

**Properties:**
- `settings`: `Quickshell.QuickshellSettings` *[readonly]*

### `ShellScreen`
*import Quickshell* : `QtObject` *[uncreatable]*

**Properties:**
- `width`: `int` *[readonly]*
- `name`: `string` *[readonly]*

  The name of the screen as seen by the operating system.
  
  Usually something like `DP-1`, `HDMI-1`, `eDP-1`.
- `primaryOrientation`: `unknown` *[readonly]*
- `devicePixelRatio`: `real` *[readonly]*

  The ratio between physical pixels and device-independent (scaled) pixels.
- `logicalPixelDensity`: `real` *[readonly]*

  The number of device-independent (scaled) pixels per millimeter.
- `orientation`: `unknown` *[readonly]*
- `physicalPixelDensity`: `real` *[readonly]*

  The number of physical pixels per millimeter.
- `model`: `string` *[readonly]*

  The model of the screen as seen by the operating system.
- `serialNumber`: `string` *[readonly]*

  The serial number of the screen as seen by the operating system.
- `x`: `int` *[readonly]*
- `y`: `int` *[readonly]*
- `height`: `int` *[readonly]*

**Functions:**
- `string` `toString()`

**Details:**

```
Monitor object useful for setting the monitor for a `Quickshell.QsWindow`
or querying information about the monitor.

> [!WARNING]
> If the monitor is disconnected, then any stored copies of its ShellMonitor will
> be marked as dangling and all properties will return default values.
> Reconnecting the monitor will not reconnect it to the ShellMonitor object.

Due to some technical limitations, it was not possible to reuse the native qml `Screen` type.
```

### `Singleton`
*import Quickshell* : `Quickshell.Scope`

The root component for reloadable singletons.

**Details:**

```
All singletons should inherit from this type.
```

### `SystemClock`
*import Quickshell* : `QtObject` *[enum]*

System clock accessor.

**Properties:**
- `hours`: `int` *[readonly]*

  The current hour.
- `precision`: `Quickshell.SystemClock`

  The precision the clock should measure at. Defaults to `SystemClock.Seconds`.
- `minutes`: `int` *[readonly]*

  The current minute, or 0 if `Quickshell.SystemClock.precision` is `SystemClock.Hours`.
- `enabled`: `bool`

  If the clock should update. Defaults to true.
  
  Setting enabled to false pauses the clock.
- `date`: `date` *[readonly]*

  The current date and time.
  
  > [!TIP]
  > You can use `Qt.formatDateTime()` to get the time as a string in
  > your format of choice.
- `seconds`: `int` *[readonly]*

  The current second, or 0 if `Quickshell.SystemClock.precision` is `SystemClock.Hours` or `SystemClock.Minutes`.

**Variants:**
- `Hours`
- `Minutes`
- `Seconds`

**Details:**

```
SystemClock is a view into the system's clock.
It updates at hour, minute, or second intervals depending on `Quickshell.SystemClock.precision`.

# Examples
```qml
SystemClock {
  id: clock
  precision: SystemClock.Seconds
}

`Text` {
  text: Qt.formatDateTime(clock.date, "hh:mm:ss - yyyy-MM-dd")
}
```

> [!WARNING]
> Clock updates will trigger within 50ms of the system clock changing,
> however this can be either before or after the clock changes (+-50ms). If you
> need a date object, use `Quickshell.SystemClock.date` instead of constructing a new one, or the time
> of the constructed object could be off by up to a second.
```

### `TransformWatcher`
*import Quickshell* : `QtObject`

Monitor of all geometry changes between two objects.

**Properties:**
- `transform`: `QtObject` *[readonly]*

  This property is updated whenever the geometry of any item in the path from `a` to `b` changes.
  
  Its value is undefined, and is intended to trigger an expression update.
- `a`: `Item`
- `b`: `Item`
- `commonParent`: `Item`

  Known common parent of both `a` and `b`. Defaults to `null`.
  
  This property can be used to optimize the algorithm that figures out
  the relationship between `a` and `b`. Setting it to something that is not
  a common parent of both `a` and `b` will prevent the path from being determined
  correctly, and setting it to `null` will disable the optimization.

**Details:**

```
The TransformWatcher monitors all properties that affect the geometry
of two `Item`s relative to eachother.

> [!NOTE]
> The algorithm responsible for determining the relationship
> between `a` and `b` is biased towards `a` being a parent of `b`,
> or `a` being closer to the common parent of `a` and `b` than `b`.
```

### `Variants`
*import Quickshell* : `Quickshell.Reloadable`

Creates instances of a component based on a given model.

**Properties:**
- `instances`: `list&lt;`QtObject`&gt;` *[readonly]*

  Current instances of the delegate.
- `model`: `list&lt;`variant`&gt;`

  The list of sets of properties to create instances with.
  Each set creates an instance of the component, which are updated when the input sets update.
- `delegate`: `Component` *[default]*

  The component to create instances of.
  
  The delegate should define a `modelData` property that will be populated with a value
  from the `Quickshell.Variants.model`.

**Details:**

```
Creates and destroys instances of the given component when the given property changes.

`Variants` is similar to `Repeater` except it is for *non `Item`* objects, and acts as
a reload scope.

Each non duplicate value passed to `Quickshell.Variants.model` will create a new instance of
`Quickshell.Variants.delegate` with a `modelData` property set to that value.

See `Quickshell.Quickshell.screens` for an example of using `Variants` to create copies of a window per
screen.

> [!WARNING]
> BUG: Variants currently fails to reload children if the variant set is changed as
> it is instantiated. (usually due to a mutation during variant creation)
```


---

## Quickshell.Bluetooth

This module exposes Bluetooth management APIs provided by the BlueZ DBus interface.
Both DBus and BlueZ must be running to use it.

See the @@Quickshell.Bluetooth.Bluetooth singleton.

### `Bluetooth`
*import Quickshell.Bluetooth* : `QtObject` *[singleton]*

Bluetooth manager

**Properties:**
- `devices`: `Quickshell.ObjectModel&lt;`Quickshell.Bluetooth.BluetoothDevice`&gt;` *[readonly]*

  A list of all connected bluetooth devices across all adapters.
  See `Quickshell.Bluetooth.BluetoothAdapter.devices` for the devices connected to a single adapter.
- `defaultAdapter`: `Quickshell.Bluetooth.BluetoothAdapter` *[readonly]*

  The default bluetooth adapter. Usually there is only one.
- `adapters`: `Quickshell.ObjectModel&lt;`Quickshell.Bluetooth.BluetoothAdapter`&gt;` *[readonly]*

  A list of all bluetooth adapters. See `Quickshell.Bluetooth.Bluetooth.defaultAdapter` for the default.

**Details:**

```
Provides access to bluetooth devices and adapters.
```

### `BluetoothAdapter`
*import Quickshell.Bluetooth* : `QtObject` *[uncreatable]*

A Bluetooth adapter

**Properties:**
- `name`: `string` *[readonly]*

  System provided name of the adapter. See `Quickshell.Bluetooth.BluetoothAdapter.adapterId` for the internal identifier.
- `pairable`: `bool`

  True if the adapter is accepting incoming pairing requests.
  
  This only affects incoming pairing requests and should typically only be changed
  by system settings applications. Defaults to true.
- `discoverableTimeout`: `int`

  Timeout in seconds for how long the adapter stays discoverable after `Quickshell.Bluetooth.BluetoothAdapter.discoverable` is set to true.
  A value of 0 means the adapter stays discoverable forever.
- `pairableTimeout`: `int`

  Timeout in seconds for how long the adapter stays pairable after `Quickshell.Bluetooth.BluetoothAdapter.pairable` is set to true.
  A value of 0 means the adapter stays pairable forever. Defaults to 0.
- `state`: `Quickshell.Bluetooth.BluetoothAdapterState` *[readonly]*

  Detailed power state of the adapter.
- `adapterId`: `string` *[readonly]*

  The internal ID of the adapter (e.g., "hci0").
- `devices`: `Quickshell.ObjectModel&lt;`Quickshell.Bluetooth.BluetoothDevice`&gt;` *[readonly]*

  Bluetooth devices connected to this adapter.
- `discoverable`: `bool`

  True if the adapter can be discovered by other bluetooth devices.
- `dbusPath`: `string` *[readonly]*

  DBus path of the adapter under the `org.bluez` system service.
- `discovering`: `bool`

  True if the adapter is scanning for new devices.
- `enabled`: `bool`

  True if the adapter is currently enabled. More detailed state is available from `Quickshell.Bluetooth.BluetoothAdapter.state`.

### `BluetoothAdapterState`
*import Quickshell.Bluetooth* : `QtObject` *[enum]*

Power state of a Bluetooth adapter.

**Functions:**
- `string` `toString(`state`: `Quickshell.Bluetooth.BluetoothAdapterState`)`

**Variants:**
- `Blocked` — The adapter is blocked by rfkill.
- `Enabling` — The adapter is transitioning from off to on.
- `Enabled` — The adapter is powered on.
- `Disabling` — The adapter is transitioning from on to off.
- `Disabled` — The adapter is powered off.

### `BluetoothDevice`
*import Quickshell.Bluetooth* : `QtObject` *[uncreatable]*

A tracked Bluetooth device.

**Properties:**
- `blocked`: `bool`

  True if the device is blocked from connecting.
  If a device is blocked, any connection attempts will be immediately rejected by the system.
- `dbusPath`: `string` *[readonly]*

  DBus path of the device under the `org.bluez` system service.
- `deviceName`: `string` *[readonly]*

  The name of the Bluetooth device, ignoring user provided aliases. See also `Quickshell.Bluetooth.BluetoothDevice.name`
  which returns a user provided alias if set.
- `icon`: `string` *[readonly]*

  System icon representing the device type. Use `Quickshell.Quickshell.iconPath()` to display this in an image.
- `pairing`: `bool` *[readonly]*

  True if the device is currently being paired.
  
  > [!NOTE]
  > `Quickshell.Bluetooth.BluetoothDevice.cancelPair()` can be used to cancel the pairing process.
- `adapter`: `Quickshell.Bluetooth.BluetoothAdapter` *[readonly]*

  The Bluetooth adapter this device belongs to.
- `trusted`: `bool`

  True if the device is considered to be trusted by the system.
  Trusted devices are allowed to reconnect themselves to the system without intervention.
- `address`: `string` *[readonly]*

  MAC address of the device.
- `battery`: `real` *[readonly]*

  Battery level of the connected device, from `0.0` to `1.0`. Only valid if `Quickshell.Bluetooth.BluetoothDevice.batteryAvailable` is true.
- `batteryAvailable`: `bool` *[readonly]*

  True if the connected device reports its battery level. Battery level can be accessed via `Quickshell.Bluetooth.BluetoothDevice.battery`.
- `paired`: `bool` *[readonly]*

  True if the device is paired to the computer.
  
  > [!NOTE]
  > `Quickshell.Bluetooth.BluetoothDevice.pair()` can be used to pair a device, however you must `Quickshell.Bluetooth.BluetoothDevice.forget()` the device to unpair it.
- `connected`: `bool`

  True if the device is currently connected to the computer.
  
  Setting this property is equivalent to calling `Quickshell.Bluetooth.BluetoothDevice.connect()` and `Quickshell.Bluetooth.BluetoothDevice.disconnect()`.
  
  > [!NOTE]
  > `Quickshell.Bluetooth.BluetoothDevice.state` provides more detailed information if required.
- `state`: `Quickshell.Bluetooth.BluetoothDeviceState` *[readonly]*

  Connection state of the device.
- `wakeAllowed`: `bool`

  True if the device is allowed to wake up the host system from suspend.
- `name`: `string`

  The name of the Bluetooth device. This property may be written to create an alias, or set to
  an empty string to fall back to the device provided name.
  
  See `Quickshell.Bluetooth.BluetoothDevice.deviceName` for the name provided by the device.
- `bonded`: `bool` *[readonly]*

  True if pairing information is stored for future connections.

**Functions:**
- `void` `cancelPair()`

  Cancel an active pairing attempt.
- `void` `connect()`

  Attempt to connect to the device.
- `void` `disconnect()`

  Disconnect from the device.
- `void` `forget()`

  Forget the device.
- `void` `pair()`

  Attempt to pair the device.
  
  > [!NOTE]
  > `Quickshell.Bluetooth.BluetoothDevice.paired` and `Quickshell.Bluetooth.BluetoothDevice.pairing` return the current pairing status of the device.

### `BluetoothDeviceState`
*import Quickshell.Bluetooth* : `QtObject` *[enum]*

Connection state of a Bluetooth device.

**Functions:**
- `string` `toString(`state`: `Quickshell.Bluetooth.BluetoothDeviceState`)`

**Variants:**
- `Connected` — The device is connected.
- `Disconnecting` — The device is disconnecting.
- `Connecting` — The device is connecting.
- `Disconnected` — The device is not connected.


---

## Quickshell.DBusMenu

### `DBusMenuHandle`
*import Quickshell.DBusMenu* : `QtObject` *[uncreatable]*

Handle to a DBusMenu tree.

**Properties:**
- `menu`: `Quickshell.DBusMenu.DBusMenuItem` *[readonly]*

**Details:**

```
Handle to a menu tree provided by a remote process.
```

### `DBusMenuItem`
*import Quickshell.DBusMenu* : `Quickshell.QsMenuEntry` *[uncreatable]*

Menu item shared by an external program.

**Properties:**
- `menuHandle`: `Quickshell.DBusMenu.DBusMenuHandle` *[readonly]*

  Handle to the root of this menu.

**Signals:**
- `layoutUpdated()`

**Functions:**
- `void` `updateLayout()`

  Refreshes the menu contents.
  
  Usually you shouldn't need to call this manually but some applications providing
  menus do not update them correctly. Call this if menus don't update their state.
  
  The `Quickshell.DBusMenu.DBusMenuItem.layoutUpdated()` signal will be sent when a response is received.

**Details:**

```
Menu item shared by an external program via the
[DBusMenu specification](https://github.com/AyatanaIndicators/libdbusmenu/blob/master/libdbusmenu-glib/dbus-menu.xml).
```


---

## Quickshell.Hyprland

### `GlobalShortcut`
*import Quickshell.Hyprland* : `QtObject`

Hyprland global shortcut.

**Properties:**
- `name`: `string`

  The name of the shortcut.
  You cannot change this at runtime.
- `pressed`: `bool` *[readonly]*

  If the keybind is currently pressed.
- `triggerDescription`: `string`

  Have not seen this used ever, but included for completeness. Safe to ignore.
- `description`: `string`

  The description of the shortcut that appears in `hyprctl globalshortcuts`.
  You cannot change this at runtime.
- `appid`: `string`

  The appid of the shortcut. Defaults to `quickshell`.
  You cannot change this at runtime.
  
  If you have more than one shortcut we recommend subclassing
  GlobalShortcut to set this.

**Signals:**
- `pressed()`

  Fired when the keybind is pressed.
- `released()`

  Fired when the keybind is released.

**Details:**

```
Global shortcut implemented with [hyprland_global_shortcuts_v1].

You can use this within hyprland as a global shortcut:
```
bind = <modifiers>, <key>, global, <appid>:<name>
```
See [the wiki] for details.

> [!WARNING]
> The shortcuts protocol does not allow duplicate appid + name pairs.
> Within a single instance of quickshell this is handled internally, and both
> users will be notified, but multiple instances of quickshell or XDPH may collide.
>
> If that happens, whichever client that tries to register the shortcuts last will crash.

> [!NOTE]
> This type does *not* use the xdg-desktop-portal global shortcuts protocol,
> as it is not fully functional without flatpak and would cause a considerably worse
> user experience from other limitations. It will only work with Hyprland.
> Note that, as this type bypasses xdg-desktop-portal, XDPH is not required.

[hyprland_global_shortcuts_v1]: https://github.com/hyprwm/hyprland-protocols/blob/main/protocols/hyprland-global-shortcuts-v1.xml
[the wiki]: https://wiki.hyprland.org/Configuring/Binds/#dbus-global-shortcuts
```

### `Hyprland`
*import Quickshell.Hyprland* : `QtObject` *[singleton]*

**Properties:**
- `focusedWorkspace`: `Quickshell.Hyprland.HyprlandWorkspace` *[readonly]*

  The currently focused hyprland workspace. May be null.
- `monitors`: `Quickshell.ObjectModel&lt;`Quickshell.Hyprland.HyprlandMonitor`&gt;` *[readonly]*

  All hyprland monitors.
- `requestSocketPath`: `string` *[readonly]*

  Path to the request socket (.socket.sock)
- `activeToplevel`: `Quickshell.Hyprland.HyprlandToplevel` *[readonly]*

  Currently active toplevel (might be null)
- `eventSocketPath`: `string` *[readonly]*

  Path to the event socket (.socket2.sock)
- `focusedMonitor`: `Quickshell.Hyprland.HyprlandMonitor` *[readonly]*

  The currently focused hyprland monitor. May be null.
- `workspaces`: `Quickshell.ObjectModel&lt;`Quickshell.Hyprland.HyprlandWorkspace`&gt;` *[readonly]*

  All hyprland workspaces, sorted by id.
  
  > [!NOTE]
  > Named workspaces have a negative id, and will appear before unnamed workspaces.
- `usingLua`: `bool` *[readonly]*

  True if Hyprland is running in lua mode. Dispatcher syntax changes when using lua.
  
  This property will be false until the Hyprland module is initialized.
- `toplevels`: `Quickshell.ObjectModel&lt;`Quickshell.Hyprland.HyprlandToplevel`&gt;` *[readonly]*

  All hyprland toplevels

**Signals:**
- `rawEvent(`event`: `Quickshell.Hyprland.HyprlandEvent`)`

  Emitted for every event that comes in through the hyprland event socket (socket2).
  
  See [Hyprland Wiki: IPC](https://wiki.hyprland.org/IPC/) for a list of events.

**Functions:**
- `void` `dispatch(`request`: `string`)`

  Execute a hyprland [dispatcher](https://wiki.hyprland.org/Configuring/Dispatchers).
- `Quickshell.Hyprland.HyprlandMonitor` `monitorFor(`screen`: `Quickshell.ShellScreen`)`

  Get the HyprlandMonitor object that corresponds to a quickshell screen.
- `void` `refreshMonitors()`

  Refresh monitor information.
  
  Many actions that will invalidate monitor state don't send events,
  so this function is available if required.
- `void` `refreshToplevels()`

  Refresh toplevel information.
  
  Many actions that will invalidate workspace state don't send events,
  so this function is available if required.
- `void` `refreshWorkspaces()`

  Refresh workspace information.
  
  Many actions that will invalidate workspace state don't send events,
  so this function is available if required.

### `HyprlandEvent`
*import Quickshell.Hyprland* : `QtObject` *[uncreatable]*

Live Hyprland IPC event.

**Properties:**
- `data`: `string` *[readonly]*

  The unparsed data of the event.
- `name`: `string` *[readonly]*

  The name of the event.
  
  See [Hyprland Wiki: IPC](https://wiki.hyprland.org/IPC/) for a list of events.

**Functions:**
- `list&lt;`string`&gt;` `parse(`argumentCount`: `int`)`

  Parse this event with a known number of arguments.
  
  Argument count is required as some events can contain commas
  in the last argument, which can be ignored as long as the count is known.

**Details:**

```
Live Hyprland IPC event. Holding this object after the
signal handler exits is undefined as the event instance
is reused.

Emitted by `Quickshell.Hyprland.Hyprland.rawEvent()`.
```

### `HyprlandFocusGrab`
*import Quickshell.Hyprland* : `QtObject`

Input focus grabber

**Properties:**
- `active`: `bool`

  If the focus grab is active. Defaults to false.
  
  When set to true, an input grab will be created for the listed windows.
  
  This property will change to false once the grab is dismissed.
  It will not change to true until the grab begins, which requires
  at least one visible window.
- `windows`: `list&lt;`QtObject`&gt;`

  The list of windows to whitelist for input.

**Signals:**
- `cleared()`

  Sent whenever the compositor clears the focus grab.
  
  This may be in response to all windows being removed
  from the list or simultaneously hidden, in addition to
  a normal clear.

**Details:**

```
Object for managing input focus grabs via the [hyprland_focus_grab_v1]
wayland protocol.

When enabled, all of the windows listed in the `windows` property will
receive input normally, and will retain keyboard focus even if the mouse
is moved off of them. When areas of the screen that are not part of a listed
window are clicked or touched, the grab will become inactive and emit the
cleared signal.

This is useful for implementing dismissal of popup type windows.
```qml
import Quickshell
import Quickshell.Hyprland
import QtQuick.Controls

ShellRoot {
  FloatingWindow {
    id: window

    Button {
      anchors.centerIn: parent
      text: grab.active ? "Remove exclusive focus" : "Take exclusive focus"
      onClicked: grab.active = !grab.active
    }

    HyprlandFocusGrab {
      id: grab
      windows: [ window ]
    }
  }
}
```

[hyprland_focus_grab_v1]: https://github.com/hyprwm/hyprland-protocols/blob/main/protocols/hyprland-global-shortcuts-v1.xml
```

### `HyprlandMonitor`
*import Quickshell.Hyprland* : `QtObject` *[uncreatable]*

**Properties:**
- `height`: `int` *[readonly]*
- `scale`: `real` *[readonly]*
- `name`: `string` *[readonly]*
- `activeWorkspace`: `Quickshell.Hyprland.HyprlandWorkspace` *[readonly]*

  The currently active workspace on this monitor. May be null.
- `focused`: `bool` *[readonly]*

  If the monitor is currently focused.
- `id`: `int` *[readonly]*
- `y`: `int` *[readonly]*
- `width`: `int` *[readonly]*
- `x`: `int` *[readonly]*
- `description`: `string` *[readonly]*
- `lastIpcObject`: `unknown` *[readonly]*

  Last json returned for this monitor, as a javascript object.
  
  > [!WARNING]
  > This is *not* updated unless the monitor object is fetched again from
  > Hyprland. If you need a value that is subject to change and does not have a dedicated
  > property, run `Quickshell.Hyprland.Hyprland.refreshMonitors()` and wait for this property to update.

### `HyprlandToplevel`
*import Quickshell.Hyprland* : `QtObject` *[uncreatable]*

**Properties:**
- `activated`: `bool` *[readonly]*

  Whether the toplevel is active or not
- `address`: `string` *[readonly]*

  Hexadecimal Hyprland window address. Will be an empty string until
  the address is reported.
- `wayland`: `Quickshell.Wayland.Toplevel` *[readonly]*

  The wayland toplevel handle. Will be null intil the address is reported
- `handle`: `Quickshell.Hyprland.HyprlandToplevel` *[readonly]*

  The toplevel handle, exposing the Hyprland toplevel.
  Will be null until the address is reported
- `workspace`: `Quickshell.Hyprland.HyprlandWorkspace` *[readonly]*

  The current workspace of the toplevel (might be null)
- `urgent`: `bool` *[readonly]*

  Whether the client is urgent or not
- `monitor`: `Quickshell.Hyprland.HyprlandMonitor` *[readonly]*

  The current monitor of the toplevel (might be null)
- `title`: `string` *[readonly]*

  The title of the toplevel
- `lastIpcObject`: `unknown` *[readonly]*

  Last json returned for this toplevel, as a javascript object.
  
  > [!WARNING]
  > This is *not* updated unless the toplevel object is fetched again from
  > Hyprland. If you need a value that is subject to change and does not have a dedicated
  > property, run `Quickshell.Hyprland.Hyprland.refreshToplevels()` and wait for this property to update.

**Details:**

```
Represents a window as Hyprland exposes it.
Can also be used as an attached object of a `Quickshell.Wayland.Toplevel`,
to resolve a handle to an Hyprland toplevel.
```

### `HyprlandWindow`
*import Quickshell.Hyprland* : `QtObject` *[uncreatable]*

Hyprland specific QsWindow properties.

**Properties:**
- `opacity`: `real`

  A multiplier for the window's overall opacity, ranging from 1.0 to 0.0. Overall opacity includes the opacity of
  both the window content *and* visual effects such as blur that apply to it.
  
  Default: 1.0
- `visibleMask`: `Quickshell.Region`

  A hint to the compositor that only certain regions of the surface should be rendered.
  This can be used to avoid rendering large empty regions of a window which can increase
  performance, especially if the window is blurred. The mask should include all pixels
  of the window that do not have an alpha value of 0.

**Details:**

```
Allows setting hyprland specific window properties on a `Quickshell.QsWindow` or subclass,
as an attached object.

#### Example
```qml
`Quickshell.PopupWindow` {
  // ...
  HyprlandWindow.opacity: 0.6 // any number or binding
}
```

> [!NOTE]
> Requires at least hyprland 0.47.0, or [hyprland-surface-v1] support.

[hyprland-surface-v1]: https://github.com/hyprwm/hyprland-protocols/blob/main/protocols/hyprland-surface-v1.xml
```

### `HyprlandWorkspace`
*import Quickshell.Hyprland* : `QtObject` *[uncreatable]*

**Properties:**
- `lastIpcObject`: `unknown` *[readonly]*

  Last json returned for this workspace, as a javascript object.
  
  > [!WARNING]
  > This is *not* updated unless the workspace object is fetched again from
  > Hyprland. If you need a value that is subject to change and does not have a dedicated
  > property, run `Quickshell.Hyprland.Hyprland.refreshWorkspaces()` and wait for this property to update.
- `hasFullscreen`: `bool` *[readonly]*

  If this workspace currently has a fullscreen client.
- `toplevels`: `Quickshell.ObjectModel&lt;`unknown`&gt;` *[readonly]*

  List of toplevels on this workspace.
- `monitor`: `Quickshell.Hyprland.HyprlandMonitor` *[readonly]*
- `active`: `bool` *[readonly]*

  If this workspace is currently active on its monitor. See also `Quickshell.Hyprland.HyprlandWorkspace.focused`.
- `name`: `string` *[readonly]*
- `urgent`: `bool` *[readonly]*

  If this workspace has a window that is urgent.
  Becomes always falsed after the workspace is `Quickshell.Hyprland.HyprlandWorkspace.focused`.
- `id`: `int` *[readonly]*
- `focused`: `bool` *[readonly]*

  If this workspace is currently active on a monitor and that monitor is currently
  focused. See also `Quickshell.Hyprland.HyprlandWorkspace.active`.

**Functions:**
- `void` `activate()`

  Activate the workspace.
  
  > [!NOTE]
  > This is equivalent to running
  > ```qml
  > HyprlandIpc.dispatch(`workspace ${workspace.name}`);
  > ```


---

## Quickshell.I3

### `I3`
*import Quickshell.I3* : `QtObject` *[singleton]*

I3/Sway IPC integration

**Properties:**
- `focusedWorkspace`: `Quickshell.I3.I3Workspace` *[readonly]*
- `focusedMonitor`: `Quickshell.I3.I3Monitor` *[readonly]*
- `monitors`: `Quickshell.ObjectModel&lt;`Quickshell.I3.I3Monitor`&gt;` *[readonly]*

  All I3 monitors.
- `socketPath`: `string` *[readonly]*

  Path to the I3 socket
- `workspaces`: `Quickshell.ObjectModel&lt;`Quickshell.I3.I3Workspace`&gt;` *[readonly]*

  All I3 workspaces.

**Signals:**
- `connected()`
- `rawEvent(`event`: `Quickshell.I3.I3Event`)`

**Functions:**
- `void` `dispatch(`request`: `string`)`

  Execute an [I3/Sway command](https://i3wm.org/docs/userguide.html#list_of_commands)
- `Quickshell.I3.I3Monitor` `findMonitorByName(`name`: `string`)`

  Find an I3Monitor using its name, returns null if the monitor doesn't exist.
- `Quickshell.I3.I3Workspace` `findWorkspaceByName(`name`: `string`)`

  Find an I3Workspace using its name, returns null if the workspace doesn't exist.
- `Quickshell.I3.I3Monitor` `monitorFor(`screen`: `Quickshell.ShellScreen`)`

  Return the i3/Sway monitor associated with `screen`
- `void` `refreshMonitors()`

  Refresh monitor information.
- `void` `refreshWorkspaces()`

  Refresh workspace information.

### `I3Event`
*import Quickshell.I3* : `QtObject` *[uncreatable]*

I3/Sway IPC Events

**Properties:**
- `type`: `string` *[readonly]*
- `data`: `string` *[readonly]*

**Details:**

```
Emitted by `Quickshell.I3.I3.rawEvent()`
```

### `I3IpcListener`
*import Quickshell.I3* : `QtObject`

I3/Sway IPC event listener

**Properties:**
- `subscriptions`: `list&lt;`string`&gt;`

  List of [I3/Sway events](https://man.archlinux.org/man/sway-ipc.7.en#EVENTS) to subscribe to.

**Signals:**
- `ipcEvent(`event`: `Quickshell.I3.I3Event`)`

**Details:**

```
#### Example
```qml
I3IpcListener {
  subscriptions: ["input"]
  onIpcEvent: function (event) {
    handleInputEvent(event.data)
  }
}
```
```

### `I3Monitor`
*import Quickshell.I3* : `QtObject` *[uncreatable]*

I3/Sway monitors

**Properties:**
- `activeWorkspace`: `Quickshell.I3.I3Workspace` *[readonly]*

  The currently active workspace on this monitor, May be null.
- `y`: `int` *[readonly]*

  The Y coordinate of this monitor inside the monitor layout
- `focused`: `bool` *[readonly]*

  Whether this monitor is currently in focus
- `focusedWorkspace`: `Quickshell.I3.I3Workspace` *[readonly]*

  Deprecated: See `Quickshell.I3.I3Monitor.activeWorkspace`.
- `scale`: `real` *[readonly]*

  The scaling factor of this monitor, 1 means it runs at native resolution
- `x`: `int` *[readonly]*

  The X coordinate of this monitor inside the monitor layout
- `name`: `string` *[readonly]*

  The name of this monitor
- `id`: `int` *[readonly]*

  The ID of this monitor
- `power`: `bool` *[readonly]*

  Whether this monitor is turned on or not
- `width`: `int` *[readonly]*

  The width in pixels of this monitor
- `height`: `int` *[readonly]*

  The height in pixels of this monitor
- `lastIpcObject`: `unknown` *[readonly]*

  Last JSON returned for this monitor, as a JavaScript object.
  
  This updates every time Quickshell receives an `output` event from i3/Sway

### `I3Workspace`
*import Quickshell.I3* : `QtObject` *[uncreatable]*

I3/Sway workspaces

**Properties:**
- `name`: `string` *[readonly]*

  The name of this workspace
- `monitor`: `Quickshell.I3.I3Monitor` *[readonly]*

  The monitor this workspace is being displayed on
- `active`: `bool` *[readonly]*

  If this workspace is currently active on its monitor. See also `Quickshell.I3.I3Workspace.focused`.
- `focused`: `bool` *[readonly]*

  If this workspace is currently active on a monitor and that monitor is currently
  focused. See also `Quickshell.I3.I3Workspace.active`.
- `lastIpcObject`: `unknown` *[readonly]*

  Last JSON returned for this workspace, as a JavaScript object.
  
  This updates every time we receive a `workspace` event from i3/Sway
- `urgent`: `bool` *[readonly]*

  If a window in this workspace has an urgent notification
- `number`: `int` *[readonly]*

  The number of this workspace
- `num`: `int` *[readonly]*

  Deprecated: use `Quickshell.I3.I3Workspace.number`
- `id`: `int` *[readonly]*

  The ID of this workspace, it is unique for i3/Sway launch

**Functions:**
- `void` `activate()`

  Activate the workspace.
  
  > [!NOTE]
  > This is equivalent to running
  > ```qml
  > I3.dispatch(`workspace number ${workspace.number}`);
  > ```


---

## Quickshell.Io

### `DataStream`
*import Quickshell.Io* : `QtObject` *[uncreatable]*

Data source that can be streamed into a parser.

**Properties:**
- `parser`: `Quickshell.Io.DataStreamParser`

  The parser to stream data from this source into.
  If the parser is null no data will be read.

**Details:**

```
See also: `Quickshell.Io.DataStreamParser`
```

### `DataStreamParser`
*import Quickshell.Io* : `QtObject` *[uncreatable]*

Parser for streamed input data.

**Signals:**
- `read(`data`: `string`)`

  Emitted when data is read from the stream.

**Details:**

```
See also: `Quickshell.Io.DataStream`, `Quickshell.Io.SplitParser`.
```

### `FileView`
*import Quickshell.Io* : `QtObject`

Simple accessor for small files.

**Properties:**
- `atomicWrites`: `bool`

  If true (default), all calls to `Quickshell.Io.FileView.setText()` or `Quickshell.Io.FileView.setData()` will be performed atomically,
  meaning if the write fails for any reason, the file will not be modified.
  
  > [!NOTE]
  > This works by creating another file with the desired content, and renaming
  > it over the existing file if successful.
- `blockWrites`: `bool`

  If true (default false), all calls to `Quickshell.Io.FileView.setText()` or `Quickshell.Io.FileView.setData()` will block the
  UI thread until the write succeeds or fails.
  
  > [!WARNING]
  > Blocking operations should be used carefully to avoid stutters and other performance
  > degradations. Blocking means that your interface **WILL NOT FUNCTION** during the call.
- `blockLoading`: `bool`

  If `Quickshell.Io.FileView.text()` and `Quickshell.Io.FileView.data()` should block all operations until the file is loaded. Defaults to false.
  
  If the file is already loaded, no blocking will occur.
  If a file was loaded, and `Quickshell.Io.FileView.path` was changed to a new file, no blocking will occur.
  
  > [!WARNING]
  > Blocking operations should be used carefully to avoid stutters and other performance
  > degradations. Blocking means that your interface **WILL NOT FUNCTION** during the call.
  >
  > **We recommend you use a blocking load ONLY for files loaded before the windows of your shell
  > are loaded, which happens after `Component.onCompleted` runs for the root component of your shell.**
  >
  > The most reasonable use case would be to load things like configuration files that the program
  > must have available.
- `loaded`: `bool` *[readonly]*

  If a file is currently loaded, which may or may not be the one currently specified by `Quickshell.Io.FileView.path`.
  
  > [!NOTE]
  > If a file is loaded, `Quickshell.Io.FileView.path` is changed, and a new file is loaded,
  > this property will stay true the whole time.
  > If `Quickshell.Io.FileView.path` is set to an empty string to unload the file it will become false.
- `path`: `string`

  The path to the file that should be read, or an empty string to unload the file.
- `blockAllReads`: `bool`

  If `Quickshell.Io.FileView.text()` and `Quickshell.Io.FileView.data()` should block all operations while a file loads. Defaults to false.
  
  This is nearly identical to `Quickshell.Io.FileView.blockLoading`, but will additionally block when
  a file is loaded and `Quickshell.Io.FileView.path` changes.
  
  > [!WARNING]
  > We cannot think of a valid use case for this.
  > You almost definitely want `Quickshell.Io.FileView.blockLoading`.
- `preload`: `bool`

  If the file should be loaded in the background immediately when set. Defaults to true.
  
  This may either increase or decrease the amount of time it takes to load the file
  depending on how large the file is, how fast its storage is, and how you access its data.
- `watchChanges`: `bool`

  If true (defaule false), `Quickshell.Io.FileView.fileChanged()` will be called whenever the content of the file
  changes on disk, including when `Quickshell.Io.FileView.setText()` or `Quickshell.Io.FileView.setData()` are used.
  
  > [!NOTE]
  > You can reload the file's content whenever it changes on disk like so:
  > ```qml
  > FileView {
  >   // ...
  >   watchChanges: true
  >   onFileChanged: this.reload()
  > }
  > ```
- `adapter`: `Quickshell.Io.FileViewAdapter` *[default]*

  In addition to directly reading/writing the file as text, *adapters* can be used to
  expose a file's content in new ways.
  
  An adapter will automatically be given the loaded file's content.
  Its state may be saved with `Quickshell.Io.FileView.writeAdapter()`.
  
  Currently the only adapter is `Quickshell.Io.JsonAdapter`.
- `printErrors`: `bool`

  If true (default), read or write errors will be printed to the quickshell logs.
  If false, all known errors will not be printed.

**Signals:**
- `loaded()`

  Emitted if the file was loaded successfully.
- `saved()`

  Emitted if the file was saved successfully.
- `fileChanged()`

  Emitted if the file changes on disk and `Quickshell.Io.FileView.watchChanges` is true.
- `loadFailed(`error`: `Quickshell.Io.FileViewError`)`

  Emitted if the file failed to load.
- `adapterUpdated()`

  Emitted when the active `Quickshell.Io.FileView.adapter`'s data is changed.
- `saveFailed(`error`: `Quickshell.Io.FileViewError`)`

  Emitted if the file failed to save.

**Functions:**
- `unknown` `data()`

  Returns the data of the file specified by `Quickshell.Io.FileView.path` as an [ArrayBuffer].
  
  If `Quickshell.Io.FileView.blockAllReads` is true, all changes to `Quickshell.Io.FileView.path` will cause the program to block
  when this function is called.
  
  If `Quickshell.Io.FileView.blockLoading` is true, reading this property before the file has been loaded
  will block, but changing `Quickshell.Io.FileView.path` or calling `Quickshell.Io.FileView.reload()` will return the old data
  until the load completes.
  
  If neither is true, an empty buffer will be returned if no file is loaded,
  otherwise it will behave as in the case above.
  
  > [!NOTE]
  > Due to technical limitations, `Quickshell.Io.FileView.data()` could not be a property,
  > however you can treat it like a property, it will trigger property updates
  > as a property would, and the signal `dataChanged()` is present.
  
  [ArrayBuffer]: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/ArrayBuffer
- `void` `reload()`

  Unload the loaded file and reload it, usually in response to changes.
  
  This will not block if `Quickshell.Io.FileView.blockLoading` is set, only if `Quickshell.Io.FileView.blockAllReads` is true.
  It acts the same as changing `Quickshell.Io.FileView.path` to a new file, except loading the same file.
- `void` `setData(`data`: `unknown`)`

  Sets the content of the file specified by `Quickshell.Io.FileView.path` as an [ArrayBuffer].
  
  `Quickshell.Io.FileView.atomicWrites` and `Quickshell.Io.FileView.blockWrites` affect the behavior of this function.
  
  `Quickshell.Io.FileView.saved()` or `Quickshell.Io.FileView.saveFailed()` will be emitted on completion.
- `void` `setText(`text`: `string`)`

  Sets the content of the file specified by `Quickshell.Io.FileView.path` as text.
  
  `Quickshell.Io.FileView.atomicWrites` and `Quickshell.Io.FileView.blockWrites` affect the behavior of this function.
  
  `Quickshell.Io.FileView.saved()` or `Quickshell.Io.FileView.saveFailed()` will be emitted on completion.
  
  [ArrayBuffer]: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/ArrayBuffer
- `string` `text()`

  Returns the data of the file specified by `Quickshell.Io.FileView.path` as text.
  
  If `Quickshell.Io.FileView.blockAllReads` is true, all changes to `Quickshell.Io.FileView.path` will cause the program to block
  when this function is called.
  
  If `Quickshell.Io.FileView.blockLoading` is true, reading this property before the file has been loaded
  will block, but changing `Quickshell.Io.FileView.path` or calling `Quickshell.Io.FileView.reload()` will return the old data
  until the load completes.
  
  If neither is true, an empty string will be returned if no file is loaded,
  otherwise it will behave as in the case above.
  
  > [!NOTE]
  > Due to technical limitations, `Quickshell.Io.FileView.text()` could not be a property,
  > however you can treat it like a property, it will trigger property updates
  > as a property would, and the signal `textChanged()` is present.
- `bool` `waitForJob()`

  Block all operations until the currently running load completes.
  
  > [!WARNING]
  > See `Quickshell.Io.FileView.blockLoading` for an explanation and warning about blocking.
- `void` `writeAdapter()`

  Write the content of the current `Quickshell.Io.FileView.adapter` to the selected file.

**Details:**

```
A reader for small to medium files that don't need seeking/cursor access,
suitable for most text files.

#### Example: Reading a JSON as text
```qml
FileView {
  id: jsonFile
  path: Qt.resolvedUrl("./your.json")
  // Forces the file to be loaded by the time we call JSON.parse().
  // see blockLoading's property documentation for details.
  blockLoading: true
}

readonly property var jsonData: JSON.parse(jsonFile.text())
```

Also see `Quickshell.Io.JsonAdapter` for an alternative way to handle reading and writing JSON files.
```

### `FileViewAdapter`
*import Quickshell.Io* : `QtObject` *[uncreatable]*

**Signals:**
- `adapterUpdated()`

  This signal is fired when data in the adapter changes, and triggers `Quickshell.Io.FileView.adapterUpdated()`.

**Details:**

```
See `Quickshell.Io.FileView.adapter`.
```

### `FileViewError`
*import Quickshell.Io* : `QtObject` *[enum]*

**Functions:**
- `string` `toString(`value`: `Quickshell.Io.FileViewError`)`

**Variants:**
- `Unknown` — An unknown error occurred. Check the logs for details.
- `Success` — No error occurred.
- `FileNotFound` — The file to read does not exist.
- `NotAFile` — The specified path to read/write exists and was not a file.
- `PermissionDenied` — Permission to read/write the file was not granted, or permission

### `IpcHandler`
*import Quickshell.Io* : `QtObject`

Handler for IPC message calls.

**Properties:**
- `target`: `string`

  The target this handler should be accessible from.
  Required and must be unique. May be changed at runtime.
- `enabled`: `bool`

  If the handler should be able to receive calls. Defaults to true.

**Details:**

```
Each IpcHandler is registered into a per-instance map by its unique `Quickshell.Io.IpcHandler.target`.
Functions and properties defined on the IpcHandler can be accessed via `qs ipc`.

#### Handler Functions
IPC handler functions can be called by `qs ipc call` as long as they have at most 10
arguments, and all argument types along with the return type are listed below.

**Argument and return types must be explicitly specified or they will not
be registered.**

##### Arguments
- `string` will be passed to the parameter as is.
- `int` will only accept parameters that can be parsed as an integer.
- `bool` will only accept parameters that are "true", "false", or an integer,
  where 0 will be converted to false, and anything else to true.
- `real` will only accept parameters that can be parsed as a number with
  or without a decimal.
- `color` will accept [named colors] or hex strings (RGB, RRGGBB, AARRGGBB) with
  an optional `#` prefix.

[named colors]: https://doc.qt.io/qt-6/qml-color.html#svg-color-reference

##### Return Type
- `void` will return nothing.
- `string` will be returned as is.
- `int` will be converted to a string and returned.
- `bool` will be converted to "true" or "false" and returned.
- `real` will be converted to a string and returned.
- `color` will be converted to a hex string in the form `#AARRGGBB` and returned.

#### Signals
IPC handler signals can be observed remotely using `qs ipc wait` (one call)
and `qs ipc listen` (many calls). IPC signals may have zero or one argument, where
the argument is one of the types listed above, or no arguments for void.

#### Example
The following example creates ipc functions to control and retrieve the appearance
of a Rectangle.

```qml
FloatingWindow {
  Rectangle {
    id: rect
    anchors.centerIn: parent
    width: 100
    height: 100
    color: "red"
  }

  IpcHandler {
    target: "rect"

    function setColor(color: color): void { rect.color = color; }
    function getColor(): color { return rect.color; }

    function setAngle(angle: real): void { rect.rotation = angle; }
    function getAngle(): real { return rect.rotation; }

    function setRadius(radius: int): void {
      rect.radius = radius;
      this.radiusChanged(radius);
    }

    function getRadius(): int { return rect.radius; }

    signal radiusChanged(newRadius: int);
  }
}
```
The list of registered targets can be inspected using `qs ipc show`.
```sh
$ qs ipc show
target rect
  function setColor(color: color): void
  function getColor(): color
  function setAngle(angle: real): void
  function getAngle(): real
  function setRadius(radius: int): void
  function getRadius(): int
  signal radiusChanged(newRadius: int)
```

and then invoked using `qs ipc call`.
```sh
$ qs ipc call rect setColor orange
$ qs ipc call rect setAngle 40.5
$ qs ipc call rect setRadius 30
$ qs ipc call rect getColor
#ffffa500
$ qs ipc call rect getAngle
40.5
$ qs ipc call rect getRadius
30
```

#### Properties
Properties of an IpcHanlder can be read using `qs ipc prop get` as long as they are
of an IPC compatible type. See the table above for compatible types.
```

### `JsonAdapter`
*import Quickshell.Io* : `Quickshell.Io.FileViewAdapter`

FileView adapter for accessing JSON files.

**Details:**

```
JsonAdapter is a `Quickshell.Io.FileView` adapter that exposes a JSON file as a set of QML
properties that can be read and written to.

Each property defined in a JsonAdapter corresponds to a key in the JSON file.
Supported property types are:
- Primitves (`int`, `bool`, `string`, `real`)
- Sub-object adapters (`Quickshell.Io.JsonObject`)
- JSON objects and arrays, as a `var` type
- Lists of any of the above (`list<string>` etc)

When the `Quickshell.Io.FileView`'s data is loaded, properties of a JsonAdapter or
sub-object adapter (`Quickshell.Io.JsonObject`) are updated if their values have changed.

When properties of a JsonAdapter or sub-object adapter are changed from QML,
`Quickshell.Io.FileView.adapterUpdated()` is emitted, which may be used to save the file's new
state (see `Quickshell.Io.FileView.writeAdapter()`).

### Example
```qml
`Quickshell.Io.FileView` {
  path: "/path/to/file"

  // when changes are made on disk, reload the file's content
  watchChanges: true
  onFileChanged: reload()

  // when changes are made to properties in the adapter, save them
  onAdapterUpdated: writeAdapter()

  JsonAdapter {
    property string myStringProperty: "default value"
    onMyStringPropertyChanged: {
      console.log("myStringProperty was changed via qml or on disk")
    }

    property list<string> stringList: [ "default", "value" ]

    property JsonObject subObject: JsonObject {
      property string subObjectProperty: "default value"
      onSubObjectPropertyChanged: console.log("same as above")
    }

    // works the same way as subObject
    property var inlineJson: { "a": "b" }
  }
}
```

The above snippet produces the JSON document below:
```json
{
   "myStringProperty": "default value",
   "stringList": [
     "default",
     "value"
   ],
   "subObject": {
     "subObjectProperty": "default value"
   },
   "inlineJson": {
     "a": "b"
   }
}
```
```

### `JsonObject`
*import Quickshell.Io* : `QtObject`

**Details:**

```
See `Quickshell.Io.JsonAdapter`.
```

### `Process`
*import Quickshell.Io* : `QtObject`

Child process.

**Properties:**
- `command`: `list&lt;`string`&gt;`

  The command to execute. Each argument is its own string, which means you don't have
  to deal with quoting anything.
  
  If the process is already running changing this property will affect the next
  started process. If the property has been changed after starting a process it will
  return the new value, not the one for the currently running process.
  
  > [!WARNING]
  > This does not run command in a shell. All arguments to the command
  > must be in separate values in the list, e.g. `["echo", "hello"]`
  > and not `["echo hello"]`.
  >
  > Additionally, shell scripts must be run by your shell,
  > e.g. `["sh", "script.sh"]` instead of `["script.sh"]` unless the script
  > has a shebang.
  
  > [!NOTE]
  > You can use `["sh", "-c", <your command>]` to execute your command with
  > the system shell.
- `stdinEnabled`: `bool`

  If stdin is enabled. Defaults to false. If this property is false the process's stdin channel
  will be closed and `Quickshell.Io.Process.write()` will do nothing, even if set back to true.
- `processId`: `variant` *[readonly]*

  The process ID of the running process or `null` if `Quickshell.Io.Process.running` is false.
- `clearEnvironment`: `bool`

  If the process's environment should be cleared prior to applying `Quickshell.Io.Process.environment`.
  Defaults to false.
  
  If true, all environment variables will be removed before the `Quickshell.Io.Process.environment`
  object is applied, meaning the variables listed will be the only ones visible to the process.
  This changes the behavior of `null` to pass in the system value of the variable if present instead
  of removing it.
  
  ```qml
  clearEnvironment: true
  environment: ({
    ADDED: "value",
    PASSED_FROM_SYSTEM: null,
  })
  ```
  
  If the process is already running changing this property will affect the next
  started process. If the property has been changed after starting a process it will
  return the new value, not the one for the currently running process.
- `workingDirectory`: `string`

  The working directory of the process. Defaults to [quickshell's working directory].
  
  If the process is already running changing this property will affect the next
  started process. If the property has been changed after starting a process it will
  return the new value, not the one for the currently running process.
  
  [quickshell's working directory]: ../../quickshell/quickshell#prop.workingDirectory
- `stderr`: `Quickshell.Io.DataStreamParser`

  The parser for stderr. If the parser is null the process's stdout channel will be closed
  and no further data will be read, even if a new parser is attached.
- `environment`: `unknown`

  Environment of the executed process.
  
  This is a javascript object (json). Environment variables can be added by setting
  them to a string and removed by setting them to null (except when `Quickshell.Io.Process.clearEnvironment` is true,
  in which case this behavior is inverted, see `Quickshell.Io.Process.clearEnvironment` for details).
  
  
  ```qml
  environment: ({
    ADDED: "value",
    REMOVED: null,
    "i'm different": "value",
  })
  ```
  
  > [!NOTE]
  > You need to wrap the returned object in () otherwise it won't parse due to javascript ambiguity.
  
  If the process is already running changing this property will affect the next
  started process. If the property has been changed after starting a process it will
  return the new value, not the one for the currently running process.
- `running`: `bool`

  If the process is currently running. Defaults to false.
  
  Setting this property to true will start the process if command has at least
  one element.
  Setting it to false will send SIGTERM. To immediately kill the process,
  use `Quickshell.Io.Process.signal()` with SIGKILL. The process will be killed when
  quickshell dies.
  
  If you want to run the process in a loop, use the onRunningChanged signal handler
  to restart the process.
  ```qml
  Process {
    running: true
    onRunningChanged: if (!running) running = true
  }
  ```
  
  > [!NOTE]
  > See `Quickshell.Io.Process.startDetached()` to prevent the process from being killed by Quickshell
  > if Quickshell is killed or the configuration is reloaded.
- `stdout`: `Quickshell.Io.DataStreamParser`

  The parser for stdout. If the parser is null the process's stdout channel will be closed
  and no further data will be read, even if a new parser is attached.

**Signals:**
- `started()`
- `exited(`exitCode`: `int`, `exitStatus`: `unknown`)`

**Functions:**
- `void` `exec(`context`: `unknown`)`

  Launch a process with the given arguments, stopping any currently running process.
  
  The context parameter can either be a list of command arguments or a JS object with the following fields:
  - `command`: A list containing the command and all its arguments. See `Quickshell.Io.Process.command`.
  - `environment`: Changes to make to the process environment. See `Quickshell.Io.Process.environment`.
  - `clearEnvironment`: Removes all variables from the environment if true.
  - `workingDirectory`: The working directory the command should run in.
  
  Passed parameters will change the values currently set in the process.
  
  > [!WARNING]
  > This does not run command in a shell. All arguments to the command
  > must be in separate values in the list, e.g. `["echo", "hello"]`
  > and not `["echo hello"]`.
  >
  > Additionally, shell scripts must be run by your shell,
  > e.g. `["sh", "script.sh"]` instead of `["script.sh"]` unless the script
  > has a shebang.
  
  > [!NOTE]
  > You can use `["sh", "-c", <your command>]` to execute your command with
  > the system shell.
  
  Calling this function is equivalent to running:
  ```qml
  process.running = false;
  process.command = ...
  process.environment = ...
  process.clearEnvironment = ...
  process.workingDirectory = ...
  process.running = true;
  ```
- `void` `signal(`signal`: `int`)`

  Sends a signal to the process if `Quickshell.Io.Process.running` is true, otherwise does nothing.
- `void` `startDetached()`

  Launches an instance of the process detached from Quickshell.
  
  The subprocess will not be tracked, `Quickshell.Io.Process.running` will be false,
  and the subprocess will not be killed by Quickshell.
  
  This function is equivalent to `Quickshell.Quickshell.execDetached()`.
- `void` `write(`data`: `string`)`

  Writes to the process's stdin. Does nothing if `Quickshell.Io.Process.running` is false.

**Details:**

```
#### Example
```qml
Process {
  running: true
  command: [ "some-command", "arg" ]
  stdout: `Quickshell.Io.StdioCollector` {
    onStreamFinished: console.log(`line read: ${this.text}`)
  }
}
```
```

### `Socket`
*import Quickshell.Io* : `Quickshell.Io.DataStream`

Unix socket listener.

**Properties:**
- `path`: `string`

  The path to connect this socket to when `Quickshell.Io.Socket.connected` is set to true.
  
  Changing this property will have no effect while the connection is active.
- `connected`: `bool`

  Returns if the socket is currently connected.
  
  Writing to this property will set the target connection state and will not
  update the property immediately. Setting the property to false will begin disconnecting
  the socket, and setting it to true will begin connecting the socket if path is not empty.

**Signals:**
- `error(`error`: `unknown`)`

  This signal is sent whenever a socket error is encountered.

**Functions:**
- `void` `flush()`

  Flush any queued writes to the socket.
- `void` `write(`data`: `string`)`

  Write data to the socket. Does nothing if not connected.
  
  Remember to call flush after your last write.

### `SocketServer`
*import Quickshell.Io* : `Quickshell.Reloadable`

Unix socket server.

**Properties:**
- `path`: `string`

  The path to create the socket server at.
  
  Setting this property while the server is active will have no effect.
- `active`: `bool`

  If the socket server is currently active. Defaults to false.
  
  Setting this to false will destroy all active connections and delete
  the socket file on disk.
  
  If path is empty setting this property will have no effect.
- `handler`: `Component`

  Connection handler component. Must create a `Quickshell.Io.Socket`.
  
  The created socket should not set `Quickshell.Io.SocketServer.connected` or `Quickshell.Io.SocketServer.path` or the incoming
  socket connection will be dropped (they will be set by the socket server.)
  Setting `connected` to false on the created socket after connection will
  close and delete it.

**Details:**

```
#### Example
```qml
SocketServer {
  active: true
  path: "/path/too/socket.sock"
  handler: Socket {
    onConnectedChanged: {
      console.log(connected ? "new connection!" : "connection dropped!")
    }
    parser: SplitParser {
      onRead: message => console.log(`read message from socket: ${message}`)
    }
  }
}
```
```

### `SplitParser`
*import Quickshell.Io* : `Quickshell.Io.DataStreamParser`

DataStreamParser for delimited data streams.

**Properties:**
- `splitMarker`: `string`

  The delimiter for parsed data. May be multiple characters. Defaults to `\n`.
  
  If the delimiter is empty read lengths may be arbitrary (whatever is returned by the
  underlying read call.)

**Details:**

```
DataStreamParser for delimited data streams. `Quickshell.Io.DataStreamParser.read()` is emitted once per delimited chunk of the stream.
```

### `StdioCollector`
*import Quickshell.Io* : `Quickshell.Io.DataStreamParser`

DataStreamParser that collects all output into a buffer

**Properties:**
- `waitForEnd`: `bool`

  If true, `Quickshell.Io.StdioCollector.text` and `Quickshell.Io.StdioCollector.data` will not be updated until the stream ends. Defaults to true.
- `data`: `unknown` *[readonly]*

  The stdio buffer exposed as an [ArrayBuffer]. if `Quickshell.Io.StdioCollector.waitForEnd` is true, this will not change
  until the stream ends.
  
  [ArrayBuffer]: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/ArrayBuffer
- `text`: `string` *[readonly]*

  The stdio buffer exposed as text. if `Quickshell.Io.StdioCollector.waitForEnd` is true, this will not change
  until the stream ends.

**Signals:**
- `streamFinished()`

**Details:**

```
StdioCollector collects all process output into a buffer exposed as `Quickshell.Io.StdioCollector.text` or `Quickshell.Io.StdioCollector.data`.
```


---

## Quickshell.Networking

This module exposes Network management APIs provided by a supported network backend.
For now, the only backend available is the NetworkManager DBus interface.
Both DBus and NetworkManager must be running to use it.

See the @@Quickshell.Networking.Networking singleton.

### `ConnectionFailReason`
*import Quickshell.Networking* : `QtObject` *[enum]*

The reason a connection failed.

**Functions:**
- `string` `toString(`reason`: `Quickshell.Networking.ConnectionFailReason`)`

**Variants:**
- `WifiAuthTimeout` — The Wi-Fi connection took too long to authenticate.
- `WifiNetworkLost` — The Wi-Fi network could not be found.
- `NoSecrets` — Secrets were required, but not provided.
- `WifiClientDisconnected` — The Wi-Fi supplicant disconnected.
- `WifiClientFailed` — The Wi-Fi supplicant failed.
- `Unknown` — The connection failed for an unknown reason.

### `ConnectionState`
*import Quickshell.Networking* : `QtObject` *[enum]*

The connection state of a device or network.

**Functions:**
- `string` `toString(`state`: `Quickshell.Networking.ConnectionState`)`

**Variants:**
- `Disconnected`
- `Connected`
- `Disconnecting`
- `Unknown`
- `Connecting`

### `DeviceType`
*import Quickshell.Networking* : `QtObject` *[enum]*

Type of a `Quickshell.Networking.NetworkDevice`.

**Functions:**
- `string` `toString(`type`: `Quickshell.Networking.DeviceType`)`

**Variants:**
- `Wifi`
- `Wired`
- `None`

### `NMSettings`
*import Quickshell.Networking* : `QtObject` *[uncreatable]*

A NetworkManager connection settings profile.

**Properties:**
- `id`: `string` *[readonly]*

  The human-readable unique identifier for the connection.
- `uuid`: `string` *[readonly]*

  A universally unique identifier for the connection.

**Signals:**
- `loaded()`
- `settingsChanged(`settings`: `unknown`)`

**Functions:**
- `void` `clearSecrets()`

  Clear all of the secrets belonging to the settings.
- `void` `forget()`

  Delete the settings.
- `unknown` `read()`

  Get the settings map describing this network configuration.
  
  > [!NOTE]
  > This will never include any secrets required for connection to the network, as those are often protected.
- `void` `write(`settings`: `unknown`)`

  Update the connection with new settings and save the connection to disk.
  Only changed fields need to be included.
  Writing a setting to `null` will remove the setting or reset it to its default.
  
  > [!NOTE]
  > Secrets may be part of the update request,
  > and will be either stored in persistent storage or sent to a Secret Agent for storage,
  > depending on the flags associated with each secret.

### `Network`
*import Quickshell.Networking* : `QtObject` *[uncreatable]*

A network.

**Properties:**
- `stateChanging`: `bool` *[readonly]*

  If the network is currently connecting or disconnecting. Shorthand for checking `Quickshell.Networking.Network.state`.
- `known`: `bool` *[readonly]*

  True if the wifi network has known connection settings saved.
- `nmSettings`: `list&lt;`Quickshell.Networking.NMSettings`&gt;` *[readonly]*

  A list of NetworkManager connection settings profiles for this network.
  
  > [!WARNING]
  > Only valid for the NetworkManager backend.
- `state`: `Quickshell.Networking.ConnectionState` *[readonly]*

  The connectivity state of the network.
- `connected`: `bool` *[readonly]*

  True if the network is connected.
- `name`: `string` *[readonly]*

  The name of the network.
- `device`: `Quickshell.Networking.NetworkDevice` *[readonly]*

  The device this network belongs to.

**Signals:**
- `connectionFailed(`reason`: `Quickshell.Networking.ConnectionFailReason`)`

  Signals that a connection to the network has failed because of the given `Quickshell.Networking.ConnectionFailReason`.

**Functions:**
- `void` `connect()`

  Attempt to connect to the network.
  
  > [!NOTE]
  > If the network is a `Quickshell.Networking.WifiNetwork` and requires secrets, a `Quickshell.Networking.Network.connectionFailed()`
  > signal will be emitted with `NoSecrets`.
  > `Quickshell.Networking.WifiNetwork.connectWithPsk()` can be used to provide secrets.
- `void` `connectWithSettings(`settings`: `Quickshell.Networking.NMSettings`)`

  Attempt to connect to the network with a specific `Quickshell.Networking.Network.nmSettings` entry.
  
  > [!WARNING]
  > Only valid for the NetworkManager backend.
- `void` `disconnect()`

  Disconnect from the network.
- `void` `forget()`

  Forget all connection settings for this network.

**Details:**

```
A network. Networks derived from a `Quickshell.Networking.WifiDevice` are `Quickshell.Networking.WifiNetwork` instances.
```

### `NetworkBackendType`
*import Quickshell.Networking* : `QtObject` *[enum]*

The backend supplying the Network service.

**Functions:**
- `string` `toString(`type`: `Quickshell.Networking.NetworkBackendType`)`

**Variants:**
- `None`
- `NetworkManager`

### `NetworkConnectivity`
*import Quickshell.Networking* : `QtObject` *[enum]*

The degree to which the host can reach the internet.

**Functions:**
- `string` `toString(`conn`: `Quickshell.Networking.NetworkConnectivity`)`

**Variants:**
- `Full` — The host is connected to a network and appears to be able to reach the full internet.
- `Unknown` — Network connectivity is unknown. This means the connectivity checks are disabled or have not run yet.
- `Portal` — The internet connection is hijacked by a captive portal gateway.
- `None` — The host is not connected to any network.
- `Limited` — The host is connected to a network but does not appear to be able to reach the full internet.

### `NetworkDevice`
*import Quickshell.Networking* : `QtObject` *[uncreatable]*

A network device.

**Properties:**
- `address`: `string` *[readonly]*

  The hardware address of the device in the XX:XX:XX:XX:XX:XX format.
- `autoconnect`: `bool`

  True if the device is allowed to autoconnect to a network.
- `connected`: `bool` *[readonly]*

  True if the device is connected.
- `name`: `string` *[readonly]*

  The name of the device's control interface.
- `networks`: `Quickshell.ObjectModel&lt;`Quickshell.Networking.Network`&gt;` *[readonly]*

  A list of available or connected networks for this device.
  
  When the device type is 'Wifi', this model will only contain `Quickshell.Networking.WifiNetwork`.
- `state`: `Quickshell.Networking.ConnectionState` *[readonly]*

  Connection state of the device.
- `type`: `Quickshell.Networking.DeviceType` *[readonly]*

  The device type.
  
  When the device type is `Wifi`, the device object is a `Quickshell.Networking.WifiDevice`.
  When the device type is `Wired`, the device object is a `Quickshell.Networking.WiredDevice`.
  connection and scanning.

**Functions:**
- `void` `disconnect()`

  Disconnects the device and prevents it from automatically activating further connections.

**Details:**

```
The `Quickshell.Networking.NetworkDevice.type` property may be used to determine if this device is a `Quickshell.Networking.WifiDevice` or `Quickshell.Networking.WiredDevice`.
```

### `Networking`
*import Quickshell.Networking* : `QtObject` *[singleton]*

The Network service.

**Properties:**
- `wifiHardwareEnabled`: `bool` *[readonly]*

  State of the rfkill hardware block of all wireless devices.
- `backend`: `Quickshell.Networking.NetworkBackendType` *[readonly]*

  The backend being used to power the Network service.
- `canCheckConnectivity`: `bool` *[readonly]*

  True if the `Quickshell.Networking.Networking.backend` supports connectivity checks.
- `devices`: `Quickshell.ObjectModel&lt;`Quickshell.Networking.NetworkDevice`&gt;` *[readonly]*

  A list of all network devices. Networks are exposed through their respective devices.
- `connectivityCheckEnabled`: `bool`

  True if connectivity checking is enabled.
- `connectivity`: `Quickshell.Networking.NetworkConnectivity` *[readonly]*

  The result of the last connectivity check.
  
  Connectivity checks may require additional configuration depending on your distro.
  
  > [!NOTE]
  > This property can be used to determine if network access is restricted
  > or gated behind a captive portal.
  >
  > If checking for captive portals, `Quickshell.Networking.Networking.checkConnectivity()` should be called after
  > the portal is dismissed to update this property.
- `wifiEnabled`: `bool`

  Switch for the rfkill software block of all wireless devices.

**Functions:**
- `void` `checkConnectivity()`

  Re-check the network connectivity state immediately.
  > [!NOTE]
  > This should be invoked after a user dismisses a web browser that was opened to authenticate via a captive portal.

**Details:**

```
An interface to a network backend (currently only NetworkManager),
which can be used to view, configure, and connect to various networks.
```

### `WifiDevice`
*import Quickshell.Networking* : `Quickshell.Networking.NetworkDevice` *[uncreatable]*

WiFi variant of a `Quickshell.Networking.NetworkDevice`.

**Properties:**
- `mode`: `Quickshell.Networking.WifiDeviceMode` *[readonly]*

  The 802.11 mode the device is in.
- `scannerEnabled`: `bool`

  True when currently scanning for networks.
  When enabled, the scanner populates the device with an active list of available wifi networks.

### `WifiDeviceMode`
*import Quickshell.Networking* : `QtObject` *[enum]*

The 802.11 mode of a `Quickshell.Networking.WifiDevice`.

**Functions:**
- `string` `toString(`mode`: `Quickshell.Networking.WifiDeviceMode`)`

**Variants:**
- `AdHoc` — The device is part of an Ad-Hoc network without a central access point.
- `Station` — The device is a station that can connect to networks.
- `AccessPoint` — The device is a local hotspot/access point.
- `Mesh` — The device is an 802.11s mesh point.
- `Unknown` — The device mode is unknown.

### `WifiNetwork`
*import Quickshell.Networking* : `Quickshell.Networking.Network` *[uncreatable]*

WiFi subtype of `Quickshell.Networking.Network`.

**Properties:**
- `security`: `Quickshell.Networking.WifiSecurityType` *[readonly]*

  The security type of the wifi network.
- `signalStrength`: `real` *[readonly]*

  The current signal strength of the network, from 0.0 to 1.0.

**Functions:**
- `void` `connectWithPsk(`psk`: `string`)`

  Attempt to connect to the network with the given PSK. If the PSK is wrong,
  a `Quickshell.Networking.Network.connectionFailed()` signal will be emitted with `NoSecrets`.
  
  The networking backend may store the PSK for future use with `Quickshell.Networking.Network.connect()`.
  As such, calling that function first is recommended to avoid having to show a
  prompt if not required.
  
  > [!NOTE]
  > PSKs should only be provided when the `Quickshell.Networking.WifiNetwork.security` is one of
  > `WpaPsk`, `Wpa2Psk`, or `Sae`.

### `WifiSecurityType`
*import Quickshell.Networking* : `QtObject` *[enum]*

The security type of a `Quickshell.Networking.WifiNetwork`.

**Functions:**
- `string` `toString(`type`: `Quickshell.Networking.WifiSecurityType`)`

**Variants:**
- `Wpa3SuiteB192`
- `Sae`
- `DynamicWep`
- `Wpa2Psk`
- `WpaPsk`
- `Unknown`
- `WpaEap`
- `StaticWep`
- `Owe`
- `Open`
- `Wpa2Eap`
- `Leap`

### `WiredDevice`
*import Quickshell.Networking* : `Quickshell.Networking.NetworkDevice` *[uncreatable]*

Wired variant of a `Quickshell.Networking.NetworkDevice`.

**Properties:**
- `hasLink`: `bool` *[readonly]*

  True if the wired device has a physical link (cable plugged in).
- `linkSpeed`: `int` *[readonly]*

  The maximum speed of the physical device link, in megabits per second.
- `network`: `Quickshell.Networking.Network` *[readonly]*

  The wired network for this device or `null`.
  
  > [!NOTE]
  > This network is only available when `Quickshell.Networking.WiredDevice.hasLink` is `true`.


---

## Quickshell.Services.Greetd

### `Greetd`
*import Quickshell.Services.Greetd* : `QtObject` *[singleton]*

**Properties:**
- `state`: `Quickshell.Services.Greetd.GreetdState` *[readonly]*

  The current state of the greetd connection.
- `user`: `string` *[readonly]*

  The currently authenticating user.
- `available`: `bool` *[readonly]*

  If the greetd socket is available.

**Signals:**
- `launched()`

  Greetd has acknowledged the launch request and the greeter should quit as soon as possible.
  
  This signal is sent right before quickshell exits automatically if the launch was not specifically
  requested not to exit. You usually don't need to use this signal.
- `error(`error`: `string`)`

  Greetd has encountered an error.
- `readyToLaunch()`

  Authentication has finished successfully and greetd can now launch a session.
- `authFailure(`message`: `string`)`

  Authentication has failed an the session has terminated.
  
  Usually this is something like a timeout or a failed password entry.
- `authMessage(`message`: `string`, `error`: `bool`, `responseRequired`: `bool`, `echoResponse`: `bool`)`

  An authentication message has been sent by greetd.
  - `message` - the text of the message
  - `error` - if the message should be displayed as an error
  - `responseRequired` - if a response via `respond()` is required for this message
  - `echoResponse` - if the response should be displayed in clear text to the user
  
  Note that `error` and `responseRequired` are mutually exclusive.
  
  Errors are sent through `authMessage` when they are recoverable, such as a fingerprint scanner
  not being able to read a finger correctly, while definite failures such as a bad password are
  sent through `authFailure`.

**Functions:**
- `void` `cancelSession()`

  Cancel the active greetd session.
- `void` `createSession(`user`: `string`)`

  Create a greetd session for the given user.
- `void` `launch(`command`: `list&lt;`string`&gt;`)`

  Launch the session, exiting quickshell.
  `Quickshell.Services.Greetd.Greetd.state` must be `GreetdState.ReadyToLaunch` to call this function.
- `void` `launch(`command`: `list&lt;`string`&gt;`, `environment`: `list&lt;`string`&gt;`)`

  Launch the session, exiting quickshell.
  `Quickshell.Services.Greetd.Greetd.state` must be `GreetdState.ReadyToLaunch` to call this function.
- `void` `launch(`command`: `list&lt;`string`&gt;`, `environment`: `list&lt;`string`&gt;`, `quit`: `bool`)`

  Launch the session, exiting quickshell if `Quickshell.Services.Greetd.Greetd.quit` is true.
  `Quickshell.Services.Greetd.Greetd.state` must be `GreetdState.ReadyToLaunch` to call this function.
  
  The `Quickshell.Services.Greetd.Greetd.launched` signal can be used to perform an action after greetd has acknowledged
  the desired session.
  
  > [!WARNING]
  > Note that greetd expects the greeter to terminate as soon as possible
  > after setting a target session, and waiting too long may lead to unexpected behavior
  > such as the greeter restarting.
  >
  > Performing animations and such should be done *before* calling `Quickshell.Services.Greetd.Greetd.launch`.
- `void` `respond(`response`: `string`)`

  Respond to an authentication message.
  
  May only be called in response to an `Quickshell.Services.Greetd.Greetd.authMessage()` with `responseRequired` set to true.

**Details:**

```
This object provides access to a running greetd instance if present.
With it you can authenticate a user and launch a session.

See [the greetd wiki] for instructions on how to set up a graphical greeter.

[the greetd wiki]: https://man.sr.ht/~kennylevinsen/greetd/#setting-up-greetd-with-gtkgreet
```

### `GreetdState`
*import Quickshell.Services.Greetd* : `QtObject` *[enum]*

State of the Greetd connection.

**Functions:**
- `string` `toString(`value`: `Quickshell.Services.Greetd.GreetdState`)`

**Variants:**
- `Authenticating`
- `Launched`
- `ReadyToLaunch`
- `Inactive`
- `Launching`

**Details:**

```
See `Quickshell.Services.Greetd.Greetd.state`.
```


---

## Quickshell.Services.Mpris

### `Mpris`
*import Quickshell.Services.Mpris* : `QtObject` *[singleton]*

**Properties:**
- `players`: `Quickshell.ObjectModel&lt;`Quickshell.Services.Mpris.MprisPlayer`&gt;` *[readonly]*

  All connected MPRIS players.

### `MprisLoopState`
*import Quickshell.Services.Mpris* : `QtObject` *[enum]*

Loop state of an MprisPlayer

**Functions:**
- `string` `toString(`status`: `Quickshell.Services.Mpris.MprisLoopState`)`

**Variants:**
- `Track`
- `None`
- `Playlist`

**Details:**

```
See `Quickshell.Services.Mpris.MprisPlayer.loopState`.
```

### `MprisPlaybackState`
*import Quickshell.Services.Mpris* : `QtObject` *[enum]*

Playback state of an MprisPlayer

**Functions:**
- `string` `toString(`status`: `Quickshell.Services.Mpris.MprisPlaybackState`)`

**Variants:**
- `Playing`
- `Paused`
- `Stopped`

**Details:**

```
See `Quickshell.Services.Mpris.MprisPlayer.playbackState`.
```

### `MprisPlayer`
*import Quickshell.Services.Mpris* : `QtObject` *[uncreatable]*

A media player exposed over MPRIS.

**Properties:**
- `canPause`: `bool` *[readonly]*
- `uniqueId`: `int` *[readonly]*

  An opaque identifier for the current track unique within the current player.
  
  > [!WARNING]
  > This is NOT `mpris:trackid` as that is sometimes missing or nonunique
  > in some players.
- `supportedMimeTypes`: `list&lt;`string`&gt;` *[readonly]*

  Mime types supported by `Quickshell.Services.Mpris.MprisPlayer.openUri()`.
- `canPlay`: `bool` *[readonly]*
- `canRaise`: `bool` *[readonly]*
- `lengthSupported`: `bool` *[readonly]*
- `loopState`: `Quickshell.Services.Mpris.MprisLoopState`

  The loop state of the media player, or `None` if `Quickshell.Services.Mpris.MprisPlayer.loopSupported` is false.
  
  May only be written to if `Quickshell.Services.Mpris.MprisPlayer.canControl` and `Quickshell.Services.Mpris.MprisPlayer.loopSupported` are true.
- `maxRate`: `real` *[readonly]*
- `metadata`: `unknown` *[readonly]*

  Metadata of the current track.
  
  A map of common properties is available [here](https://www.freedesktop.org/wiki/Specifications/mpris-spec/metadata).
  Do not count on any of them actually being present.
  
  Note that the `Quickshell.Services.Mpris.MprisPlayer.trackTitle`, `Quickshell.Services.Mpris.MprisPlayer.trackAlbum`, `Quickshell.Services.Mpris.MprisPlayer.trackAlbumArtist`, `Quickshell.Services.Mpris.MprisPlayer.trackArtist` and `Quickshell.Services.Mpris.MprisPlayer.trackArtUrl`
  properties have extra logic to guard against bad players sending weird metadata, and should
  be used over grabbing the properties directly from the metadata.
- `fullscreen`: `bool`

  If the player is currently shown in fullscreen.
  
  May only be written to if `Quickshell.Services.Mpris.MprisPlayer.canSetFullscreen` is true.
- `minRate`: `real` *[readonly]*
- `positionSupported`: `bool` *[readonly]*
- `trackArtist`: `string` *[readonly]*

  The current track's artist, or an `""` if none was provided.
  
  > [!TIP]
  > Use `player.trackArtist || "Unknown Artist"` to provide a message
  > when no artist is available.
- `rate`: `real`

  The speed the song is playing at, as a multiplier.
  
  Only values between `Quickshell.Services.Mpris.MprisPlayer.minRate` and `Quickshell.Services.Mpris.MprisPlayer.maxRate` (inclusive) may be written to the property.
  Additionally, It is recommended that you only write common values such as `0.25`, `0.5`, `1.0`, `2.0`
  to the property, as media players are free to ignore the value, and are more likely to
  accept common ones.
- `desktopEntry`: `string` *[readonly]*

  The name of the desktop entry for the media player, or an empty string if not provided.
- `length`: `real` *[readonly]*

  The length of the playing track, as seconds, with millisecond precision,
  or the value of `Quickshell.Services.Mpris.MprisPlayer.position` if `Quickshell.Services.Mpris.MprisPlayer.lengthSupported` is false.
- `loopSupported`: `bool` *[readonly]*
- `identity`: `string` *[readonly]*

  The human readable name of the media player.
- `playbackState`: `Quickshell.Services.Mpris.MprisPlaybackState`

  The playback state of the media player.
  
  - If `Quickshell.Services.Mpris.MprisPlayer.canPlay` is false, you cannot assign the `Playing` state.
  - If `Quickshell.Services.Mpris.MprisPlayer.canPause` is false, you cannot assign the `Paused` state.
  - If `Quickshell.Services.Mpris.MprisPlayer.canControl` is false, you cannot assign the `Stopped` state.
  (or any of the others, though their repsective properties will also be false)
- `canGoPrevious`: `bool` *[readonly]*
- `canSeek`: `bool` *[readonly]*
- `canTogglePlaying`: `bool` *[readonly]*
- `dbusName`: `string` *[readonly]*

  The DBus service name of the player.
- `isPlaying`: `bool`

  True if `Quickshell.Services.Mpris.MprisPlayer.playbackState` == `MprisPlaybackState.Playing`.
  
  Setting this property is equivalent to calling `Quickshell.Services.Mpris.MprisPlayer.play()` or `Quickshell.Services.Mpris.MprisPlayer.pause()`.
  You cannot set this property if `Quickshell.Services.Mpris.MprisPlayer.canTogglePlaying` is false.
- `trackTitle`: `string` *[readonly]*

  The title of the current track, or `""` if none was provided.
  
  > [!TIP]
  > Use `player.trackTitle || "Unknown Title"` to provide a message
  > when no title is available.
- `trackArtUrl`: `string` *[readonly]*

  The current track's art url, or `""` if none was provided.
- `volumeSupported`: `bool` *[readonly]*
- `canQuit`: `bool` *[readonly]*
- `volume`: `real`

  The volume of the playing track from 0.0 to 1.0, or 1.0 if `Quickshell.Services.Mpris.MprisPlayer.volumeSupported` is false.
  
  May only be written to if `Quickshell.Services.Mpris.MprisPlayer.canControl` and `Quickshell.Services.Mpris.MprisPlayer.volumeSupported` are true.
- `trackAlbumArtist`: `string` *[readonly]*

  The current track's album artist, or `""` if none was provided.
  
  > [!TIP]
  > Use `player.trackAlbumArtist || "Unknown Album"` to provide a message
  > when no album artist is available.
- `position`: `real`

  The current position in the playing track, as seconds, with millisecond precision,
  or `0` if `Quickshell.Services.Mpris.MprisPlayer.positionSupported` is false.
  
  May only be written to if `Quickshell.Services.Mpris.MprisPlayer.canSeek` and `Quickshell.Services.Mpris.MprisPlayer.positionSupported` are true.
  
  > [!WARNING]
  > To avoid excessive property updates wasting CPU while `position` is not
  > actively monitored, `position` usually will not update reactively, unless a nonlinear
  > change in position occurs, however reading it will always return the current position.
  >
  > If you want to actively monitor the position, the simplest way it to emit the `Quickshell.Services.Mpris.MprisPlayer.positionChanged()`
  > signal manually for the duration you are monitoring it, Using a `FrameAnimation` if you need
  > the value to update smoothly, such as on a slider, or a `Timer` if not, as shown below.
  >
  > ```qml {filename="Using a FrameAnimation"}
  > FrameAnimation {
  >   // only emit the signal when the position is actually changing.
  >   running: player.playbackState == MprisPlaybackState.Playing
  >   // emit the positionChanged signal every frame.
  >   onTriggered: player.positionChanged()
  > }
  > ```
  >
  > ```qml {filename="Using a Timer"}
  > Timer {
  >   // only emit the signal when the position is actually changing.
  >   running: player.playbackState == MprisPlaybackState.Playing
  >   // Make sure the position updates at least once per second.
  >   interval: 1000
  >   repeat: true
  >   // emit the positionChanged signal every second.
  >   onTriggered: player.positionChanged()
  > }
  > ```
- `canSetFullscreen`: `bool` *[readonly]*
- `shuffle`: `bool`

  If the play queue is currently being shuffled, or false if `Quickshell.Services.Mpris.MprisPlayer.shuffleSupported` is false.
  
  May only be written if `Quickshell.Services.Mpris.MprisPlayer.canControl` and `Quickshell.Services.Mpris.MprisPlayer.shuffleSupported` are true.
- `shuffleSupported`: `bool` *[readonly]*
- `canControl`: `bool` *[readonly]*
- `trackAlbum`: `string` *[readonly]*

  The current track's album, or `""` if none was provided.
  
  > [!TIP]
  > Use `player.trackAlbum || "Unknown Album"` to provide a message
  > when no album is available.
- `supportedUriSchemes`: `list&lt;`string`&gt;` *[readonly]*

  Uri schemes supported by `Quickshell.Services.Mpris.MprisPlayer.openUri()`.
- `canGoNext`: `bool` *[readonly]*
- `trackArtists`: `string` *[readonly]*

  > [!ERROR]
  > deprecated in favor of `Quickshell.Services.Mpris.MprisPlayer.trackArtist`.

**Signals:**
- `trackChanged()`

  The track has changed.
  
  All track information properties that were sent by the player
  will be updated immediately following this signal. `Quickshell.Services.Mpris.MprisPlayer.postTrackChanged`
  will be sent after they update.
  
  Track information properties: `Quickshell.Services.Mpris.MprisPlayer.uniqueId`, `Quickshell.Services.Mpris.MprisPlayer.metadata`, `Quickshell.Services.Mpris.MprisPlayer.trackTitle`,
  `Quickshell.Services.Mpris.MprisPlayer.trackArtist`, `Quickshell.Services.Mpris.MprisPlayer.trackAlbum`, `Quickshell.Services.Mpris.MprisPlayer.trackAlbumArtist`, `Quickshell.Services.Mpris.MprisPlayer.trackArtUrl`
  
  > [!WARNING]
  > Some particularly poorly behaved players will update metadata
  > *before* indicating the track has changed.
- `postTrackChanged()`

  Sent after track info related properties have been updated, following `Quickshell.Services.Mpris.MprisPlayer.trackChanged`.
  
  > [!WARNING]
  > It is not safe to assume all track information is up to date after
  > this signal is emitted. A large number of players will update track information,
  > particularly `Quickshell.Services.Mpris.MprisPlayer.trackArtUrl`, slightly after this signal.

**Functions:**
- `void` `next()`

  Play the next song.
  
  May only be called if `Quickshell.Services.Mpris.MprisPlayer.canGoNext` is true.
- `void` `openUri(`uri`: `string`)`

  Open the given URI in the media player.
  
  Many players will silently ignore this, especially if the uri
  does not match `Quickshell.Services.Mpris.MprisPlayer.supportedUriSchemes` and `Quickshell.Services.Mpris.MprisPlayer.supportedMimeTypes`.
- `void` `pause()`

  Equivalent to setting `Quickshell.Services.Mpris.MprisPlayer.playbackState` to `Paused`.
- `void` `play()`

  Equivalent to setting `Quickshell.Services.Mpris.MprisPlayer.playbackState` to `Playing`.
- `void` `previous()`

  Play the previous song, or go back to the beginning of the current one.
  
  May only be called if `Quickshell.Services.Mpris.MprisPlayer.canGoPrevious` is true.
- `void` `quit()`

  Quit the media player.
  
  May only be called if `Quickshell.Services.Mpris.MprisPlayer.canQuit` is true.
- `void` `raise()`

  Bring the media player to the front of the window stack.
  
  May only be called if `Quickshell.Services.Mpris.MprisPlayer.canRaise` is true.
- `void` `seek(`offset`: `real`)`

  Change `position` by an offset.
  
  Even if `Quickshell.Services.Mpris.MprisPlayer.positionSupported` is false and you cannot set `position`,
  this function may work.
  
  May only be called if `Quickshell.Services.Mpris.MprisPlayer.canSeek` is true.
- `void` `stop()`

  Equivalent to setting `Quickshell.Services.Mpris.MprisPlayer.playbackState` to `Stopped`.
- `void` `togglePlaying()`

  Equivalent to calling `Quickshell.Services.Mpris.MprisPlayer.play()` if not playing or `Quickshell.Services.Mpris.MprisPlayer.pause()` if playing.
  
  May only be called if `Quickshell.Services.Mpris.MprisPlayer.canTogglePlaying` is true, which is equivalent to
  `Quickshell.Services.Mpris.MprisPlayer.canPlay` or `Quickshell.Services.Mpris.MprisPlayer.canPause` depending on the current playback state.

**Details:**

```
A media player exposed over MPRIS.

> [!WARNING]
> Support for various functionality and general compliance to
> the MPRIS specification varies wildly by player.
> Always check the associated `canXyz` and `xyzSupported` properties if available.

> [!NOTE]
> The TrackList and Playlist interfaces were not implemented as we could not
> find any media players using them to test against.
```


---

## Quickshell.Services.Notifications

### `Notification`
*import Quickshell.Services.Notifications* : `QtObject` *[uncreatable]*

A notification emitted by a NotificationServer.

**Properties:**
- `lastGeneration`: `bool` *[readonly]*

  If this notification was carried over from the last generation
  when quickshell reloaded.
  
  Notifications from the last generation will only be emitted
  if `Quickshell.Services.Notifications.NotificationServer.keepOnReload` is true.
- `image`: `string` *[readonly]*

  An image associated with the notification.
  
  This image is often something like a profile picture in instant messaging applications.
- `hasActionIcons`: `bool` *[readonly]*

  If actions associated with this notification have icons available.
  
  See `Quickshell.Services.Notifications.NotificationAction.identifier` for details.
- `actions`: `list&lt;`Quickshell.Services.Notifications.NotificationAction`&gt;` *[readonly]*

  Actions that can be taken for this notification.
- `summary`: `string` *[readonly]*

  The image associated with this notification, or "" if none.
- `id`: `int` *[readonly]*

  Id of the notification as given to the client.
- `appIcon`: `string` *[readonly]*

  The sending application's icon. If none was provided, then the icon from an associated
  desktop entry will be retrieved. If none was found then "".
- `resident`: `bool` *[readonly]*

  If true, the notification will not be destroyed after an action is invoked.
- `expireTimeout`: `real` *[readonly]*

  Time in seconds the notification should be valid for
- `hasInlineReply`: `bool` *[readonly]*

  If true, the notification has an inline reply action.
  
  A quick reply text field should be displayed and the reply can be sent using `Quickshell.Services.Notifications.Notification.sendInlineReply()`.
- `tracked`: `bool`

  If the notification is tracked by the notification server.
  
  Setting this property to false is equivalent to calling `Quickshell.Services.Notifications.Notification.dismiss()`.
- `appName`: `string` *[readonly]*

  The sending application's name.
- `transient`: `bool` *[readonly]*

  If true, the notification should skip any kind of persistence function like a notification area.
- `desktopEntry`: `string` *[readonly]*

  The name of the sender's desktop entry or "" if none was supplied.
- `urgency`: `Quickshell.Services.Notifications.NotificationUrgency` *[readonly]*
- `hints`: `unknown` *[readonly]*

  All hints sent by the client application as a javascript object.
  Many common hints are exposed via other properties.
- `inlineReplyPlaceholder`: `string` *[readonly]*

  The placeholder text/button caption for the inline reply.
- `body`: `string` *[readonly]*

**Signals:**
- `closed(`reason`: `Quickshell.Services.Notifications.NotificationCloseReason`)`

  Sent when a notification has been closed.
  
  The notification object will be destroyed as soon as all signal handlers exit.

**Functions:**
- `void` `dismiss()`

  Destroy the notification and hint to the remote application that it was
  explicitly closed by the user.
- `void` `expire()`

  Destroy the notification and hint to the remote application that it has
  timed out an expired.
- `void` `sendInlineReply(`replyText`: `string`)`

  Send an inline reply to the notification with an inline reply action.
  > [!WARNING]
  > This method can only be called if
  > `Quickshell.Services.Notifications.Notification.hasInlineReply` is true
  > and the server has `Quickshell.Services.Notifications.NotificationServer.inlineReplySupported` set to true.

**Details:**

```
A notification emitted by a NotificationServer.

> [!NOTE]
> This type is `Quickshell.Retainable`. It
> can be retained after destruction if necessary.
```

### `NotificationAction`
*import Quickshell.Services.Notifications* : `QtObject` *[uncreatable]*

An action associated with a Notification.

**Properties:**
- `identifier`: `string` *[readonly]*

  The identifier of the action.
  
  When `Quickshell.Services.Notifications.Notification.hasActionIcons` is true, this property will be an icon name.
  When it is false, this property is irrelevant.
- `text`: `string` *[readonly]*

  The localized text that should be displayed on a button.

**Functions:**
- `void` `invoke()`

  Invoke the action. If `Quickshell.Services.Notifications.Notification.resident` is false it will be dismissed.

**Details:**

```
See `Quickshell.Services.Notifications.Notification.actions`.
```

### `NotificationCloseReason`
*import Quickshell.Services.Notifications* : `QtObject` *[enum]*

The reason a Notification was closed.

**Functions:**
- `string` `toString(`value`: `Quickshell.Services.Notifications.NotificationCloseReason`)`

**Variants:**
- `Expired` — The notification expired due to a timeout.
- `CloseRequested` — The remote application requested the notification be removed.
- `Dismissed` — The notification was explicitly dismissed by the user.

**Details:**

```
See `Quickshell.Services.Notifications.Notification.closed()`.
```

### `NotificationServer`
*import Quickshell.Services.Notifications* : `QtObject`

Desktop Notifications Server.

**Properties:**
- `bodyImagesSupported`: `bool`

  If notification body text should be advertised as supporting images as described in [the specification]
  Defaults to false.
  
  Note that returned notifications may still contain images if this property is false, as it is only a hint.
  
  [the specification]: https://specifications.freedesktop.org/notification-spec/notification-spec-latest.html#images
- `actionIconsSupported`: `bool`

  If notification actions should be advertised as supporting the display of icons. Defaults to false.
- `extraHints`: `list&lt;`string`&gt;`

  Extra hints to expose to notification clients.
- `inlineReplySupported`: `bool`

  If the notification server should advertise that it supports inline replies. Defaults to false.
- `imageSupported`: `bool`

  If the notification server should advertise that it supports images. Defaults to false.
- `keepOnReload`: `bool`

  If notifications should be re-emitted when quickshell reloads. Defaults to true.
  
  The `Quickshell.Services.Notifications.Notification.lastGeneration` flag will be
  set on notifications from the prior generation for further filtering/handling.
- `actionsSupported`: `bool`

  If notification actions should be advertised as supported by the notification server. Defaults to false.
- `bodyMarkupSupported`: `bool`

  If notification body text should be advertised as supporting markup as described in [the specification]
  Defaults to false.
  
  Note that returned notifications may still contain markup if this property is false,
  as it is only a hint. By default Text objects will try to render markup. To avoid this
  if any is sent, change `Text.textFormat` to `PlainText`.
- `persistenceSupported`: `bool`

  If the notification server should advertise that it can persist notifications in the background
  after going offscreen. Defaults to false.
- `trackedNotifications`: `Quickshell.ObjectModel&lt;`Quickshell.Services.Notifications.Notification`&gt;` *[readonly]*

  All notifications currently tracked by the server.
- `bodySupported`: `bool`

  If notification body text should be advertised as supported by the notification server.
  Defaults to true.
  
  Note that returned notifications are likely to return body text even if this property is false,
  as it is only a hint.
- `bodyHyperlinksSupported`: `bool`

  If notification body text should be advertised as supporting hyperlinks as described in [the specification]
  Defaults to false.
  
  Note that returned notifications may still contain hyperlinks if this property is false, as it is only a hint.
  
  [the specification]: https://specifications.freedesktop.org/notification-spec/notification-spec-latest.html#hyperlinks

**Signals:**
- `notification(`notification`: `Quickshell.Services.Notifications.Notification`)`

  Sent when a notification is received by the server.
  
  If this notification should not be discarded, set its `tracked` property to true.

**Details:**

```
An implementation of the [Desktop Notifications Specification] for receiving notifications
from external applications.

The server does not advertise most capabilities by default. See the individual properties for details.

[Desktop Notifications Specification]: https://specifications.freedesktop.org/notification-spec/notification-spec-latest.html
```

### `NotificationUrgency`
*import Quickshell.Services.Notifications* : `QtObject` *[enum]*

The urgency level of a Notification.

**Functions:**
- `string` `toString(`value`: `Quickshell.Services.Notifications.NotificationUrgency`)`

**Variants:**
- `Normal`
- `Low`
- `Critical`

**Details:**

```
See `Quickshell.Services.Notifications.Notification.urgency`.
```


---

## Quickshell.Services.Pam

## Writing pam configurations

It is a good idea to write pam configurations specifically for quickshell
if you want to do anything other than match the default login flow.

A good example of this is having a configuration that allows entering a password
or fingerprint in any order.

### Structure of a pam configuration.
Pam configuration files are a list of rules, each on a new line in the following form:
```
<type> <control_flag> <module_path> [options]
```

Each line runs in order.

PamContext currently only works with the `auth` type, as other types require root
access to check.

#### Control flags
The control flags you're likely to use are `required` and `sufficient`.
- `required` rules must pass for authentication to succeed.
- `sufficient` rules will bypass any remaining rules and return on success.

Note that you should have at least one required rule or pam will fail with an undocumented error.

#### Modules
Pam works with a set of modules that handle various authentication mechanisms.
Some common ones include `pam_unix.so` which handles passwords and `pam_fprintd.so`
which handles fingerprints.

These modules have options but none are required for basic functionality.

### Examples

Authenticate with only a password:
```
auth required pam_unix.so
```

Authenticate with only a fingerprint:
```
auth required pam_fprintd.so
```

Try to authenticate with a fingerprint first, but if that fails fall back to a password:
```
auth sufficient pam_fprintd.so
auth required pam_unix.so
```

Require both a fingerprint and a password:
```
auth required pam_fprintd.so
auth required pam_unix.so
```


See also: [Oracle: PAM configuration file](https://docs.oracle.com/cd/E19683-01/816-4883/pam-32/index.html)

### `PamContext`
*import Quickshell.Services.Pam* : `QtObject`

Connection to pam.

**Properties:**
- `messageIsError`: `bool` *[readonly]*

  If the last message should be shown as an error.
- `responseVisible`: `bool` *[readonly]*

  If the user's response should be visible. Only valid when `Quickshell.Services.Pam.PamContext.responseRequired` is true.
- `responseRequired`: `bool` *[readonly]*

  If pam currently wants a response.
  
  Responses can be returned with the `Quickshell.Services.Pam.PamContext.respond()` function.
- `configDirectory`: `string`

  The pam configuration directory to use. Defaults to "/etc/pam.d".
  
  The configuration directory is resolved relative to the current file if not an absolute path.
  
  On FreeBSD this property is ignored as the pam configuration directory cannot be changed.
  
  This property may not be set while `Quickshell.Services.Pam.PamContext.active` is true.
- `message`: `string` *[readonly]*

  The last message sent by pam.
- `active`: `bool`

  If the pam context is actively performing an authentication.
  
  Setting this value behaves exactly the same as calling `Quickshell.Services.Pam.PamContext.start()` and `Quickshell.Services.Pam.PamContext.abort()`.
- `config`: `string`

  The pam configuration to use. Defaults to "login".
  
  The configuration should name a file inside `Quickshell.Services.Pam.PamContext.configDirectory`.
  
  This property may not be set while `Quickshell.Services.Pam.PamContext.active` is true.
- `user`: `string`

  The user to authenticate as. If unset the current user will be used.
  
  This property may not be set while `Quickshell.Services.Pam.PamContext.active` is true.

**Signals:**
- `completed(`result`: `Quickshell.Services.Pam.PamResult`)`

  Emitted whenever authentication completes.
- `error(`error`: `Quickshell.Services.Pam.PamError`)`

  Emitted if pam fails to perform authentication normally.
  
  A `completed(PamResult.Error)` will be emitted after this event.
- `pamMessage()`

  Emitted whenever pam sends a new message, after the change signals for
  `message`, `messageIsError`, and `responseRequired`.

**Functions:**
- `void` `abort()`

  Abort a running authentication session.
- `void` `respond(`response`: `string`)`

  Respond to pam.
  
  May not be called unless `Quickshell.Services.Pam.PamContext.responseRequired` is true.
- `bool` `start()`

  Start an authentication session. Returns if the session was started successfully.

**Details:**

```
Connection to pam. See [the module documentation](../) for pam configuration advice.
```

### `PamError`
*import Quickshell.Services.Pam* : `QtObject` *[enum]*

An error that occurred during an authentication.

**Functions:**
- `string` `toString(`value`: `Quickshell.Services.Pam.PamError`)`

**Variants:**
- `InternalError` — An error occurred inside quickshell's pam interface.
- `TryAuthFailed` — Failed to try to authenticate the user.
- `StartFailed` — Failed to start the pam session.

**Details:**

```
See `Quickshell.Services.Pam.PamContext.error()`.
```

### `PamResult`
*import Quickshell.Services.Pam* : `QtObject` *[enum]*

The result of an authentication.

**Functions:**
- `string` `toString(`value`: `Quickshell.Services.Pam.PamResult`)`

**Variants:**
- `Error` — An error occurred while trying to authenticate.
- `Success` — Authentication was successful.
- `MaxTries` — The authentication method ran out of tries and should not be used again.
- `Failed` — Authentication failed.

**Details:**

```
See `Quickshell.Services.Pam.PamContext.completed()`.
```


---

## Quickshell.Services.Pipewire

### `Pipewire`
*import Quickshell.Services.Pipewire* : `QtObject` *[singleton]*

Contains links to all pipewire objects.

**Properties:**
- `defaultAudioSource`: `Quickshell.Services.Pipewire.PwNode` *[readonly]*

  The default audio source (input) or `null`.
  
  This is the default source currently in use by pipewire, and the one applications
  are currently using.
  
  To set the default source, use `Quickshell.Services.Pipewire.Pipewire.preferredDefaultAudioSource`.
  
  > [!NOTE]
  > When the default source changes, this property may breifly become null.
  > This depends on your hardware.
- `nodes`: `Quickshell.ObjectModel&lt;`Quickshell.Services.Pipewire.PwNode`&gt;` *[readonly]*

  All nodes present in pipewire.
  
  This list contains every node on the system.
  To find a useful subset, filtering with the following properties may be helpful:
  - `Quickshell.Services.Pipewire.PwNode.isStream` - if the node is an application or hardware device.
  - `Quickshell.Services.Pipewire.PwNode.isSink` - if the node is a sink or source.
  - `Quickshell.Services.Pipewire.PwNode.audio` - if non null the node is an audio node.
- `ready`: `bool` *[readonly]*

  This property is true if quickshell has completed its initial sync with
  the pipewire server. If true, nodes, links and sync/source preferences will be
  in a good state.
  
  > [!NOTE]
  > You can use the pipewire object before it is ready, but some nodes/links
  > may be missing, and preference metadata may be null.
- `preferredDefaultAudioSource`: `Quickshell.Services.Pipewire.PwNode`

  The preferred default audio source (input) or `null`.
  
  This is a hint to pipewire telling it which source should be the default when possible.
  `Quickshell.Services.Pipewire.Pipewire.defaultAudioSource` may differ when it is not possible for pipewire to pick this node.
  
  See `Quickshell.Services.Pipewire.Pipewire.defaultAudioSource` for the current default source, regardless of preference.
- `preferredDefaultAudioSink`: `Quickshell.Services.Pipewire.PwNode`

  The preferred default audio sink (output) or `null`.
  
  This is a hint to pipewire telling it which sink should be the default when possible.
  `Quickshell.Services.Pipewire.Pipewire.defaultAudioSink` may differ when it is not possible for pipewire to pick this node.
  
  See `Quickshell.Services.Pipewire.Pipewire.defaultAudioSink` for the current default sink, regardless of preference.
- `links`: `Quickshell.ObjectModel&lt;`Quickshell.Services.Pipewire.PwLink`&gt;` *[readonly]*

  All links present in pipewire.
  
  Links connect pipewire nodes to each other, and can be used to determine
  their relationship.
  
  If you already have a node you want to check for connections to,
  use `Quickshell.Services.Pipewire.PwNodeLinkTracker` instead of filtering this list.
  
  > [!NOTE]
  > Multiple links may exist between the same nodes. See `Quickshell.Services.Pipewire.Pipewire.linkGroups`
  > for a deduplicated list containing only one entry per link between nodes.
- `linkGroups`: `Quickshell.ObjectModel&lt;`Quickshell.Services.Pipewire.PwLinkGroup`&gt;` *[readonly]*

  All link groups present in pipewire.
  
  The same as `Quickshell.Services.Pipewire.Pipewire.links` but deduplicated.
  
  If you already have a node you want to check for connections to,
  use `Quickshell.Services.Pipewire.PwNodeLinkTracker` instead of filtering this list.
- `defaultAudioSink`: `Quickshell.Services.Pipewire.PwNode` *[readonly]*

  The default audio sink (output) or `null`.
  
  This is the default sink currently in use by pipewire, and the one applications
  are currently using.
  
  To set the default sink, use `Quickshell.Services.Pipewire.Pipewire.preferredDefaultAudioSink`.
  
  > [!NOTE]
  > When the default sink changes, this property may breifly become null.
  > This depends on your hardware.

### `PwAudioChannel`
*import Quickshell.Services.Pipewire* : `QtObject` *[enum]*

Audio channel of a pipewire node.

**Functions:**
- `string` `toString(`value`: `Quickshell.Services.Pipewire.PwAudioChannel`)`

  Print a human readable representation of the given channel,
  including aux and custom channel ranges.

**Variants:**
- `FrontCenterHigh`
- `SideLeft`
- `BottomCenter`
- `TopSideRight`
- `FrontRightWide`
- `BottomRightCenter`
- `LowFrequencyEffects2`
- `TopFrontRightCenter`
- `LowFrequencyEffects`
- `FrontLeftHigh`
- `BottomLeftCenter`
- `RearCenter`
- `TopRearRight`
- `RearLeft`
- `FrontLeft`
- `RearLeftCenter`
- `TopFrontCenter`
- `TopSideLeft`
- `FrontLeftCenter`
- `AuxRangeEnd` — The end of the aux channel range.
- `SideRight`
- `AuxRangeStart` — The start of the aux channel range.
- `TopFrontLeft`
- `RearRightCenter`
- `Unknown`
- `Mono`
- `TopRearCenter`
- `CustomRangeStart` — The end of the custom channel range.
- `NA`
- `TopCenter`
- `FrontRightHigh`
- `FrontRight`
- `TopFrontLeftCenter`
- `LowFrequencyEffectsRight`
- `FrontRightCenter`
- `LowFrequencyEffectsLeft`
- `RearRight`
- `TopFrontRight`
- `FrontLeftWide`
- `TopRearLeft`
- `FrontCenter`

**Details:**

```
See `Quickshell.Services.Pipewire.PwNodeAudio.channels`.
```

### `PwLink`
*import Quickshell.Services.Pipewire* : `QtObject` *[uncreatable]*

A connection between pipewire nodes.

**Properties:**
- `target`: `Quickshell.Services.Pipewire.PwNode` *[readonly]*

  The node that is *receiving* information. (the sink)
- `id`: `int` *[readonly]*

  The pipewire object id of the link.
  
  Mainly useful for debugging. you can inspect the link directly
  with `pw-cli i <id>`.
- `state`: `Quickshell.Services.Pipewire.PwLinkState` *[readonly]*

  The current state of the link.
  
  > [!WARNING]
  > This property is invalid unless the node is bound using `Quickshell.Services.Pipewire.PwObjectTracker`.
- `source`: `Quickshell.Services.Pipewire.PwNode` *[readonly]*

  The node that is *sending* information. (the source)

**Details:**

```
Note that there is one link per *channel* of a connection between nodes.
You usually want `Quickshell.Services.Pipewire.PwLinkGroup`.
```

### `PwLinkGroup`
*import Quickshell.Services.Pipewire* : `QtObject` *[uncreatable]*

A group of connections between pipewire nodes.

**Properties:**
- `target`: `Quickshell.Services.Pipewire.PwNode` *[readonly]*

  The node that is *receiving* information. (the sink)
- `state`: `Quickshell.Services.Pipewire.PwLinkState` *[readonly]*

  The current state of the link group.
  
  > [!WARNING]
  > This property is invalid unless the node is bound using `Quickshell.Services.Pipewire.PwObjectTracker`.
- `source`: `Quickshell.Services.Pipewire.PwNode` *[readonly]*

  The node that is *sending* information. (the source)

**Details:**

```
A group of connections between pipewire nodes, one per source->target pair.
```

### `PwLinkState`
*import Quickshell.Services.Pipewire* : `QtObject` *[enum]*

State of a pipewire link.

**Functions:**
- `string` `toString(`value`: `Quickshell.Services.Pipewire.PwLinkState`)`

**Variants:**
- `Allocating`
- `Active`
- `Paused`
- `Error`
- `Init`
- `Unlinked`
- `Negotiating`

**Details:**

```
See `Quickshell.Services.Pipewire.PwLink.state`.
```

### `PwNode`
*import Quickshell.Services.Pipewire* : `QtObject` *[uncreatable]*

A node in the pipewire connection graph.

**Properties:**
- `isSink`: `bool` *[readonly]*

  If `true`, then the node accepts audio input from other nodes,
  if `false` the node outputs audio to other nodes.
- `ready`: `bool` *[readonly]*

  True if the node is fully bound and ready to use.
  
  > [!NOTE]
  > The node may be used before it is fully bound, but some data
  > may be missing or incorrect.
- `name`: `string` *[readonly]*

  The node's name, corresponding to the object's `node.name` property.
- `type`: `unknown` *[readonly]*

  The type of this node. Reflects Pipewire's [media.class](https://docs.pipewire.org/page_man_pipewire-props_7.html).
- `description`: `string` *[readonly]*

  The node's description, corresponding to the object's `node.description` property.
  
  May be empty. Generally more human readable than `Quickshell.Services.Pipewire.PwNode.name`.
- `nickname`: `string` *[readonly]*

  The node's nickname, corresponding to the object's `node.nickname` property.
  
  May be empty. Generally but not always more human readable than `Quickshell.Services.Pipewire.PwNode.description`.
- `id`: `int` *[readonly]*

  The pipewire object id of the node.
  
  Mainly useful for debugging. You can inspect the node directly
  with `pw-cli i <id>`.
- `isStream`: `bool` *[readonly]*

  If `true` then the node is likely to be a program, if `false` it is likely to be
  a hardware device.
- `properties`: `unknown` *[readonly]*

  The property set present on the node, as an object containing key-value pairs.
  You can inspect this directly with `pw-cli i <id>`.
  
  A few properties of note, which may or may not be present:
  - `application.name` - A suggested human readable name for the node.
  - `application.icon-name` - The name of an icon recommended to display for the node.
  - `media.name` - A description of the currently playing media.
    (more likely to be present than `media.title` and `media.artist`)
  - `media.title` - The title of the currently playing media.
  - `media.artist` - The artist of the currently playing media.
  
  > [!WARNING]
  > This property is invalid unless the node is bound using `Quickshell.Services.Pipewire.PwObjectTracker`.
- `audio`: `Quickshell.Services.Pipewire.PwNodeAudio` *[readonly]*

  Extra information present only if the node sends or receives audio.
  
  The presence or absence of this property can be used to determine if a node
  manages audio, regardless of if it is bound. If non null, the node is an audio node.

### `PwNodeAudio`
*import Quickshell.Services.Pipewire* : `QtObject` *[uncreatable]*

Audio specific properties of pipewire nodes.

**Properties:**
- `volume`: `real`

  The average volume over all channels of the node.
  Setting this property modifies the volume of all channels proportionately.
  
  > [!WARNING]
  > This property is invalid unless the node is bound using `Quickshell.Services.Pipewire.PwObjectTracker`.
- `muted`: `bool`

  If the node is currently muted. Setting this property changes the mute state.
  
  > [!WARNING]
  > This property is invalid unless the node is bound using `Quickshell.Services.Pipewire.PwObjectTracker`.
- `channels`: `list&lt;`Quickshell.Services.Pipewire.PwAudioChannel`&gt;` *[readonly]*

  The audio channels present on the node.
  
  > [!WARNING]
  > This property is invalid unless the node is bound using `Quickshell.Services.Pipewire.PwObjectTracker`.
- `volumes`: `list&lt;`real`&gt;`

  The volumes of each audio channel individually. Each entry corresponds to
  the volume of the channel at the same index in `Quickshell.Services.Pipewire.PwNodeAudio.channels`. `Quickshell.Services.Pipewire.PwNodeAudio.volumes` and `Quickshell.Services.Pipewire.PwNodeAudio.channels`
  will always be the same length.
  
  > [!WARNING]
  > This property is invalid unless the node is bound using `Quickshell.Services.Pipewire.PwObjectTracker`.

**Details:**

```
Extra properties of a `Quickshell.Services.Pipewire.PwNode` if the node is an audio node.

See `Quickshell.Services.Pipewire.PwNode.audio`.
```

### `PwNodeLinkTracker`
*import Quickshell.Services.Pipewire* : `QtObject`

Tracks non-monitor link connections to a given node.

**Properties:**
- `node`: `Quickshell.Services.Pipewire.PwNode`

  The node to track connections to.
- `linkGroups`: `list&lt;`Quickshell.Services.Pipewire.PwLinkGroup`&gt;` *[readonly]*

  Link groups connected to the given node, excluding monitors.
  
  If the node is a sink, links which target the node will be tracked.
  If the node is a source, links which source the node will be tracked.

### `PwNodePeakMonitor`
*import Quickshell.Services.Pipewire* : `QtObject`

Monitors peak levels of an audio node.

**Properties:**
- `enabled`: `bool`

  If true, the monitor is actively capturing and computing peaks. Defaults to true.
- `node`: `Quickshell.Services.Pipewire.PwNode`

  The node to monitor. Must be an audio node.
- `channels`: `list&lt;`Quickshell.Services.Pipewire.PwAudioChannel`&gt;` *[readonly]*

  Channel positions for the captured format. Length matches `Quickshell.Services.Pipewire.PwNodePeakMonitor.peaks`.
- `peak`: `real` *[readonly]*

  Maximum value of `Quickshell.Services.Pipewire.PwNodePeakMonitor.peaks`.
- `peaks`: `list&lt;`real`&gt;` *[readonly]*

  Per-channel peak noise levels (0.0-1.0). Length matches `Quickshell.Services.Pipewire.PwNodePeakMonitor.channels`.
  
  The channel's volume does not affect this property.

**Details:**

```
Tracks volume peaks for a node across all its channels.

The peak monitor binds nodes similarly to `Quickshell.Services.Pipewire.PwObjectTracker` when enabled.
```

### `PwNodeType`
*import Quickshell.Services.Pipewire* : `QtObject` *[singleton]*

The type of a pipewire node.

**Functions:**
- `string` `toString(`type`: `unknown`)`

**Details:**

```
Use bitwise comparisons to filter for audio, video, sink, source or stream nodes
```

### `PwObjectTracker`
*import Quickshell.Services.Pipewire* : `QtObject`

Binds pipewire objects.

**Properties:**
- `objects`: `list&lt;`QtObject`&gt;`

  The list of objects to bind. May contain nulls.

**Details:**

```
PwObjectTracker binds every node given in its `Quickshell.Services.Pipewire.PwObjectTracker.objects` list.

#### Object Binding
By default, pipewire objects are unbound. Unbound objects only have a subset of
information available for use or modification. **Binding an object makes all of its
properties available for use or modification if applicable.**

Properties that require their object be bound to use are clearly marked. You do not
need to bind the object unless mentioned in the description of the property you
want to use.
```


---

## Quickshell.Services.Polkit

## Purpose of a Polkit Agent

PolKit is a system for privileged applications to query if a user is permitted to execute an action.
You have probably seen it in the form of a "Please enter your password to continue with X" dialog box before.
This dialog box is presented by your *PolKit agent*, it is a process running as your user that accepts authentication requests from the *daemon* and presents them to you to accept or deny.

This service enables writing a PolKit agent in Quickshell.

## Implementing a Polkit Agent

The backend logic of communicating with the daemon is handled by the @@Quickshell.Services.Polkit.PolkitAgent object.
It exposes incoming requests via @@Quickshell.Services.Polkit.PolkitAgent.flow and provides appropriate signals.

### Flow of an authentication request

Incoming authentication requests are queued in the order that they arrive.
If none is queued, a request starts processing right away.
Otherwise, it will wait until prior requests are done.

A request starts by emitting the @@Quickshell.Services.Polkit.PolkitAgent.authenticationRequestStarted signal.
At this point, information like the action to be performed and permitted users that can authenticate is available.

An authentication *session* for the request is immediately started, which internally starts a PAM conversation that is likely to prompt for user input.
* Additional prompts may be shared with the user by way of the @@Quickshell.Services.Polkit.AuthFlow.supplementaryMessageChanged / @@Quickshell.Services.Polkit.AuthFlow.supplementaryIsErrorChanged signals and the @@Quickshell.Services.Polkit.AuthFlow.supplementaryMessage and @@Quickshell.Services.Polkit.AuthFlow.supplementaryIsError properties. A common message might be 'Please input your password'.
* An input request is forwarded via the @@Quickshell.Services.Polkit.AuthFlow.isResponseRequiredChanged / @@Quickshell.Services.Polkit.AuthFlow.inputPromptChanged / @@Quickshell.Services.Polkit.AuthFlow.responseVisibleChanged signals and the corresponding properties. Note that the request specifies whether the text box should show the typed input on screen or replace it with placeholders.

User replies can be submitted via the @@Quickshell.Services.Polkit.AuthFlow.submit method.
A conversation can take multiple turns, for example if second factors are involved.

If authentication fails, we automatically create a fresh session so the user can try again.
The @@Quickshell.Services.Polkit.AuthFlow.authenticationFailed signal is emitted in this case.

If authentication is successful, you receive the @@Quickshell.Services.Polkit.AuthFlow.authenticationSucceeded signal. At this point, the dialog can be closed.
If additional requests are queued, you will receive the @@Quickshell.Services.Polkit.PolkitAgent.authenticationRequestStarted signal again.

#### Cancelled requests

Requests may either be canceled by the user or the PolKit daemon.
In this case, we clean up any state and proceed to the next request, if any.

If the request was cancelled by the daemon and not the user, you also receive the @@Quickshell.Services.Polkit.AuthFlow.authenticationRequestCancelled signal.

### `AuthFlow`
*import Quickshell.Services.Polkit* : `QtObject` *[uncreatable]*

**Properties:**
- `actionId`: `string` *[readonly]*

  The action ID represents the action that is being authorized.
  
  This is a machine-readable identifier.
- `responseVisible`: `bool` *[readonly]*

  Indicates whether the user's response should be visible. (e.g. for passwords this should be false)
- `cookie`: `string` *[readonly]*

  A cookie that identifies this authentication request.
  
  This is an internal identifier and not recommended to show to users.
- `inputPrompt`: `string` *[readonly]*

  This message is used to prompt the user for required input.
- `iconName`: `string` *[readonly]*

  The icon to present to the user in association with the message.
  
  The icon name follows the [FreeDesktop icon naming specification](https://specifications.freedesktop.org/icon-naming-spec/icon-naming-spec-latest.html).
  Use `Quickshell.Quickshell.iconPath()` to resolve the icon name to an
  actual file path for display.
- `isSuccessful`: `bool` *[readonly]*

  Indicates whether the authentication request was successful.
- `selectedIdentity`: `unknown`

  The identity that will be used to authenticate.
  
  Changing this will abort any ongoing authentication conversations and start a new one.
- `supplementaryMessage`: `string` *[readonly]*

  An additional message to present to the user.
  
  This may be used to show errors or supplementary information.
  See `Quickshell.Services.Polkit.AuthFlow.supplementaryIsError` to determine if this is an error message.
- `isCancelled`: `bool` *[readonly]*

  Indicates whether the current authentication request was cancelled.
- `identities`: `list&lt;`unknown`&gt;` *[readonly]*

  The list of identities that may be used to authenticate.
  
  Each identity may be a user or a group. You may select any of them to
  authenticate by setting `Quickshell.Services.Polkit.AuthFlow.selectedIdentity`. By default, the first identity
  in the list is selected.
- `supplementaryIsError`: `bool` *[readonly]*

  Indicates whether the supplementary message is an error.
- `isCompleted`: `bool` *[readonly]*

  Has the authentication request been completed.
- `failed`: `bool` *[readonly]*

  Indicates whether an authentication attempt has failed at least once during this authentication flow.
- `isResponseRequired`: `bool` *[readonly]*

  Indicates that a response from the user is required from the user,
  typically a password.
- `message`: `string` *[readonly]*

  The main message to present to the user.

**Functions:**
- `void` `cancelAuthenticationRequest()`

  Cancel the ongoing authentication request from the user side.
- `void` `submit(`value`: `string`)`

  Submit a response to a request that was previously emitted. Typically the password.

### `PolkitAgent`
*import Quickshell.Services.Polkit* : `QtObject`

**Properties:**
- `path`: `string`

  The D-Bus path that this agent listener will use.
  
  If not set, a default of /org/quickshell/Polkit will be used.
- `flow`: `Quickshell.Services.Polkit.AuthFlow` *[readonly]*

  The current authentication state if an authentication request is active.
  
  Null when no authentication request is active.
- `isActive`: `bool` *[readonly]*

  Indicates an ongoing authentication request.
  
  If this is true, other properties such as `Quickshell.Services.Polkit.PolkitAgent.message` and `Quickshell.Services.Polkit.PolkitAgent.iconName` will
  also be populated with relevant information.
- `isRegistered`: `bool` *[readonly]*

  Indicates whether the agent registered successfully and is in use.


---

## Quickshell.Services.SystemTray

### `Category`
*import Quickshell.Services.SystemTray*

Category of a StatusNotifierItem.

**Variants:**
- `Hardware` — Hardware controls like battery indicators or volume control.
- `Communications` — Communication related applications such as instant messengers or email clients.
- `SystemServices` — System services such as IMEs or disk indexing.
- `ApplicationStatus` — The fallback category for general applications or anything that does

**Details:**

```
See `Quickshell.Services.SystemTray.StatusNotifierItem.category`.
```

### `Status`
*import Quickshell.Services.SystemTray*

Status of a StatusNotifierItem.

**Variants:**
- `Passive` — A passive item does not convey important information and can be considered idle. You may want to hide these.
- `NeedsAttention` — An item that needs attention conveys very important information such as low battery.
- `Active` — An active item may have information more important than a passive one and you probably do not want to hide it.

**Details:**

```
See `Quickshell.Services.SystemTray.StatusNotifierItem.status`.
```

### `SystemTray`
*import Quickshell.Services.SystemTray* : `QtObject` *[singleton]*

System tray

**Properties:**
- `items`: `Quickshell.ObjectModel&lt;`Quickshell.Services.SystemTray.SystemTrayItem`&gt;` *[readonly]*

  List of all system tray icons.

**Details:**

```
Referencing the SystemTray singleton will make quickshell start tracking
system tray contents, which are updated as the tray changes, and can be
accessed via the `Quickshell.Services.SystemTray.SystemTray.items` property.
```

### `SystemTrayItem`
*import Quickshell.Services.SystemTray* : `QtObject` *[uncreatable]*

An item in the system tray.

**Properties:**
- `hasMenu`: `bool` *[readonly]*

  If this tray item has an associated menu accessible via `Quickshell.Services.SystemTray.SystemTrayItem.display()` or `Quickshell.Services.SystemTray.SystemTrayItem.menu`.
- `status`: `Quickshell.Services.SystemTray.Status` *[readonly]*
- `menu`: `unknown` *[readonly]*

  A handle to the menu associated with this tray item, if any.
  
  Can be displayed with `Quickshell.QsMenuAnchor` or `Quickshell.QsMenuOpener`.
- `title`: `string` *[readonly]*

  Text that describes the application.
- `category`: `Quickshell.Services.SystemTray.Category` *[readonly]*
- `onlyMenu`: `bool` *[readonly]*

  If this tray item only offers a menu and activation will do nothing.
- `tooltipTitle`: `string` *[readonly]*
- `icon`: `string` *[readonly]*

  Icon source string, usable as an Image source.
- `tooltipDescription`: `string` *[readonly]*
- `id`: `string` *[readonly]*

  A name unique to the application, such as its name.

**Signals:**
- `ready()`

**Functions:**
- `void` `activate()`

  Primary activation action, generally triggered via a left click.
- `void` `display(`parentWindow`: `QtObject`, `relativeX`: `int`, `relativeY`: `int`)`

  Display a platform menu at the given location relative to the parent window.
- `void` `scroll(`delta`: `int`, `horizontal`: `bool`)`

  Scroll action, such as changing volume on a mixer.
- `void` `secondaryActivate()`

  Secondary activation action, generally triggered via a middle click.

**Details:**

```
A system tray item, roughly conforming to the [kde/freedesktop spec]
(there is no real spec, we just implemented whatever seemed to actually be used).

[kde/freedesktop spec]: https://www.freedesktop.org/wiki/Specifications/StatusNotifierItem/StatusNotifierItem/
```


---

## Quickshell.Services.UPower

### `PerformanceDegradationReason`
*import Quickshell.Services.UPower* : `QtObject` *[enum]*

Reason for performance degradation exposed by the PowerProfiles service.

**Functions:**
- `string` `toString(`reason`: `Quickshell.Services.UPower.PerformanceDegradationReason`)`

**Variants:**
- `HighTemperature` — Performance has been reduced due to high system temperatures.
- `None` — Performance has not been degraded in a way power-profiles-daemon can detect.
- `LapDetected` — Performance has been reduced due to the computer's lap detection function,

**Details:**

```
See `Quickshell.Services.UPower.PowerProfiles.degradationReason` for more information.
```

### `PowerProfile`
*import Quickshell.Services.UPower* : `QtObject` *[enum]*

Power profile exposed by the PowerProfiles service.

**Functions:**
- `string` `toString(`profile`: `Quickshell.Services.UPower.PowerProfile`)`

**Variants:**
- `PowerSaver` — This profile will limit system performance in order to save power.
- `Performance` — This profile will maximize performance at the cost of power consumption.
- `Balanced` — This profile is the default, and will attempt to strike a balance

**Details:**

```
See `Quickshell.Services.UPower.PowerProfiles`.
```

### `PowerProfiles`
*import Quickshell.Services.UPower* : `QtObject` *[singleton]*

Provides access to the Power Profiles service.

**Properties:**
- `hasPerformanceProfile`: `bool` *[readonly]*

  If the system has a performance profile.
  
  If this property is false, your system does not have a performance
  profile known to power-profiles-daemon.
- `degradationReason`: `Quickshell.Services.UPower.PerformanceDegradationReason` *[readonly]*

  If power-profiles-daemon detects degraded system performance, the reason
  for the degradation will be present here.
- `holds`: `list&lt;`unknown`&gt;` *[readonly]*

  Power profile holds created by other applications.
  
  This property returns a `powerProfileHold` object, which has the following properties.
  - `profile` - The `Quickshell.Services.UPower.PowerProfile` held by the application.
  - `applicationId` - A string identifying the application
  - `reason` - The reason the application has given for holding the profile.
  
  Applications may "hold" a power profile in place for their lifetime, such
  as a game holding Performance mode or a system daemon holding Power Saver mode
  when reaching a battery threshold. If the user selects a different profile explicitly
  (e.g. by setting `Quickshell.Services.UPower.PowerProfiles.profile`) all holds will be removed.
  
  Multiple applications may hold a power profile, however if multiple applications request
  profiles than `PowerSaver` will win over `Performance`. Only `Performance` and `PowerSaver`
  profiles may be held.
- `profile`: `Quickshell.Services.UPower.PowerProfile`

  The current power profile.
  
  This property may be set to change the system's power profile, however
  it cannot be set to `Performance` unless `Quickshell.Services.UPower.PowerProfiles.hasPerformanceProfile` is true.

**Details:**

```
An interface to the UPower [power profiles daemon], which can be
used to view and manage power profiles.

> [!NOTE]
> The power profiles daemon must be installed to use this service.
> Installing UPower does not necessarily install the power profiles daemon.

[power profiles daemon]: https://gitlab.freedesktop.org/upower/power-profiles-daemon
```

### `UPower`
*import Quickshell.Services.UPower* : `QtObject` *[singleton]*

Provides access to the UPower service.

**Properties:**
- `onBattery`: `bool` *[readonly]*

  If the system is currently running on battery power, or discharging.
- `devices`: `Quickshell.ObjectModel&lt;`Quickshell.Services.UPower.UPowerDevice`&gt;` *[readonly]*

  All connected UPower devices.
- `displayDevice`: `Quickshell.Services.UPower.UPowerDevice` *[readonly]*

  UPower's DisplayDevice for your system. Cannot be null,
  but might not be initialized (check `Quickshell.Services.UPower.UPowerDevice.ready` if you need to know).
  
  This is an aggregate device and not a physical one, meaning you will not find it in `Quickshell.Services.UPower.UPower.devices`.
  It is typically the device that is used for displaying information in desktop environments.

**Details:**

```
An interface to the [UPower daemon], which can be used to
view battery and power statistics for your computer and
connected devices.

> [!NOTE]
> The UPower daemon must be installed to use this service.

[UPower daemon]: https://upower.freedesktop.org
```

### `UPowerDevice`
*import Quickshell.Services.UPower* : `QtObject` *[uncreatable]*

A device exposed through the UPower system service.

**Properties:**
- `powerSupply`: `bool` *[readonly]*

  If the device is a power supply for your computer and can provide charge.
- `state`: `Quickshell.Services.UPower.UPowerDeviceState` *[readonly]*

  Current state of the device.
- `energy`: `real` *[readonly]*

  Current energy level of the device in watt-hours.
- `ready`: `bool` *[readonly]*

  If device statistics have been queried for this device yet.
  This will be true for all devices returned from `Quickshell.Services.UPower.UPower.devices`, but not the default
  device, which may be returned before it is ready to avoid returning null.
- `energyCapacity`: `real` *[readonly]*

  Maximum energy capacity of the device in watt-hours
- `timeToEmpty`: `real` *[readonly]*

  Estimated time until the device is fully discharged, in seconds.
  
  Will be set to `0` if charging.
- `type`: `Quickshell.Networking.DeviceType` *[readonly]*

  The type of device.
- `percentage`: `real` *[readonly]*

  Current charge level as a percentage.
  
  This would be equivalent to `Quickshell.Services.UPower.UPowerDevice.energy` / `Quickshell.Services.UPower.UPowerDevice.energyCapacity`.
- `changeRate`: `real` *[readonly]*

  Rate of energy change in watts (positive when charging, negative when discharging).
- `isLaptopBattery`: `bool` *[readonly]*

  If the device is a laptop battery or not. Use this to check if your device is a valid battery.
  
  This will be equivalent to `Quickshell.Services.UPower.UPowerDevice.type` == Battery && `Quickshell.Services.UPower.UPowerDevice.powerSupply` == true.
- `healthPercentage`: `real` *[readonly]*

  Health of the device as a percentage of its original health.
- `model`: `string` *[readonly]*

  Model name of the device. Unlikely to be useful for internal devices.
- `iconName`: `string` *[readonly]*

  Name of the icon representing the current state of the device, or an empty string if not provided.
- `nativePath`: `string` *[readonly]*

  Native path of the device specific to your OS.
- `healthSupported`: `bool` *[readonly]*
- `isPresent`: `bool` *[readonly]*

  If the power source is present in the bay or slot, useful for hot-removable batteries.
  
  If the device `type` is not `Battery`, then the property will be invalid.
- `timeToFull`: `real` *[readonly]*

  Estimated time until the device is fully charged, in seconds.
  
  Will be set to `0` if discharging.

### `UPowerDeviceState`
*import Quickshell.Services.UPower* : `QtObject` *[enum]*

Power state of a UPower device.

**Functions:**
- `string` `toString(`status`: `Quickshell.Services.UPower.UPowerDeviceState`)`

**Variants:**
- `Empty`
- `PendingDischarge` — The device is waiting to be discharged after being unplugged.
- `Discharging`
- `Unknown`
- `FullyCharged`
- `PendingCharge` — The device is waiting to be charged after it was plugged in.
- `Charging`

**Details:**

```
See `Quickshell.Services.UPower.UPowerDevice.state`.
```

### `UPowerDeviceType`
*import Quickshell.Services.UPower* : `QtObject` *[enum]*

Type of a UPower device.

**Functions:**
- `string` `toString(`type`: `Quickshell.Networking.DeviceType`)`

**Variants:**
- `Mouse`
- `Pen`
- `RemoteControl`
- `Monitor`
- `Tablet`
- `OtherAudio`
- `Headphones`
- `Keyboard`
- `Unknown`
- `LinePower`
- `BluetoothGeneric`
- `Camera`
- `Video`
- `Speakers`
- `Touchpad`
- `Battery`
- `Phone`
- `Printer`
- `Computer`
- `Headset`
- `Ups`
- `Scanner`
- `MediaPlayer`
- `Modem`
- `Wearable`
- `Pda`
- `Network`
- `Toy`
- `GamingInput`

**Details:**

```
See `Quickshell.Services.UPower.UPowerDevice.type`.
```


---

## Quickshell.Wayland

### `BackgroundEffect`
*import Quickshell.Wayland* : `QtObject` *[uncreatable]*

Background blur effect for Wayland surfaces.

**Properties:**
- `blurRegion`: `Quickshell.Region`

  Region to blur behind the surface. Set to null to remove blur.

**Details:**

```
Applies background blur behind a `Quickshell.QsWindow` or subclass,
as an attached object, using the [ext-background-effect-v1] Wayland protocol.

> [!NOTE]
> Using a background effect requires the compositor support the
> [ext-background-effect-v1] protocol.

[ext-background-effect-v1]: https://wayland.app/protocols/ext-background-effect-v1

#### Example
```qml
`Quickshell.PanelWindow` {
  id: root
  color: "#80000000"

  BackgroundEffect.blurRegion: Region { item: root.contentItem }
}
```
```

### `IdleInhibitor`
*import Quickshell.Wayland* : `QtObject`

Prevents a wayland session from idling

**Properties:**
- `enabled`: `bool`

  If the idle inhibitor should be enabled. Defaults to false.
- `window`: `QtObject`

  The window to associate the idle inhibitor with. This may be used by the compositor
  to determine if the inhibitor should be respected.
  
  Must be set to a non null value to enable the inhibitor.

**Details:**

```
If an idle daemon is running, it may perform actions such as locking the screen
or putting the computer to sleep.

An idle inhibitor prevents a wayland session from being marked as idle, if compositor
defined heuristics determine the window the inhibitor is attached to is important.

A compositor will usually consider a `Quickshell.PanelWindow` or
a focused `Quickshell.FloatingWindow` to be important.

> [!NOTE]
> Using an idle inhibitor requires the compositor support the [idle-inhibit-unstable-v1] protocol.

[idle-inhibit-unstable-v1]: https://wayland.app/protocols/idle-inhibit-unstable-v1
```

### `IdleMonitor`
*import Quickshell.Wayland* : `QtObject`

Provides a notification when a wayland session is makred idle

**Properties:**
- `isIdle`: `bool` *[readonly]*

  This property is true if the user has been idle for at least `Quickshell.Wayland.IdleMonitor.timeout`.
  What is considered to be idle is influenced by `Quickshell.Wayland.IdleMonitor.respectInhibitors`.
- `timeout`: `real`

  The amount of time in seconds the idle monitor should wait before reporting an idle state.
  
  Defaults to zero, which reports idle status immediately.
- `enabled`: `bool`

  If the idle monitor should be enabled. Defaults to true.
- `respectInhibitors`: `bool`

  When set to true, `Quickshell.Wayland.IdleMonitor.isIdle` will depend on both user interaction and active idle inhibitors.
  When false, the value will depend solely on user interaction. Defaults to true.

**Details:**

```
An idle monitor detects when the user stops providing input for a period of time.

> [!NOTE]
> Using an idle monitor requires the compositor support the [ext-idle-notify-v1] protocol.

[ext-idle-notify-v1]: https://wayland.app/protocols/ext-idle-notify-v1
```

### `ScreencopyView`
*import Quickshell.Wayland* : `Item`

Displays a video stream from other windows or a monitor.

**Properties:**
- `live`: `bool`

  If true, a live video feed from the capture source will be displayed instead of a still image.
  Defaults to false.
- `captureSource`: `QtObject`

  The object to capture from. Accepts any of the following:
  - `null` - Clears the displayed image.
  - `Quickshell.ShellScreen` - A monitor.
    Requires a compositor that supports `wlr-screencopy-unstable`
    or both `ext-image-copy-capture-v1` and `ext-capture-source-v1`.
  - `Quickshell.Wayland.Toplevel` - A toplevel window.
    Requires a compositor that supports `hyprland-toplevel-export-v1`.
- `paintCursor`: `bool`

  If true, the system cursor will be painted on the image. Defaults to false.
- `constraintSize`: `unknown`

  If nonzero, the width and height constraints set for this property will constrain those
  dimensions of the ScreencopyView's implicit size, maintaining the image's aspect ratio.
- `sourceSize`: `size` *[readonly]*

  The size of the source image. Valid when `Quickshell.Wayland.ScreencopyView.hasContent` is true.
- `hasContent`: `bool` *[readonly]*

  If true, the view has content ready to display. Content is not always immediately available,
  and this property can be used to avoid displaying it until ready.

**Signals:**
- `stopped()`

  The compositor has ended the video stream. Attempting to restart it may or may not work.

**Functions:**
- `void` `captureFrame()`

  Capture a single frame. Has no effect if `Quickshell.Wayland.ScreencopyView.live` is true.

**Details:**

```
ScreencopyView displays live video streams or single captured frames from valid
capture sources. See `Quickshell.Wayland.ScreencopyView.captureSource` for details on which objects are accepted.
```

### `ShortcutInhibitor`
*import Quickshell.Wayland* : `QtObject`

Prevents compositor keyboard shortcuts from being triggered

**Properties:**
- `active`: `bool` *[readonly]*

  Whether the inhibitor is currently active. The inhibitor is only active if `Quickshell.Wayland.ShortcutInhibitor.enabled` is true,
  `Quickshell.Wayland.ShortcutInhibitor.window` has keyboard focus, and the compositor grants the inhibit request.
  
  The compositor may deactivate the inhibitor at any time (for example, if the user requests
  normal shortcuts to be restored). When deactivated by the compositor, the inhibitor cannot be
  programmatically reactivated.
- `window`: `QtObject`

  The window to associate the shortcuts inhibitor with.
  The inhibitor will only inhibit shortcuts pressed while this window has keyboard focus.
  
  Must be set to a non null value to enable the inhibitor.
- `enabled`: `bool`

  If the shortcuts inhibitor should be enabled. Defaults to false.

**Signals:**
- `cancelled()`

  Sent if the compositor cancels the inhibitor while it is active.

**Details:**

```
A shortcuts inhibitor prevents the compositor from processing its own keyboard shortcuts
for the focused surface. This allows applications to receive key events for shortcuts
that would normally be handled by the compositor.

The inhibitor only takes effect when the associated window is focused and the inhibitor
is enabled. The compositor may choose to ignore inhibitor requests based on its policy.

> [!NOTE]
> Using a shortcuts inhibitor requires the compositor support the [keyboard-shortcuts-inhibit-unstable-v1] protocol.

[keyboard-shortcuts-inhibit-unstable-v1]: https://wayland.app/protocols/keyboard-shortcuts-inhibit-unstable-v1
```

### `Toplevel`
*import Quickshell.Wayland* : `QtObject` *[uncreatable]*

Window from another application.

**Properties:**
- `activated`: `bool` *[readonly]*

  If the window is currently activated or focused.
  
  Activation can be requested with the `Quickshell.Wayland.Toplevel.activate()` function.
- `fullscreen`: `bool`

  If the window is currently fullscreen.
  
  Fullscreen can be requested by setting this property, though it may
  be ignored by the compositor.
  Fullscreen can be requested on a specific screen with the `Quickshell.Wayland.Toplevel.fullscreenOn()` function.
- `minimized`: `bool`

  If the window is currently minimized.
  
  Minimization can be requested by setting this property, though it may
  be ignored by the compositor.
- `maximized`: `bool`

  If the window is currently maximized.
  
  Maximization can be requested by setting this property, though it may
  be ignored by the compositor.
- `appId`: `string` *[readonly]*
- `title`: `string` *[readonly]*
- `parent`: `Quickshell.Wayland.Toplevel` *[readonly]*

  Parent toplevel if this toplevel is a modal/dialog, otherwise null.
- `screens`: `list&lt;`Quickshell.ShellScreen`&gt;` *[readonly]*

  Screens the toplevel is currently visible on.
  Screens are listed in the order they have been added by the compositor.
  
  > [!NOTE]
  > Some compositors only list a single screen, even if a window is visible on multiple.

**Signals:**
- `closed()`

**Functions:**
- `void` `activate()`

  Request that this toplevel is activated.
  The request may be ignored by the compositor.
- `void` `close()`

  Request that this toplevel is closed.
  The request may be ignored by the compositor or the application.
- `void` `fullscreenOn(`screen`: `Quickshell.ShellScreen`)`

  Request that this toplevel is fullscreened on a specific screen.
  The request may be ignored by the compositor.
- `void` `setRectangle(`window`: `QtObject`, `rect`: `rect`)`

  Provide a hint to the compositor where the visual representation
  of this toplevel is relative to a quickshell window.
  This hint can be used visually in operations like minimization.
- `void` `unsetRectangle()`

**Details:**

```
A window/toplevel from another application, retrievable from
the `Quickshell.Wayland.ToplevelManager`.
```

### `ToplevelManager`
*import Quickshell.Wayland* : `QtObject` *[singleton]*

Exposes a list of Toplevels.

**Properties:**
- `activeToplevel`: `Quickshell.Wayland.Toplevel` *[readonly]*

  Active toplevel or null.
  
  > [!NOTE]
  > If multiple are active, this will be the most recently activated one.
  > Usually compositors will not report more than one toplevel as active at a time.
- `toplevels`: `Quickshell.ObjectModel&lt;`Quickshell.Wayland.Toplevel`&gt;` *[readonly]*

  All toplevel windows exposed by the compositor.

**Details:**

```
Exposes a list of windows from other applications as `Quickshell.Wayland.Toplevel`s via the
[zwlr-foreign-toplevel-management-v1](https://wayland.app/protocols/wlr-foreign-toplevel-management-unstable-v1)
wayland protocol.
```

### `WlSessionLock`
*import Quickshell.Wayland* : `Quickshell.Reloadable`

Wayland session locker.

**Properties:**
- `locked`: `bool`

  Controls the lock state.
  
  > [!WARNING]
  > Only one WlSessionLock may be locked at a time. Attempting to enable a lock while
  > another lock is enabled will do nothing.
- `secure`: `bool` *[readonly]*

  The compositor lock state.
  
  This is set to true once the compositor has confirmed all screens are covered with locks.
- `surface`: `Component` *[default]*

  The surface that will be created for each screen. Must create a `Quickshell.Wayland.WlSessionLockSurface`.

**Details:**

```
Wayland session lock implemented using the [ext_session_lock_v1] protocol.

WlSessionLock will create an instance of its `surface` component for every screen when
`locked` is set to true. The `surface` component must create a `Quickshell.Wayland.WlSessionLockSurface`
which will be displayed on each screen.

The below example will create a session lock that disappears when the button is clicked.
```qml
WlSessionLock {
  id: lock

  WlSessionLockSurface {
    Button {
      text: "unlock me"
      onClicked: lock.locked = false
    }
  }
}

// ...
lock.locked = true
```

> [!WARNING]
> If the WlSessionLock is destroyed or quickshell exits without setting `locked`
> to false, conformant compositors will leave the screen locked and painted with a solid
> color.
>
> This is what makes the session lock secure. The lock dying will not expose your session,
> but it will render it inoperable.

[ext_session_lock_v1]: https://wayland.app/protocols/ext-session-lock-v1
```

### `WlSessionLockSurface`
*import Quickshell.Wayland* : `Quickshell.Reloadable`

Surface to display with a `WlSessionLock`.

**Properties:**
- `width`: `int` *[readonly]*
- `visible`: `bool` *[readonly]*

  If the surface has been made visible.
  
  Note: SessionLockSurfaces will never become invisible, they will only be destroyed.
- `screen`: `Quickshell.ShellScreen` *[readonly]*

  The screen that the surface is displayed on.
- `color`: `color`

  The background color of the window. Defaults to white.
  
  > [!WARNING]
  > This seems to behave weirdly when using transparent colors on some systems.
  > Using a colored content item over a transparent window is the recommended way to work around this:
  > ```qml
  > ProxyWindow {
  >   Rectangle {
  >     anchors.fill: parent
  >     color: "#20ffffff"
  >
  >     // your content here
  >   }
  > }
  > ```
  > ... but you probably shouldn't make a transparent lock,
  > and most compositors will ignore an attempt to do so.
- `height`: `int` *[readonly]*
- `data`: `list&lt;`QtObject`&gt;` *[default]* *[readonly]*
- `contentItem`: `Item` *[readonly]*

**Details:**

```
Surface displayed by a `Quickshell.Wayland.WlSessionLock` when it is locked.
```

### `WlrKeyboardFocus`
*import Quickshell.Wayland*

WlrLayershell keyboard focus mode

**Variants:**
- `Exclusive` — Exclusive access to the keyboard, locking out all other windows.
- `OnDemand` — Access to the keyboard as determined by the operating system.
- `None` — No keyboard input will be accepted.

**Details:**

```
See `Quickshell.Wayland.WlrLayershell.keyboardFocus`.
```

### `WlrLayer`
*import Quickshell.Wayland*

WlrLayershell layer.

**Variants:**
- `Top` — Commonly used for panels, app launchers, and docks.
- `Overlay` — Usually renders over fullscreen windows
- `Background` — Below bottom
- `Bottom` — Above background, usually below windows

**Details:**

```
See `Quickshell.Wayland.WlrLayershell.layer`.
```

### `WlrLayershell`
*import Quickshell.Wayland* : `Quickshell.PanelWindow`

Wlroots layershell window

**Properties:**
- `keyboardFocus`: `Quickshell.Wayland.WlrKeyboardFocus`

  The degree of keyboard focus taken. Defaults to `KeyboardFocus.None`.
- `layer`: `Quickshell.Wayland.WlrLayer`

  The shell layer the window sits in. Defaults to `WlrLayer.Top`.
- `namespace`: `string`

  Similar to the class property of windows. Can be used to identify the window to external tools.
  
  Cannot be set after windowConnected.

**Details:**

```
Decorationless window that can be attached to the screen edges using the [zwlr_layer_shell_v1] protocol.

#### Attached object
`WlrLayershell` works as an attached object of `Quickshell.PanelWindow` which you should use instead if you can,
as it is platform independent.

```qml
PanelWindow {
  // When PanelWindow is backed with WlrLayershell this will work
  WlrLayershell.layer: WlrLayer.Bottom
}
```

To maintain platform compatibility you can dynamically set layershell specific properties.
```qml
PanelWindow {
  Component.onCompleted: {
    if (this.WlrLayershell != null) {
      this.WlrLayershell.layer = WlrLayer.Bottom;
    }
  }
}
```

[zwlr_layer_shell_v1]: https://wayland.app/protocols/wlr-layer-shell-unstable-v1
```


---

## Quickshell.Widgets

### `ClippingRectangle`
*import Quickshell.Widgets* : `Item`

Rectangle capable of clipping content inside its border.

**Properties:**
- `children`: `unknown`

  Visual children of the ClippingRectangle's `Quickshell.Widgets.ClippingRectangle.contentItem`. (`list<Item>`).
  
  See `Item.children` for details.
- `topRightRadius`: `real`

  Radius of the top right corner. Defaults to `Quickshell.Widgets.ClippingRectangle.radius`.
- `topLeftRadius`: `real`

  Radius of the top left corner. Defaults to `Quickshell.Widgets.ClippingRectangle.radius`.
- `color`: `color`

  The background color of the rectangle, which goes under its content.
- `bottomLeftRadius`: `real`

  Radius of the bottom left corner. Defaults to `Quickshell.Widgets.ClippingRectangle.radius`.
- `antialiasing`: `bool`

  If the rectangle should be antialiased.
  
  Defaults to true if any corner has a non-zero radius, otherwise false.
- `contentUnderBorder`: `bool`

  If content should be displayed underneath the border.
  
  Defaults to false, does nothing if the border is opaque.
- `contentItem`: `unknown` *[readonly]*

  The item containing the rectangle's content.
  There is usually no reason to use this directly.
- `data`: `unknown` *[default]*

  Data of the ClippingRectangle's `Quickshell.Widgets.ClippingRectangle.contentItem`. (`list<QtObject>`).
  
  See `Item.data` for details.
- `radius`: `real`

  Radius of all corners. Defaults to 0.
- `border`: `unknown`

  See `Rectangle.border`.
- `bottomRightRadius`: `real`

  Radius of the bottom right corner. Defaults to `Quickshell.Widgets.ClippingRectangle.radius`.
- `contentInsideBorder`: `bool`

  If the content item should be resized to fit inside the border.
  
  Defaults to `!contentUnderBorder`. Most useful when combined with
  `anchors.fill: parent` on an item passed to the ClippingRectangle.

**Details:**

```
> [!WARNING]
> This type requires at least Qt 6.7.

This is a specialized version of `Rectangle` that clips content
inside of its border, including rounded rectangles. It costs more than
`Rectangle`, so it should not be used unless you need to clip
items inside of it to the border.
```

### `ClippingWrapperRectangle`
*import Quickshell.Widgets*

ClippingRectangle that handles sizes and positioning for a single visual child.

**Properties:**
- `margin`: `real`

  The default for `Quickshell.Widgets.ClippingWrapperRectangle.topMargin`, `Quickshell.Widgets.ClippingWrapperRectangle.bottomMargin`, `Quickshell.Widgets.ClippingWrapperRectangle.leftMargin` and `Quickshell.Widgets.ClippingWrapperRectangle.rightMargin`.
  Defaults to 0.
- `rightMargin`: `real`

  The requested right margin of the content item, not counting `Quickshell.Widgets.ClippingWrapperRectangle.extraMargin`.
  
  Defaults to `Quickshell.Widgets.ClippingWrapperRectangle.margin`, and may be reset by assigning `undefined`.
- `topMargin`: `real`

  The requested top margin of the content item, not counting `Quickshell.Widgets.ClippingWrapperRectangle.extraMargin`.
  
  Defaults to `Quickshell.Widgets.ClippingWrapperRectangle.margin`, and may be reset by assigning `undefined`.
- `resizeChild`: `bool`

  Determines if child item should be resized larger than its implicit size if
  the parent is resized larger than its implicit size. Defaults to true.
- `implicitHeight`: `real`

  Overrides the implicit height of the wrapper.
  
  Defaults to the implicit width of the content item plus its top and bottom margin,
  and may be reset by assigning `undefined`.
- `extraMargin`: `real`

  An extra margin applied in addition to `Quickshell.Widgets.ClippingWrapperRectangle.topMargin`, `Quickshell.Widgets.ClippingWrapperRectangle.bottomMargin`,
  `Quickshell.Widgets.ClippingWrapperRectangle.leftMargin`, and `Quickshell.Widgets.ClippingWrapperRectangle.rightMargin`.
  If `Quickshell.Widgets.ClippingWrapperRectangle.contentInsideBorder` is true, the rectangle's border width will be added
  to this property. Defaults to 0.
- `implicitWidth`: `real`

  Overrides the implicit width of the wrapper.
  
  Defaults to the implicit width of the content item plus its left and right margin,
  and may be reset by assigning `undefined`.
- `child`: `unknown`

  See `Quickshell.Widgets.WrapperManager.child` for details.
- `leftMargin`: `real`

  The requested left margin of the content item, not counting `Quickshell.Widgets.ClippingWrapperRectangle.extraMargin`.
  
  Defaults to `Quickshell.Widgets.ClippingWrapperRectangle.margin`, and may be reset by assigning `undefined`.
- `bottomMargin`: `real`

  The requested bottom margin of the content item, not counting `Quickshell.Widgets.ClippingWrapperRectangle.extraMargin`.
  
  Defaults to `Quickshell.Widgets.ClippingWrapperRectangle.margin`, and may be reset by assigning `undefined`.

**Details:**

```
This component is useful for adding a clipping border or background rectangle to
a child item. If you don't need clipping, use `Quickshell.Widgets.WrapperRectangle`.

> [!NOTE]
> ClippingWrapperRectangle is a `Quickshell.Widgets.MarginWrapperManager` based component.
> See its documentation for information on how margins and sizes are calculated.

> [!WARNING]
> You should not set `Quickshell.Widgets.Item.x`, `Quickshell.Widgets.Item.y`, `Quickshell.Widgets.Item.width`,
> `Quickshell.Widgets.Item.height` or `Quickshell.Widgets.Item.anchors` on the child item, as they are used
> by WrapperItem to position it. Instead set `Quickshell.Widgets.Item.implicitWidth` and
> `Quickshell.Widgets.Item.implicitHeight`.
```

### `IconImage`
*import Quickshell.Widgets* : `Item`

Image component for displaying widget/icon style images.

**Properties:**
- `implicitSize`: `real`

  The suggested size of the image. This is used as a default
  for `Item.implicitWidth` and `Item.implicitHeight`.
- `mipmap`: `bool`

  If the image should be mipmap filtered. Defaults to false.
  See `Image.mipmap`.
  
  Try enabling this if your image is significantly scaled down
  and looks bad because of it.
- `asynchronous`: `bool`

  If the image should be loaded asynchronously. Defaults to false.
  See `Image.asynchronous`.
- `actualSize`: `real` *[readonly]*

  The actual size the image will be displayed at.
- `status`: `unknown`

  The load status of the image. See `Image.status`.
- `backer`: `Image`

  The `Image` backing this object.
  
  This is useful if you need to access more functionality than
  exposed by IconImage.
- `source`: `string`

  URL of the image. Defaults to an empty string.
  See `Image.source`.

**Details:**

```
This is a specialization of `Image` configured for icon-style images,
designed to make it easier to use correctly. If you need more control, use
`Image` directly.

The image's aspect raito is assumed to be 1:1. If it is not 1:1, padding
will be added to make it 1:1. This is currently applied before the actual
aspect ratio of the image is taken into account, and may change in a future
release.

You should use it for:
- Icons for custom buttons
- Status indicator icons
- System tray icons
- Things similar to the above.

Do not use it for:
- Big images
- Images that change size frequently
- Anything that doesn't feel like an icon.

> [!NOTE]
> More information about many of these properties can be found in
> the documentation for `Image`.
```

### `MarginWrapperManager`
*import Quickshell.Widgets* : `Quickshell.Widgets.WrapperManager`

Helper object for applying sizes and margins to a single child item.

**Properties:**
- `rightMargin`: `real`

  The requested right margin of the content item, not counting `Quickshell.Widgets.MarginWrapperManager.extraMargin`.
  
  Defaults to `Quickshell.Widgets.MarginWrapperManager.margin`, and may be reset by assigning `undefined`.
- `extraMargin`: `real`

  An extra margin applied in addition to `Quickshell.Widgets.MarginWrapperManager.topMargin`, `Quickshell.Widgets.MarginWrapperManager.bottomMargin`,
  `Quickshell.Widgets.MarginWrapperManager.leftMargin`, and `Quickshell.Widgets.MarginWrapperManager.rightMargin`. Defaults to 0.
- `leftMargin`: `real`

  The requested left margin of the content item, not counting `Quickshell.Widgets.MarginWrapperManager.extraMargin`.
  
  Defaults to `Quickshell.Widgets.MarginWrapperManager.margin`, and may be reset by assigning `undefined`.
- `topMargin`: `real`

  The requested top margin of the content item, not counting `Quickshell.Widgets.MarginWrapperManager.extraMargin`.
  
  Defaults to `Quickshell.Widgets.MarginWrapperManager.margin`, and may be reset by assigning `undefined`.
- `bottomMargin`: `real`

  The requested bottom margin of the content item, not counting `Quickshell.Widgets.MarginWrapperManager.extraMargin`.
  
  Defaults to `Quickshell.Widgets.MarginWrapperManager.margin`, and may be reset by assigning `undefined`.
- `implicitHeight`: `real`

  Overrides the implicit height of the wrapper.
  
  Defaults to the implicit width of the content item plus its top and bottom margin,
  and may be reset by assigning `undefined`.
- `implicitWidth`: `real`

  Overrides the implicit width of the wrapper.
  
  Defaults to the implicit width of the content item plus its left and right margin,
  and may be reset by assigning `undefined`.
- `resizeChild`: `bool`

  Determines if child item should be resized larger than its implicit size if
  the parent is resized larger than its implicit size. Defaults to true.
- `margin`: `real`

  The default for `Quickshell.Widgets.MarginWrapperManager.topMargin`, `Quickshell.Widgets.MarginWrapperManager.bottomMargin`, `Quickshell.Widgets.MarginWrapperManager.leftMargin` and `Quickshell.Widgets.MarginWrapperManager.rightMargin`.
  Defaults to 0.

**Details:**

```
> [!NOTE]
> MarginWrapperManager is an extension of `Quickshell.Widgets.WrapperManager`.
> You should read its documentation to understand wrapper types.

MarginWrapperManager can be used to apply margins to a child item,
in addition to handling the size / implicit size relationship
between the parent and the child. `Quickshell.Widgets.WrapperItem` and `Quickshell.Widgets.WrapperRectangle`
exist for Item and Rectangle implementations respectively.

> [!WARNING]
> MarginWrapperManager based types set the child item's
> `Item.x`, `Item.y`, `Item.width`, `Item.height`
> or `Item.anchors` properties. Do not set them yourself,
> instead set `Quickshell.Widgets.Item.implicitWidth` and `Quickshell.Widgets.Item.implicitHeight`.

### Implementing a margin wrapper type
Follow the directions in `Quickshell.Widgets.WrapperManager`'s documentation, and or
alias the `Quickshell.Widgets.MarginWrapperManager.margin` property if you wish to expose it.

## Margin calculation
The margin of the content item is calculated based on `Quickshell.Widgets.MarginWrapperManager.topMargin`, `Quickshell.Widgets.MarginWrapperManager.bottomMargin`,
`Quickshell.Widgets.MarginWrapperManager.leftMargin`, `Quickshell.Widgets.MarginWrapperManager.rightMargin`, `Quickshell.Widgets.MarginWrapperManager.extraMargin` and `Quickshell.Widgets.MarginWrapperManager.resizeChild`.

If `Quickshell.Widgets.MarginWrapperManager.resizeChild` is `true`, each side's margin will be the value of `<side>Margin`
plus `Quickshell.Widgets.MarginWrapperManager.extraMargin`, and the content item will be stretched to match the given margin
if the wrapper is not at its implicit size.

If `Quickshell.Widgets.MarginWrapperManager.resizeChild` is `false`, the `<side>Margin` properties will be interpreted as a
ratio and the content item will not be stretched if the wrapper is not at its implicit side.

The implicit size of the wrapper is the implicit size of the content item
plus all margins.
```

### `WrapperItem`
*import Quickshell.Widgets* : `Item`

Item that handles sizes and positioning for a single visual child.

**Properties:**
- `margin`: `real`

  The default for `Quickshell.Widgets.WrapperItem.topMargin`, `Quickshell.Widgets.WrapperItem.bottomMargin`, `Quickshell.Widgets.WrapperItem.leftMargin` and `Quickshell.Widgets.WrapperItem.rightMargin`.
  Defaults to 0.
- `rightMargin`: `real`

  The requested right margin of the content item, not counting `Quickshell.Widgets.WrapperItem.extraMargin`.
  
  Defaults to `Quickshell.Widgets.WrapperItem.margin`, and may be reset by assigning `undefined`.
- `topMargin`: `real`

  The requested top margin of the content item, not counting `Quickshell.Widgets.WrapperItem.extraMargin`.
  
  Defaults to `Quickshell.Widgets.WrapperItem.margin`, and may be reset by assigning `undefined`.
- `child`: `Item`

  See `Quickshell.Widgets.WrapperManager.child` for details.
- `implicitWidth`: `real`

  Overrides the implicit width of the wrapper.
  
  Defaults to the implicit width of the content item plus its left and right margin,
  and may be reset by assigning `undefined`.
- `extraMargin`: `real`

  An extra margin applied in addition to `Quickshell.Widgets.WrapperItem.topMargin`, `Quickshell.Widgets.WrapperItem.bottomMargin`,
  `Quickshell.Widgets.WrapperItem.leftMargin`, and `Quickshell.Widgets.WrapperItem.rightMargin`. Defaults to 0.
- `implicitHeight`: `real`

  Overrides the implicit height of the wrapper.
  
  Defaults to the implicit width of the content item plus its top and bottom margin,
  and may be reset by assigning `undefined`.
- `resizeChild`: `bool`

  Determines if child item should be resized larger than its implicit size if
  the parent is resized larger than its implicit size. Defaults to true.
- `leftMargin`: `real`

  The requested left margin of the content item, not counting `Quickshell.Widgets.WrapperItem.extraMargin`.
  
  Defaults to `Quickshell.Widgets.WrapperItem.margin`, and may be reset by assigning `undefined`.
- `bottomMargin`: `real`

  The requested bottom margin of the content item, not counting `Quickshell.Widgets.WrapperItem.extraMargin`.
  
  Defaults to `Quickshell.Widgets.WrapperItem.margin`, and may be reset by assigning `undefined`.

**Details:**

```
This component is useful when you need to wrap a single component in
an item, or give a single component a margin. See [QtQuick.Layouts]
for positioning multiple items.

> [!NOTE]
> WrapperItem is a `Quickshell.Widgets.MarginWrapperManager` based component.
> See its documentation for information on how margins and sizes are calculated.

### Example: Adding a margin to an item
The snippet below adds a 10px margin to all sides of the `Text` item.

```qml
WrapperItem {
  margin: 10

  `Text` { text: "Hello!" }
}
```

> [!NOTE]
> The child item can be specified by writing it inline in the wrapper,
> as in the example above, or by using the `Quickshell.Widgets.WrapperItem.child` property. See
> `Quickshell.Widgets.WrapperManager.child` for details.

> [!WARNING]
> You should not set `Quickshell.Widgets.Item.x`, `Quickshell.Widgets.Item.y`, `Quickshell.Widgets.Item.width`,
> `Quickshell.Widgets.Item.height` or `Quickshell.Widgets.Item.anchors` on the child item, as they are used
> by WrapperItem to position it. Instead set `Quickshell.Widgets.Item.implicitWidth` and
> `Quickshell.Widgets.Item.implicitHeight`.

[QtQuick.Layouts]: https://doc.qt.io/qt-6/qtquicklayouts-index.html
```

### `WrapperManager`
*import Quickshell.Widgets* : `QtObject`

Helper object for creating components with a single visual child.

**Properties:**
- `child`: `Item`

  The wrapper component's selected child.
  
  Setting this property override's WrapperManager's default selection,
  and resolve ambiguity when more than one visual child is present.
  The property can additionally be defined inline or reference a component
  that is not already a child of the wrapper, in which case it will be
  reparented to the wrapper. Setting child to `null` will select no child,
  and `undefined` will restore the default child.
  
  When read, `child` will always return the (potentially null) selected child,
  and not `undefined`.
- `wrapper`: `Item`

  The wrapper managed by this manager. Defaults to the manager's parent.
  This property may not be changed after Component.onCompleted.

**Details:**

```
WrapperManager determines which child of an Item should be its visual
child, and exposes it for further operations. See `Quickshell.Widgets.MarginWrapperManager`
for a subclass that implements automatic sizing and margins.

### Using wrapper types
WrapperManager based types have a single visual child item.
You can specify the child item using the default property, or by
setting the `Quickshell.Widgets.WrapperManager.child` property. You must use the `Quickshell.Widgets.WrapperManager.child` property if
the widget has more than one `Item` based child.

#### Example using the default property
```qml
WrapperWidget { // a widget that uses WrapperManager
  // Putting the item inline uses the default property of WrapperWidget.
  `Text` { text: "Hello" }

  // Scope does not extend Item, so it can be placed in the
  // default property without issue.
  `Quickshell.Scope` {}
}
```

#### Example using the child property
```qml
WrapperWidget {
  `Text` {
    id: text
    text: "Hello"
  }

  `Text` {
    id: otherText
    text: "Other Text"
  }

  // Both text and otherText extend Item, so one must be specified.
  child: text
}
```

See `Quickshell.Widgets.WrapperManager.child` for more details on how the child property can be used.

### Implementing wrapper types
In addition to the bundled wrapper types, you can make your own using
WrapperManager. To implement a wrapper, create a WrapperManager inside
your wrapper component 's default property, then alias a new property
to the WrapperManager's `Quickshell.Widgets.WrapperManager.child` property.

#### Example
```qml
Item { // your wrapper component
  WrapperManager { id: wrapperManager }

  // Allows consumers of your wrapper component to use the child property.
  property alias child: wrapperManager.child

  // The rest of your component logic. You can use
  // `wrapperManager.child` or `this.child` to refer to the selected child.
}
```

### See also
- `Quickshell.Widgets.WrapperItem` - A `Quickshell.Widgets.MarginWrapperManager` based component that sizes itself
  to its child.
- `Quickshell.Widgets.WrapperRectangle` - A `Quickshell.Widgets.MarginWrapperManager` based component that sizes
  itself to its child, and provides an option to use its border as an inset.
```

### `WrapperMouseArea`
*import Quickshell.Widgets*

MouseArea wrapper item.

**Properties:**
- `rightMargin`: `real`

  The requested right margin of the content item, not counting `Quickshell.Widgets.WrapperMouseArea.extraMargin`.
  
  Defaults to `Quickshell.Widgets.WrapperMouseArea.margin`, and may be reset by assigning `undefined`.
- `child`: `Item`

  See `Quickshell.Widgets.WrapperManager.child` for details.
- `extraMargin`: `real`

  An extra margin applied in addition to `Quickshell.Widgets.WrapperMouseArea.topMargin`, `Quickshell.Widgets.WrapperMouseArea.bottomMargin`,
  `Quickshell.Widgets.WrapperMouseArea.leftMargin`, and `Quickshell.Widgets.WrapperMouseArea.rightMargin`. Defaults to 0.
- `topMargin`: `real`

  The requested top margin of the content item, not counting `Quickshell.Widgets.WrapperMouseArea.extraMargin`.
  
  Defaults to `Quickshell.Widgets.WrapperMouseArea.margin`, and may be reset by assigning `undefined`.
- `resizeChild`: `bool`

  Determines if child item should be resized larger than its implicit size if
  the parent is resized larger than its implicit size. Defaults to true.
- `implicitHeight`: `real`

  Overrides the implicit height of the wrapper.
  
  Defaults to the implicit width of the content item plus its top and bottom margin,
  and may be reset by assigning `undefined`.
- `bottomMargin`: `real`

  The requested bottom margin of the content item, not counting `Quickshell.Widgets.WrapperMouseArea.extraMargin`.
  
  Defaults to `Quickshell.Widgets.WrapperMouseArea.margin`, and may be reset by assigning `undefined`.
- `leftMargin`: `real`

  The requested left margin of the content item, not counting `Quickshell.Widgets.WrapperMouseArea.extraMargin`.
  
  Defaults to `Quickshell.Widgets.WrapperMouseArea.margin`, and may be reset by assigning `undefined`.
- `margin`: `real`

  The default for `Quickshell.Widgets.WrapperMouseArea.topMargin`, `Quickshell.Widgets.WrapperMouseArea.bottomMargin`, `Quickshell.Widgets.WrapperMouseArea.leftMargin` and `Quickshell.Widgets.WrapperMouseArea.rightMargin`.
  Defaults to 0.
- `implicitWidth`: `real`

  Overrides the implicit width of the wrapper.
  
  Defaults to the implicit width of the content item plus its left and right margin,
  and may be reset by assigning `undefined`.

**Details:**

```
This component is useful for wrapping a single component in
a mouse area. It works the same as `Quickshell.Widgets.WrapperItem`, but with a `MouseArea`.

> [!NOTE]
> WrapperMouseArea is a `Quickshell.Widgets.MarginWrapperManager` based component.
> See its documentation for information on how margins and sizes are calculated.

> [!NOTE]
> The child item can be specified by writing it inline in the wrapper,
> as in the example above, or by using the `Quickshell.Widgets.WrapperMouseArea.child` property. See
> `Quickshell.Widgets.WrapperManager.child` for details.

> [!WARNING]
> You should not set `Quickshell.Widgets.Item.x`, `Quickshell.Widgets.Item.y`, `Quickshell.Widgets.Item.width`,
> `Quickshell.Widgets.Item.height` or `Quickshell.Widgets.Item.anchors` on the child item, as they are used
> by WrapperItem to position it. Instead set `Quickshell.Widgets.Item.implicitWidth` and
> `Quickshell.Widgets.Item.implicitHeight`.

[QtQuick.Layouts]: https://doc.qt.io/qt-6/qtquicklayouts-index.html
```

### `WrapperRectangle`
*import Quickshell.Widgets* : `Rectangle`

Rectangle that handles sizes and positioning for a single visual child.

**Properties:**
- `resizeChild`: `bool`

  Determines if child item should be resized larger than its implicit size if
  the parent is resized larger than its implicit size. Defaults to true.
- `child`: `unknown`

  See `Quickshell.Widgets.WrapperManager.child` for details.
- `implicitWidth`: `real`

  Overrides the implicit width of the wrapper.
  
  Defaults to the implicit width of the content item plus its left and right margin,
  and may be reset by assigning `undefined`.
- `contentInsideBorder`: `bool`

  If true (default), the rectangle's border width will be added
  to `Quickshell.Widgets.WrapperRectangle.extraMargin`.
- `leftMargin`: `real`

  The requested left margin of the content item, not counting `Quickshell.Widgets.WrapperRectangle.extraMargin`.
  
  Defaults to `Quickshell.Widgets.WrapperRectangle.margin`, and may be reset by assigning `undefined`.
- `sets`: `unknown`
- `bottomMargin`: `real`

  The requested bottom margin of the content item, not counting `Quickshell.Widgets.WrapperRectangle.extraMargin`.
  
  Defaults to `Quickshell.Widgets.WrapperRectangle.margin`, and may be reset by assigning `undefined`.
- `rightMargin`: `real`

  The requested right margin of the content item, not counting `Quickshell.Widgets.WrapperRectangle.extraMargin`.
  
  Defaults to `Quickshell.Widgets.WrapperRectangle.margin`, and may be reset by assigning `undefined`.
- `extraMargin`: `real`

  An extra margin applied in addition to `Quickshell.Widgets.WrapperRectangle.topMargin`, `Quickshell.Widgets.WrapperRectangle.bottomMargin`,
  `Quickshell.Widgets.WrapperRectangle.leftMargin`, and `Quickshell.Widgets.WrapperRectangle.rightMargin`.
  If `Quickshell.Widgets.WrapperRectangle.contentInsideBorder` is true, the rectangle's border width will be added
  to this property. Defaults to 0.
- `topMargin`: `real`

  The requested top margin of the content item, not counting `Quickshell.Widgets.WrapperRectangle.extraMargin`.
  
  Defaults to `Quickshell.Widgets.WrapperRectangle.margin`, and may be reset by assigning `undefined`.
- `implicitHeight`: `real`

  Overrides the implicit height of the wrapper.
  
  Defaults to the implicit width of the content item plus its top and bottom margin,
  and may be reset by assigning `undefined`.
- `margin`: `real`

  The default for `Quickshell.Widgets.WrapperRectangle.topMargin`, `Quickshell.Widgets.WrapperRectangle.bottomMargin`, `Quickshell.Widgets.WrapperRectangle.leftMargin` and `Quickshell.Widgets.WrapperRectangle.rightMargin`.
  Defaults to 0.

**Details:**

```
This component is useful for adding a border or background rectangle to
a child item. If you need to clip the child item to the rectangle's
border, see `Quickshell.Widgets.ClippingWrapperRectangle`.

> [!NOTE]
> WrapperRectangle is a `Quickshell.Widgets.MarginWrapperManager` based component.
> See its documentation for information on how margins and sizes are calculated.

> [!WARNING]
> You should not set `Quickshell.Widgets.Item.x`, `Quickshell.Widgets.Item.y`, `Quickshell.Widgets.Item.width`,
> `Quickshell.Widgets.Item.height` or `Quickshell.Widgets.Item.anchors` on the child item, as they are used
> by WrapperItem to position it. Instead set `Quickshell.Widgets.Item.implicitWidth` and
> `Quickshell.Widgets.Item.implicitHeight`.
```


---

## Quickshell.WindowManager

Currently only supports the [ext-workspace-v1](https://wayland.app/protocols/ext-workspace-v1) wayland protocol.
Support will be expanded in future releases.

### `ScreenProjection`
*import Quickshell.WindowManager* : `Quickshell.WindowManager.WindowsetProjection` *[uncreatable]*

WindowsetProjection covering one specific screen.

**Details:**

```
A ScreenProjection is a special type of `Quickshell.WindowManager.WindowsetProjection` which aggregates
all windowsets across all projections covering a specific screen.

When used with `Quickshell.WindowManager.Windowset.setProjection()`, an arbitrary projection on the screen
will be picked. Usually there is only one.

Use `Quickshell.WindowManager.WindowManager.screenProjection()` to get a ScreenProjection for a given screen.
```

### `WindowManager`
*import Quickshell.WindowManager* : `QtObject` *[singleton]*

Window management interfaces exposed by the window manager.

**Properties:**
- `windowsets`: `list&lt;`Quickshell.WindowManager.Windowset`&gt;` *[readonly]*

  All windowsets tracked by the WM across all projections.
- `windowsetProjections`: `list&lt;`Quickshell.WindowManager.WindowsetProjection`&gt;` *[readonly]*

  All windowset projections tracked by the WM. Does not include
  internal projections from `Quickshell.WindowManager.WindowManager.screenProjection()`.

**Functions:**
- `Quickshell.WindowManager.ScreenProjection` `screenProjection(`screen`: `Quickshell.ShellScreen`)`

  Returns an internal WindowsetProjection that covers a single screen and contains all
  windowsets on that screen, regardless of the WM-specified projection. Depending on
  how the WM lays out its actual projections, multiple ScreenProjections may contain
  the same Windowsets.

### `Windowset`
*import Quickshell.WindowManager* : `QtObject` *[uncreatable]*

A group of windows worked with by a user, usually known as a Workspace or Tag.

**Properties:**
- `canSetProjection`: `bool` *[readonly]*

  If true, the windowset can be moved to a different projection.
- `coordinates`: `list&lt;`int`&gt;` *[readonly]*

  Coordinates of the workspace, represented as an N-dimensional array. Most WMs
  will only expose one coordinate. If more than one is exposed, the first is
  conventionally X, the second Y, and the third Z.
- `projection`: `Quickshell.WindowManager.WindowsetProjection` *[readonly]*

  The projection this windowset is a member of. A projection is the set of screens covered by
  a windowset.
- `urgent`: `bool` *[readonly]*

  If true, a window in this windowset has been marked as urgent.
- `active`: `bool` *[readonly]*

  True if the windowset is currently active. In a workspace based WM, this means the
  represented workspace is current. In a tag based WM, this means the represented tag
  is active.
- `canRemove`: `bool` *[readonly]*

  If true, the windowset can be removed. This may be done implicitly by the WM as well.
- `id`: `string` *[readonly]*

  A persistent internal identifier for the windowset. This property should be identical
  across restarts and destruction/recreation of a windowset.
- `name`: `string` *[readonly]*

  Human readable name of the windowset.
- `canDeactivate`: `bool` *[readonly]*

  If true, the windowset can be deactivated. In a workspace based WM, deactivation is usually implicit
  and based on activation of another workspace.
- `shouldDisplay`: `bool` *[readonly]*

  If false, this windowset should generally be hidden from workspace pickers.
- `canActivate`: `bool` *[readonly]*

  If true, the windowset can be activated. In a workspace based WM, this will make the workspace
  current, in a tag based wm, the tag will be activated.

**Functions:**
- `void` `activate()`

  Activate the windowset, making it the current workspace on a workspace based WM, or activating
  the tag on a tag based WM. Requires `Quickshell.WindowManager.Windowset.canActivate`.
- `void` `deactivate()`

  Deactivate the windowset, hiding it. Requires `Quickshell.WindowManager.Windowset.canDeactivate`.
- `void` `remove()`

  Remove or destroy the windowset. Requires `Quickshell.WindowManager.Windowset.canRemove`.
- `void` `setProjection(`projection`: `Quickshell.WindowManager.WindowsetProjection`)`

  Move the windowset to a different projection. A projection represents the set of screens
  a workspace spans. Requires `Quickshell.WindowManager.Windowset.canSetProjection`.

**Details:**

```
A Windowset is a generic type that encompasses both "Workspaces" and "Tags" in window managers.
Because the definition encompasses both you may not necessarily need all features.
```

### `WindowsetProjection`
*import Quickshell.WindowManager* : `QtObject` *[uncreatable]*

A space occupiable by a Windowset.

**Properties:**
- `windowsets`: `list&lt;`Quickshell.WindowManager.Windowset`&gt;` *[readonly]*

  Windowsets that are currently present on the projection.
- `screens`: `list&lt;`Quickshell.ShellScreen`&gt;` *[readonly]*

  Screens the windowset projection spans, often a single screen or all screens.

**Details:**

```
A WindowsetProjection represents a space that can be occupied by one or more `Quickshell.WindowManager.Windowset`s.
The space is one or more screens. Multiple projections may occupy the same screens.

`Quickshell.WindowManager.WindowManager.screenProjection()` can be used to get a projection representing all
`Quickshell.WindowManager.Windowset`s on a given screen regardless of the WM's actual projection layout.
```
