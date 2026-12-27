# JavaScript in QML

> Adapted from the Qt 6 *JavaScript in QML* topic:
> [Expressions](https://doc.qt.io/qt-6/qtqml-javascript-expressions.html),
> [Dynamic Object Creation](https://doc.qt.io/qt-6/qtqml-javascript-dynamicobjectcreation.html),
> [Resources](https://doc.qt.io/qt-6/qtqml-javascript-resources.html),
> [Host Environment](https://doc.qt.io/qt-6/qtqml-javascript-hostenvironment.html),
> [QML Global Object](https://doc.qt.io/qt-6/qtqml-javascript-qmlglobalobject.html),
> [List of Objects & Functions](https://doc.qt.io/qt-6/qtqml-javascript-functionlist.html), and
> [XMLHttpRequest](https://doc.qt.io/qt-6/qml-qtqml-xmlhttprequest.html).
> © The Qt Company Ltd, [GNU FDL 1.3](https://www.gnu.org/licenses/fdl-1.3.html).

QML runs a standards-compliant ECMAScript engine, so JS appears in four places: **property
bindings**, **signal handlers**, **standalone functions** (inline or in `.js`), and
**application startup** code. **QS:** for I/O and scheduling prefer quickshell types
(`Process`, `Timer`, `FileView`, `Socket`) over JS where they exist.

## Where JS runs
- **Bindings** — any JS expression whose result type fits the property; dependencies are tracked
  (see [qml-binding-signals.md](qml-binding-signals.md)). Avoid side effects in bindings.
- **Signal handlers** — `onFoo: { … }` imperative JS.
- **Functions** — `function f(a: int): string { … }`; inline methods on the **root object are
  public** (callable from outside). Move private logic to a non-root object or a `.js` file.
- **Startup** — run one-time setup in `Component.onCompleted` (global/`.js`-top-level code runs
  in a *reduced scope* before the QML environment exists — don't touch QML objects there).

## Type annotations & assertions
Annotate function params and return types (`function f(a: int, b: string): QtObject { … }`);
**enforced since Qt 6.7**. The one exception: **signal-handler functions can't be annotated**
(the signal already supplies types). Enums aren't types — annotate with `int`/`double`.

Cast with `as` (returns the value or `null`), check with `instanceof`:
```qml
property color c: (parent as Rectangle)?.color || "red"
if (v instanceof Item) { /* … */ }
```

## Dynamic object creation
Two escape hatches when declarative `Variants`/`Repeater`/`LazyLoader` aren't enough:
- **`Qt.createComponent(url)`** → `Component`; then `component.createObject(parent, {x:100, y:100})`.
  Pass initial properties as the 2nd arg (applied before creation finalizes). Check
  `component.status === Component.Ready` first (network loads aren't immediate), or use the
  non-blocking `component.incubateObject(parent, initialProps)`.
- **`Qt.createQmlObject(qmlString, parent, filePath)`** — build from a QML string. **Avoid:**
  slow (recompiles every call) and fragile. Keep components in files and parameterize them.

Lifecycle:
- The **creation context must outlive** the created object or its bindings/handlers break.
- Dynamically created objects **have no `id`** — refer to them via variables/properties.
- **Delete** with `obj.destroy(delayMs)`; never manually destroy objects created by `Loader`/
  `Repeater`/`Variants`, or objects you didn't create. (Often setting `visible:false`/`opacity:0`
  is enough.)

## JavaScript resources (`.js` files)
Import into QML: `import "logic.js" as Logic` → call `Logic.fn(...)`. The qualifier is **unique**
and **uppercase** (can't shadow `Date`/`Math`). Two flavors:

- **Code-behind (stateful)** — *default*. Each QML instance that imports it gets its **own copy**
  with isolated state. If the `.js` has no `.import` lines it shares the QML instance's scope
  (can touch its objects); otherwise pass values as params.
  ```qml
  // MyButton.qml
  import "my_button_impl.js" as Logic
  Rectangle { MouseArea { onClicked: Logic.onClicked(rect) } }
  ```
- **Shared library (stateless)** — add `.pragma library` as the **first** line. Loaded **once**,
  shared across all importers (saves memory). It **cannot** access QML objects directly — pass
  them as params. Use for pure helper functions.
  ```js
  // factorial.js
  .pragma library
  export function factorial(a) { /* … */ }
  ```

**JS importing JS / modules:** use standard ES modules (`import { factorial } from "f.mjs"`,
files with `.mjs`); the legacy `.import "f.js" as Q` extension is discouraged; `Qt.include()` is
**deprecated** (will be removed). A JS file that *does* import other resources/modules **stops
inheriting** the importing QML document's imports; one that doesn't, inherits them (shared
`.pragma library` scripts never inherit).

## The QML global object (always available, no import)
- **The `Qt` object** — helpers: `Qt.binding(fn)`, `Qt.rgba/r/hsla`, `Qt.color`, `Qt.rect/point/size`,
  `Qt.create*` (above), `Qt.locale()`, `Qt.formatDateTime`, `Qt.enumStringToValue/ValueToString(s)`,
  `Qt.callLater(fn)`, `Qt.quit()`, `Qt.exit()`, plus value constants (`Qt.AlignCenter`, `Qt.LeftToRight`…).
- **Translation:** `qsTr`, `qsTranslate`, `qsTrId`, and the `QT_TR_NOOP`/`QT_TRANSLATE_NOOP`
  macros (use `pragma Translator: <context>` to set the file's context).
- **`gc()`** — manually trigger garbage collection.
- **`print()`** and the **`console`** object — a subset of the FireBug Console API
  (`console.log/warn/error/debug/info/assert`, `console.time/timeEnd`, …).

## Supported standard objects & functions
QML implements **ECMAScript 7** (plus `??` since 5.15, `?.` since 6.2, numeric separators
`1_000_000` since 6.8). Available globals include: `Object`, `Function`, `Array`, `String`,
`Boolean`, `Number`, `Math`, `Date`, `RegExp`, `JSON`, `Map`/`Set`/`WeakMap`/`WeakSet`, `Promise`,
`Symbol`, `Proxy`, `Reflect`, `Atomics`, `ArrayBuffer`/`DataView`/`SharedArrayBuffer`, the
`Error` family, `parseInt/parseFloat/isNaN/isFinite`, URI codecs, `eval`. Array prototype has
`map/filter/find/forEach/reduce/…`; Object has `keys/values/entries/assign/freeze/…`.
QML adds `String.prototype.arg()` and locale-aware conversions on `Date`/`Number`.

## JavaScript environment restrictions
- **No modifying the global object** (in `.qml`). Implicitly, **undeclared variables are
  forbidden** — `a = 1` (where `a` was never declared) throws. Always `let`/`const`/`var`.
- **`this` is undefined** except in bindings, signal handlers, and declared functions (where it
  is the scope object). Elsewhere, use an `id`.
- **Global/top-level code** in an imported `.js` runs in a reduced scope (itself + global object
  only) before the QML environment is ready — only touch script-local state; defer the rest to
  `Component.onCompleted`.

## XMLHttpRequest (network from JS)
QML implements a subset of the W3C `XMLHttpRequest` for async HTTP(S):
```js
function get(url, cb) {
  const r = new XMLHttpRequest();
  r.onreadystatechange = () => {
    if (r.readyState === XMLHttpRequest.DONE) cb(r.status, r.responseText);
  };
  r.open("GET", url);
  r.send();
}
```
`responseText`/`responseXML`/`status`/`statusText`/`responseURL`/`readyState` behave as in
browsers; `open(method, url, async)` (async recommended). It can also read **local files** via a
`file://`/`qrc` URL. **QS:** prefer quickshell `Process`/`Socket`/`FileView` for system I/O; use
XHR for genuine web requests, and remember a quickshell shell runs with your user's privileges —
only fetch trusted resources.

For the full list of available JS objects/functions see the upstream
[List of JavaScript Objects and Functions](https://doc.qt.io/qt-6/qtqml-javascript-functionlist.html).
