# Property binding, signals & override semantics

> Adapted from the Qt 6 docs:
> [Property Binding](https://doc.qt.io/qt-6/qtqml-syntax-propertybinding.html),
> [Signal and Handler Event System](https://doc.qt.io/qt-6/qtqml-syntax-signals.html), and
> [Property Shadowing and Override Semantics](https://doc.qt.io/qt-6/qtqml-syntax-overridesemantics.html).
> © The Qt Company Ltd, [GNU FDL 1.3](https://www.gnu.org/licenses/fdl-1.3.html).

## Property binding

A **binding** is a JavaScript expression assigned to a property. The QML engine tracks the
properties the expression reads (its *dependencies*) and re-evaluates the expression —
assigning the new result — whenever any dependency changes. That cascades to anything bound to
this property.

```qml
Rectangle {
  width: 200; height: 200
  Rectangle {
    width: 100
    height: parent.height          // re-evaluated when parent.height changes
    color: "blue"
  }
}
```

A binding may be **any** valid JS expression: arithmetic, ternaries, method calls, `Math`/`Date`,
multiline blocks. Properties read *inside a function used as a binding* are also tracked:

```qml
Rectangle {
  x: rectPosition(); y: rectPosition()   // both re-evaluated when `enabled` changes
  function rectPosition() { return enabled ? 0 : 100 }
}
```

- **Complex bindings hurt:** if a binding needs multi-line imperative logic or loops, it's
  probably doing more than describing a relationship — factor it into a function or redesign.
- **Don't rely on evaluation order.** Bindings may evaluate in any order.

### Static value vs binding
| Kind | Semantics |
| --- | --- |
| Static value | A constant; doesn't depend on other properties. |
| Binding expression | JS describing a relationship; auto re-evaluated when dependencies change. |

### Creating/removing bindings from JavaScript
- A binding assigned **on initialization** is automatic (`height: width * 2`).
- A **plain imperative assignment removes the binding** and pins a static value:
  ```qml
  Rectangle {
    width: 100; height: width * 2; focus: true
    Keys.onSpacePressed: height = width * 3   // height is now fixed; width changes ignored
  }
  ```
- To **create a binding at runtime**, wrap the expression in `Qt.binding(...)`:
  ```qml
  Keys.onSpacePressed: height = Qt.binding(() => width * 3)   // stays bound to width
  ```
- To **replace** a binding, just assign a new value (binding or static).

### `this` in bindings
In a `Qt.binding()` expression, `this` is the object that **receives** the binding — useful to
disambiguate from a same-named property in the surrounding scope:
```qml
Component.onCompleted: rect.height = Qt.binding(function() { return this.width * 2 })
// `this` is rect, so this binds to rect.width, not the Item's width
```
Outside of bindings (and signal handlers / declared functions), `this` is **undefined** in QML —
prefer an `id`.

### Debugging accidental binding removal
A very common QML bug is clobbering a binding with a static JS assignment. Enable the diagnostic:
```
qt.qml.binding.removal.info=true   # in QT_LOGGING_RULES / QLoggingCategory
```
(Some overwrites are intentional — treat messages as hints, not proof of a bug.)

## Signal & handler event system

### Receiving signals
Handle a signal `foo` with `onFoo` (capitalize the first letter). It's a method the engine
invokes when the signal fires. **Don't call handlers directly** — emit the signal, or move
shared logic into a function. A signal may have handlers in multiple scopes.

```qml
Button { onClicked: rect.color = Qt.rgba(Math.random(), Math.random(), Math.random(), 1) }
```

### Property-change signals
Every property `bar` has a `barChanged` signal → `onBarChanged` handler (even if undocumented).
For a **value-type** property the change signal fires when *any* attribute changes (not just
reassignment), and there is no per-sub-property handler.

### Signal parameters — use a function
Assign a function to the handler; trailing params may be omitted, leading ones use `_`:
```qml
// Status.qml:  signal errorOccurred(message: string, line: int, column: int)
Status { onErrorOccurred: (msg, line, col) => console.log(`${line}:${col}: ${msg}`) }
Status { onErrorOccurred: (_, _, col) => console.log(`column ${col}`) }
```
- Handler params **need no type annotations** (the signal already specifies them; annotations
  are forbidden on handlers).
- The old style (inject params into a bare block, or rely on `arguments`) is **deprecated** and
  warns; `arguments` behaves differently for arrow vs non-arrow functions — prefer named params.

### `Connections` — handle another object's signals
Use when the signal isn't on the object you're writing (singletons, dynamically chosen targets):
```qml
Connections {
  target: button
  function onClicked() { rect.color = randomColor() }
}
```

### Attached signal handlers
`Component.onCompleted` / `Component.onDestruction` etc. are signals from an *attaching* type
(`Component`), attached to your object by the engine — not signals of your type. Same scope
rule as attached properties: qualify the intended target.

### Adding signals to custom types
```qml
signal activated(xPosition: real, yPosition: real)   // emit: root.activated(mouse.x, mouse.y)
signal deactivated                                   // emit: root.deactivated()
```
(See [qml-documents.md](qml-documents.md) → Object attributes for the full attribute rules.)

### `connect()` / `disconnect()` — methods & signal chains
A signal has `.connect(fn)` and `.connect(otherSignal)`:
```qml
Component.onCompleted: {
  relay.messageReceived.connect(sendToPost)     // method invoked on each emit
  relay.messageReceived.connect(sendToEmail)
  mousearea.tapped.connect(send)                // signal→signal chain
}
function removeEmail() { relay.messageReceived.disconnect(sendToEmail) }
```
- `connect()` lets **one signal reach multiple methods** (handlers must be uniquely named), and
  is the way to wire signals to **dynamically created** objects.
- **Lifetime caveat:** a connection to a JS function stays alive as long as the **sender** lives
  — if you connect from objects that later get destroyed (e.g. `Repeater` delegates), the
  callback keeps running and errors against dead objects. **Explicitly `disconnect()` on
  destruction**, or keep handlers on long-lived objects. **QS:** this bites quickshell
  `Variants`/`Repeater`-driven UIs.

## Property shadowing & override

**Shadowing** = re-declaring a property name in a derived type, producing *two* properties of
the same name (only one reachable per context). It's usually **accidental, confusing, and breaks
tooling/optimization** — e.g. declaring `property string rotation` on an `Item` shadows
`Item.rotation` (`real`), so generic code expecting `rotation` gets a string. **Prefer uniquely
named properties.**

For the rare intentional replacement, use the keywords (the warnings become errors in future Qt):
- **`virtual`** — declares the base property as intended to be overridden.
- **`override`** — this declaration intentionally overrides a `virtual` base property (inherits
  its virtuality; errors if the base isn't virtual).
- **`final`** — cannot be overridden/shadowed further; preferred over `override` because it also
  unlocks better tooling/compilation.

```qml
// Base.qml
QtObject {
  virtual property int a
  virtual property int b
  final   property int c      // can't be overridden
}
// Derived.qml
Base {
  final override property int a    // ✅ overrides virtual a, then seals it
  // override property int c        // ❌ can't override a final property
  // property int b                 // ⚠️ shadowing a virtual w/o override/final (warning)
}
```
`virtual final` and `override final` together are **parser errors** — pick one. Most plain
shadowing warnings will become errors; the engine enforces these semantics.

**QS note:** quickshell's own types are built in C++ and use these markers; as a shell author
you mostly *consume* properties. When you subclass a quickshell/Qt type in QML and want to
change a property's meaning, name it distinctly rather than shadowing.
