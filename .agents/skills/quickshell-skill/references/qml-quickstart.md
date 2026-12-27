# QML quickstart for quickshell

QML (Qt Modeling Language) is how quickshell shells are written. This is a focused primer
of the language features quickshell relies on. It condenses the official quickshell QML
overview; for Qt's own tutorial see <https://doc.qt.io/qt-6/qml-tutorial.html>.

For the authoritative detail behind any section here, the skill also has deep references
adapted from the Qt 6 docs: [qml-documents.md](qml-documents.md) (structure, pragmas, object
attributes, scope, URLs), [qml-binding-signals.md](qml-binding-signals.md) (bindings & signals),
[qml-typesystem.md](qml-typesystem.md) (value/sequence/enum types, singletons, attached types),
[qml-javascript.md](qml-javascript.md) (what JS is available & its restrictions), and
[qml-modules.md](qml-modules.md) (modules & imports).

## Document structure

```qml
import QtQuick                       // module import  (optionally 6.0, optionally `as NS`)
import Quickshell.Io as Io           // namespaced import (NS must be uppercase)
import "logic.js" as Logic           // javascript import (must be `as NS`)
import "./widgets"                   // directory import (relative to this file)

ShellRoot {                          // root object (name must be Uppercase)
  id: root                           // id: lowercase, file-local name for this object
  property string time: "12:00"      // property declaration with binding
  height: width                      // reactive binding to another property

  Item {                             // an object in the parent's DEFAULT property
    x: 10
  }

  signal ping(value: int)            // signal declaration
  onPing: value => console.log(value)// signal handler (on<Signal>, first letter capitalized)

  function double(x: int): int {     // function
    return x * 2
  }
}
```

Notes:
- Object names are **Uppercase**; property/id/signal/function names are lowercase. This is
  how the parser tells them apart.
- Semicolons are optional everywhere, recommended inside functions/multiline expressions.
- Prefer explicit property types over `var` to catch errors early.

## Imports

- **Module:** `import <Module> [Major.Minor] [as <NS>]` — e.g. `import Quickshell.Io`,
  `import QtQuick.Controls 6.0 as C`. Module & namespace names must start uppercase.
- **Directory:** `import "<dir>" [as <NS>]` — relative to the current file.
- **JavaScript:** `import "<file>.js" as <NS>` — namespace required.
- **Implicit:** any neighboring file with an **uppercase name** is auto-imported as a type
  (e.g. `Bar.qml` is usable as `Bar { }` from sibling files). Subfolders must be imported
  explicitly or via the directory import above.
- **Pinning versions:** quickshell's API changes more than Qt's; consider specifying a
  version at least for quickshell modules to avoid breakage across updates.

## Properties

### Bindings (reactive)
```qml
Item {
  property: 5                        // literal
  property: 5 * 20 + otherProp       // expression (reactive in otherProp)
  property: {                        // multiline (last line is the value, or use return)
    const a = 5; const b = 10
    a * b
  }
}
```
Any property used in a binding makes that binding re-evaluate when the property changes.
This reactivity cascades to anything that depends on it.

### Declarations
```qml
[required] [readonly] [default] property <type> <name>[: binding]
```
- `required` — the consumer MUST assign it (else instantiation fails).
- `readonly` — not assignable; binding is still reactive.
- `default` — becomes the type's default property (assigned without naming it).
- `type` — `int`, `real`, `bool`, `string`, `var`, `list<...>`, or a quickshell/Qt type.

```qml
Item {
  property int foo: 3
  readonly property string bar: "hi"
  required property rect geometry
  property list<string> names: ["a", "b"]
}
```
Redefining a property name that the base type already provides **overrides** it in this
context. Assigning to a non-existent property is an error.

### The default property
Types declare one default property (a single object or a list). You can assign to it
without naming it:
```qml
ShellRoot {            // default property collects children
  Variants { }         // assigned to ShellRoot's default property
  Process { }          // also assigned to the default property (it's a list)
}
```
`Variants.delegate`, `Scope.children`, `QsWindow.data`, `Item.children` are all default
properties — that's why nested objects "just work".

### The `id` property
```qml
Item {
  id: root
  Text { id: label; text: "hi" }
  Button { onClicked: label.text = "bye" }   // refer to label by id
}
```
- `id` is **lowercase** and **file-local**: it names an object anywhere in the same file.
- It is *not* a real property — just a name. The name `id` is always reserved.
- **Critical limit:** an `id` inside a `Component` is not reachable from outside that
  component, because components are instantiated 0..N times (see Scopes below).

### Property access scopes
A property is usable in an expression if it is defined on (a) the current object, or (b)
the **root object of the current file**. Anything else needs an `id` (or `parent`).
```qml
Item {                                  // root
  property string rootDef
  Item {
    id: mid
    property string midDef
    Text {
      text: rootDef                     // OK — root scope
      text: mid.midDef                  // OK — via id
      text: parent.midDef               // OK — via parent
      // text: midDef                   // ILLEGAL — not current or root scope
    }
  }
}
```
Use `this.foo` to be explicit about the current object. `parent` may not be what you
think across reparenting — prefer `id` when in doubt.

The object that **owns** a binding is its *scope object*; its properties (like `parent`,
`width`) are reachable unqualified — that's why you rarely need `this`. Watch out with
**attached properties**: an unqualified attached read (e.g. `Component.onCompleted`,
`WlrLayershell.layer`) resolves on the scope object, so qualify the intended target when it
lives on a child/ancestor.

**IDs are document-local.** An `id` is valid only inside the `.qml` file that declares it.
Reaching for an outer `id` from a *different* file compiles only by accident of QML's
dynamic scoping and breaks when the component is reused or instantiated dynamically — expose
state via properties, `property alias`, or signals instead. This is the same root cause as
quickshell's most common bug (an `id` inside a `Variants`/`Repeater`/`Loader` delegate not
being reachable outside). See [SKILL.md](../SKILL.md) pitfalls and
[qml-documents.md](qml-documents.md) for the full scope rules (component scope, instance
hierarchy/dynamic scoping, overridden properties).

## Functions
```qml
function <name>(<p>[: <type>], ...): <ret> { ... return ... }
```
Functions follow the same scoping rules as properties. Calling a function in a binding
keeps the binding reactive (changes to properties the function reads re-evaluate callers).

### Lambdas (functions as values)
```qml
() => expr
x => expr
(a, b) => { ...; return r }
```
Used for callbacks and as property values:
```qml
property var operation: n => n * 2
onClicked: doThing(n => label.text = `${n}`)
```

## Signals
A signal is an event emitter. Declare, emit, and connect.

```qml
Item {
  signal ping(value: int)               // declaration (auto-creates onPing handler)
  Button {
    onClicked: ping(42)                 // emit
  }
  onPing: value => console.log(value)   // signal handler (on<Signal>)
}
```

- **Handler:** every signal `foo` has an implicit `onFoo` property on instances.
- **`connect()`:** `someObj.foo.connect(fn)` — manual connection (alternative to handler).
- **`Connections`:** connect to another object's signals, especially singletons or objects
  you don't define inline:
  ```qml
  Connections {
    target: someObject
    function onFoo(value) { /* ... */ }
  }
  ```
- **Property-change signals:** every property `bar` has a `barChanged` signal
  (`onBarChanged`) — this is what powers reactivity. Usually you don't need it (just bind to
  the property), but it's there.

## Reactivity in depth

Bindings can be **automatic** (any property reference makes one) or **manual** (`Qt.binding`).

```qml
Item {
  property int clicks: 0
  Text { text: `clicks: ${clicks}` }     // automatic binding
  Button { onClicked: clicks += 1 }
}
```

- **Avoid a binding:** set the value imperatively (e.g. in `Component.onCompleted`) —
  assignments don't create bindings.
- **Create a binding at runtime:** `obj.prop = Qt.binding(() => expr)`.
- **Remove a binding:** assign a plain value (even one referencing properties); it stops
  tracking.

## Attached properties / objects

Some types attach extra members onto other objects, accessed as `TypeName.member`.
The universal one is `Component` (attached to every object):

```qml
Text {
  Component.onCompleted: { text = "ready" }   // runs once, after init
}
```
A type's docs say if it can be used as an attached object.

## Creating your own types

Any uppercase-named `.qml` file is a type usable by neighbors (or via directory imports).

```qml
// ClockWidget.qml
import QtQuick

Text {
  required property string time        // consumer must set this
  text: time
  color: "white"
}
```
```qml
// shell.qml
ShellRoot {
  ClockWidget { time: "12:00"; anchors.centerIn: parent }
}
```
- Properties defined on the root object are the type's public API.
- Objects identified by `id` are **not** visible outside the file.
- The consumer can override any inherited property (e.g. `color`).

### Singletons (one instance, globally accessible)
```qml
// Time.qml
pragma Singleton
import Quickshell
Singleton {
  property string time
  Timer { /* ... */ }
}
```
Then `Time.time` is reachable from any file. Always use `pragma Singleton` *and* a
`Singleton { }` root. Connect to a singleton's signals with a `Connections` block.

### Inline components (a type within a file)
Declare a reusable type without a separate file. Referenced by name in-file, and as
`DeclaringFile.Name` from other files:
```qml
// Images.qml
import QtQuick
Item {
  component LabeledImage: Column {          // inline type
    property alias source: image.source
    Image { id: image; width: 50; height: 50 }
    Text { id: caption; font.bold: true }
  }
  Row {
    LabeledImage { source: "a.png" }        // used by name, in-file
  }
  property LabeledImage selected            // usable as a property type
}
```
- They **don't share scope** with the container — don't reference the container's `id`s
  inside one (it `ReferenceError`s when used elsewhere).
- They **cannot be nested**.

### Pragmas
`pragma <Name>: <Value>` instruct the engine for the whole document. Most-used in
quickshell:
- `pragma Singleton` — make the root a singleton (above).
- `pragma ComponentBehavior: Bound` — force inner components/delegates to instantiate in
  their original context. Makes outer `id`s safe to reference, **but** bound delegates no
  longer receive context properties — pass model data via `required property`
  (e.g. `required property var modelData`) instead of bare `modelData`. The Qt default will
  become `Bound`, so write required-property delegates now.
- `pragma ListPropertyAssignBehavior: ReplaceIfNotDefault` — make list assignments replace
  rather than append (default `Append`).
- `pragma ValueTypeBehavior: Addressable` — let value types be coerced with `as`/`instanceof`.

See [qml-documents.md](qml-documents.md) for the full pragma table and scope rules.

## Components & lazy loading

- A **`Component`** is a reusable object template (created 0..N times). `Variants`,
  `Repeater`, and `LazyLoader` consume them. Components can be written **implicitly**
  (just nest the object — `Variants`' default `delegate` property accepts a bare object).
- **`LazyLoader`** loads asynchronously: `LazyLoader { active: true; Item { /* ... */ } }`.
  Use it to defer heavy UI and reduce idle memory.

## Positioning

- **Anchors** — position relative to a neighbor. Fast, covers most cases.
  <https://doc.qt.io/qt-6/qtquick-positioning-anchors.html>
- **Layouts** (`RowLayout`/`ColumnLayout`/`GridLayout`) — arrange many siblings; **nonzero
  default spacing**. <https://doc.qt.io/qt-6/qtquicklayouts-overview.html>
- **Manual** — set `x`, `y`, `width`, `height` (relative to parent).

### Component sizing
- `implicitWidth`/`implicitHeight` = the component's *base size* (what layouts use). Set
  these when authoring a reusable component, computed from children:
  ```qml
  Rectangle {
    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight
    Text { id: label; text: "hi" }
  }
  ```
- `width`/`height` = the *final* size; fine to set when an item will never be in a layout.
- **Coordinate space:** position/size relative to the nearest parent — avoid sizing off the
  screen size; it breaks when anything up the hierarchy (e.g. bar padding) changes.

## Limited JavaScript

QML expressions run a restricted JS engine. You get the standard core
(`Array`, `Math`, `Date`, `JSON`, template strings, arrow functions, `Promise`, `Map`/`Set`,
`Qt.binding`/`Qt.rgba`/…) but **not** the DOM, `fetch`, timers, or Node APIs. You **can't
modify the global object** and must always declare variables (`let`/`const`/`var`).
See [qml-javascript.md](qml-javascript.md) for the full list, the host-environment
restrictions, dynamic object creation, `.js` resources, and `XMLHttpRequest`. For I/O and
scheduling use quickshell's `Process`/`Timer`/`FileView`/`Socket` instead.
