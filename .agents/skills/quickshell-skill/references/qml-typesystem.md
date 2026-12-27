# The QML type system

> Adapted from the Qt 6 *QML Type System* topic and sub-pages:
> [Object Types](https://doc.qt.io/qt-6/qtqml-typesystem-objecttypes.html),
> [Value Types](https://doc.qt.io/qt-6/qtqml-typesystem-valuetypes.html),
> [Enumerations](https://doc.qt.io/qt-6/qtqml-typesystem-enumerations.html),
> [Sequence Types](https://doc.qt.io/qt-6/qtqml-typesystem-sequencetypes.html),
> [Singletons](https://doc.qt.io/qt-6/qml-singleton.html),
> [Attached Types](https://doc.qt.io/qt-6/qtqml-typesystem-attachedtypes.html),
> [Namespaces](https://doc.qt.io/qt-6/qtqml-typesystem-namespaces.html),
> [JavaScript Types](https://doc.qt.io/qt-6/qtqml-javascript-expressions.html), and
> [Data Type Conversion (C++)](https://doc.qt.io/qt-6/qtqml-cppintegration-data.html).
> © The Qt Company Ltd, [GNU FDL 1.3](https://www.gnu.org/licenses/fdl-1.3.html).

QML's type system has several categories. **QS:** quickshell's modules (and QtQuick) populate
these — e.g. `PanelWindow` is an object type, `Edges`/`ExclusionMode` are enumerations, `color`/`rect`/`size` are value types, `Pipewire` is a singleton, `WlrLayershell.layer` uses an attached notion.

## Object types
An **object type** is instantiated from a `Component` — either a `.qml` document (defines one
type, see [qml-documents.md](qml-documents.md)) or an inline `Component`. Instances are real
objects with identity, properties, signals, methods. You can hold them in properties
(`property Item child`), put them in lists, and pass them around.

## Value types
Value types are small, copy-by-value types with grouped sub-properties (e.g. `font.pixelSize`,
`anchors.top`, `margins.left`). They are **not** objects and have no identity.

**Built-in (no import needed):**
| Type | Meaning |
| --- | --- |
| `bool` | true/false |
| `date` | date value |
| `double` | double-precision number |
| `int` | whole number |
| `list` | list of objects/value-types (must be parameterized: `list<Item>`) |
| `real` | number with a decimal point |
| `string` | text |
| `url` | resource locator (relative URLs resolve against the document) |
| `var` | generic — holds anything (lists, objects, numbers) |
| `void` | marks absence of a value (not a property type) |

**From modules** (import the module): `QtQml` adds `point`, `rect`, `size`, `easingCurve`;
`QtQuick` adds `color`, `font`, `matrix4x4`, `quaternion`, `vector2d/3d/4d`. **QS:** quickshell
adds more (e.g. `Edges`, `PopupAdjustment` are enums, not value types; `Region` is an object
type). Use them as property types: `property color bg`, `property rect geom`, `property url src`.

**Value-type change signals:** you can only write `on<Prop>Changed` for the value-type property
itself — **not** for a sub-property (`onFont.pixelSizeChanged` is invalid). The property's
change signal fires when *any* sub-attribute changes (or when the whole value is reassigned).
In contrast, object-type properties emit their own change signals, fired only on reassignment.

## Sequence types
QML maps Qt list/container types (`QList<int>`, `QStringList`, `QList<QObject*>`, …) to
**array-like** JS values. You iterate/index/`map`/`filter` them like arrays, but writing to
them may or may not propagate back depending on the source. For reliable JS-only lists use
`list<...>` or a `var` array. **QS:** `Quickshell.screens` is a list of `ShellScreen`;
`Variants.model`/`Repeater.model` take such sequences.

## Enumerations
Enums are **not standalone types** — they live on their type, referenced as
`<Type>.<EnumType>.<Value>` or `<Type>.<Value>` (e.g. `Text.AlignRight`,
`Quickshell.ExclusionMode.Normal`, `WlrLayer.Overlay`). Stored as their underlying numeric
type: use `int` for values fitting a 32-bit signed int; `double` generally works but **not** for
values beyond the safe-integer range of doubles (±2⁵³−1). Enums **can't be used as type
annotations** — annotate with `int`/`double`.

```qml
Item {
  enum E { Black = 0, White = 1, Grey = 2, Gray = 2 }
  property int i: Qt.enumStringToValue(Main.E, "White")        // 1
  property string s: Qt.enumValueToString(Main.E, Main.E.Black)// "Black"
  property list<string> ss: Qt.enumValueToStrings(Main.E, 2)   // ["Grey","Gray"]
}
```
`Qt` helpers: `enumStringToValue`, `enumValueToString`, `enumValueToStrings`.

## Singleton types
One instance, globally accessible by name (no construction). **QS:** `Quickshell`, `Pipewire`,
`Mpris`, `Networking`, `SystemTray`, `DesktopEntries`, `Hyprland`, etc. are singletons.

**Guidelines — don't overuse them:** singletons live for the engine's lifetime and add shared
global state. Prefer (a) grouping related data as properties of *one* singleton, (b) instantiable
object types when state is local to one place, and (c) initial properties / arguments for
one-time setup state. In a quickshell shell, a few singletons for cross-cutting state
(clock, config, theme) is fine; resist making every component one.

## Attached types
Some types provide extra properties/signals that get *attached* to other objects, accessed as
`<AttachingType>.<member>` (e.g. `ListView.isCurrentItem`, `Component.onCompleted`, `Keys.*`).
**QS:** `WlrLayershell.layer`/`WlrKeyboardFocus` (on a panel) and `Component.onCompleted` are the
common quickshell ones.

**Use attached properties when** the data logically belongs to a container/context rather than
the item itself, or to avoid cluttering base types. Remember: the attached instance is attached
to a *specific* object, **not its children** — children must qualify the root
(`delegateItem.ListView.isCurrentItem`).

## Namespaces
A module's types live in a namespace (`QtQuick`, `Quickshell.Io`). Import a module into a
**qualified** local namespace with `as` to disambiguate same-named types from different modules
(`import QtQuick as Core`). The namespace is file-local and is not an object property. Enum and
attached-type references also resolve through namespaces. See [qml-modules.md](qml-modules.md).

## JavaScript types & expressions
JS values (`number`, `string`, `Array`, `Object`, `Date`, functions, `null`/`undefined`) are
first-class in bindings/handlers/functions. `var` properties hold them; type annotations on
functions help tooling and are **enforced since Qt 6.7** (use
`pragma FunctionSignatureBehavior: Ignored` to opt out). Use `x as Type` to assert/cast an
object type (returns the object or `null`) and `instanceof` to check QML types. Full JS coverage
in [qml-javascript.md](qml-javascript.md).

## C++ data conversion (background)
This matters for *how quickshell exposes its types*, not for writing shells. In short: Qt's
basic types map predictably to JS (`QVariantList`↔Array, `QVariantMap`↔Object, `QDateTime`↔Date,
`QByteArray`↔ArrayBuffer, sequences↔arrays); `QObject*`-derived types cross the boundary as
object references with **C++ or JS ownership** rules; enums map to numbers (or typed via
`Q_ENUM`). You rarely need this as a shell author — just read the [type reference](type-reference.md).
