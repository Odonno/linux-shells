# QML documents, types, scope & resources

> Adapted and condensed from the **Qt 6 QML documentation** — *QML Documents* topic
> (<https://doc.qt.io/qt-6/qtqml-documents-topic.html>) and its sub-pages:
> [Structure](https://doc.qt.io/qt-6/qtqml-documents-structure.html),
> [Object Attributes](https://doc.qt.io/qt-6/qtqml-syntax-objectattributes.html),
> [Defining Object Types](https://doc.qt.io/qt-6/qtqml-documents-definetypes.html),
> [Scope and Naming Resolution](https://doc.qt.io/qt-6/qtqml-documents-scope.html), and
> [Network Transparency](https://doc.qt.io/qt-6/qtqml-documents-networktransparency.html).
> Qt documentation © The Qt Company Ltd, licensed under the
> [GNU FDL 1.3](https://www.gnu.org/licenses/fdl-1.3.html).
>
> Read this for the authoritative rules behind quickshell's behavior. quickshell-specific
> callouts are marked **QS:**.

## What a QML document is

A **QML document** is a UTF-8 string/file conforming to QML syntax that **defines one QML
object type**. It has three parts:

1. an **optional list of pragmas**,
2. the **import statements**,
3. a **single root object declaration**.

```
pragma Singleton            // optional pragma(s)
import QtQuick              // imports
import Quickshell.Io

ShellRoot {                 // exactly ONE root object
  // object tree…
}
```

- A `.qml` file with an **uppercase name** implicitly defines a reusable type usable by
  neighboring files (see [qml-quickstart.md](qml-quickstart.md) → "Creating your own types").
- **QS:** quickshell's entry point `shell.qml` is lowercase on purpose — it is not a reusable
  type, just the root document loaded by `qs`.
- A document may also use the `.ui.qml` extension (Qt Design Studio UI files, restricted
  subset) — not relevant to quickshell shells.

## Pragmas

`pragma <Name>: <Value>` (some take no value) are instructions to the QML engine that apply
to the whole document. The most useful ones:

| Pragma | Values | Default | Since |
| --- | --- | --- | --- |
| `Singleton` | — | off | 5.2 |
| `ListPropertyAssignBehavior` | `Append` / `Replace` / `ReplaceIfNotDefault` | `Append` | 6.3 |
| `ComponentBehavior` | `Bound` / `Unbound` | `Unbound` *(will become `Bound`)* | 6.4 |
| `FunctionSignatureBehavior` | `Ignored` / `Enforced` | `Enforced` | 6.5 |
| `NativeMethodBehavior` | `AcceptThisObject` / `RejectThisObject` | `RejectThisObject` | 6.5 |
| `ValueTypeBehavior` | `Reference` / `Copy` / `Addressable` / `Inaddressable` / `Assertable` | `Reference` | 6.5+ |
| `Translator` | `<context>` | — | 6.7 |

### `pragma Singleton`
Declares the document's root object as a singleton (one instance, globally accessible). **QS:**
in quickshell, pair it with a `Singleton { }` root. See [patterns.md](patterns.md) #2.

### `pragma ListPropertyAssignBehavior`
Controls how assigning to a **list property** in a derived type behaves (default `Append`):
- `Append` — the new items are *appended* to the base list.
- `Replace` — the list is *replaced* entirely (including the default property).
- `ReplaceIfNotDefault` — replaced unless the property is the default property.

Relevant when you subclass a type with a pre-populated list property and want assignment to
replace rather than accumulate.

### `pragma ComponentBehavior: Bound`  *(important for quickshell)*
By default (`Unbound`), inner components (delegates, inline `Component`s, `Loader` sources)
can be instantiated in a *different* context, so the engine can't be sure outer `id`s exist.
`Bound` **forces every inner component in the file to instantiate only in its original
context**, which makes outer `id`s safe to reference and lets tooling know their types.

Trade-offs:
- **Pro:** fixes a class of "is this id defined?" ambiguity and lets you safely use outer
  `id`s inside delegates.
- **Con:** bound delegates **do not receive context properties** — model data must be passed
  via **`required property`** declarations. Accessing `model.foo` / bare `modelData` from a
  bound delegate stops working.
  ```qml
  pragma ComponentBehavior: Bound
  ListView {
    delegate: Rectangle {
      required property color myColor      // ✅ model data via required property
      color: myColor
      // color: model.myColor              // ❌ no context property when Bound
    }
  }
  ```
  **QS:** the quickshell `Variants` pattern injects each model item into the delegate's
  `modelData`. With `Bound`, declare `required property var modelData` (or a typed required
  property) on the delegate instead of relying on implicit injection.
- On name clashes, outer `id`s override local properties of objects created from a bound
  component.
- The Qt default will switch to `Bound` in a future version — writing required-property
  delegates now is future-proof.

### `pragma FunctionSignatureBehavior`
Since Qt 6.7, function type annotations are **enforced** at call sites (`Enforced`, default).
Set `Ignored` to restore the old lenient behavior (calls with mismatched argument types are
allowed) — at the cost of less ahead-of-time compilation. **QS:** keep the default; write
correctly typed functions.

### `pragma ValueTypeBehavior`
Value types (`rect`, `point`, `size`, `font`, `color`, …) and sequences are normally treated
as **references** (`Reference`, default): mutating a local copy can mutate the source, and a
property write can refresh a stale local reference. Don't rely on this; instead
**re-read value-type properties after any side effect** (a function call or property write):
```qml
function a(): real {
    width = font.pixelSize      // write first…
    return font.pointSize       // …then re-read `font`
}
```
`Addressable` lets you coerce/check value types with `as` / `instanceof` (e.g.
`(someVar as rect).x`, `someVar instanceof rect`) and aids the compiler; pair with `Assertable`
(6.8+) so `as` only checks type instead of constructing. `Copy`/`Reference` are experimental
— avoid.

### `pragma NativeMethodBehavior`
Historical quirk: a C++ method called via a different `this` still uses the object it was
retrieved from. `AcceptThisObject` allows the given `this`; `RejectThisObject` (default) keeps
the old behavior. Rarely needed in pure-QML quickshell shells.

### `pragma Translator: <context>`
Sets the translation context for `qsTr()` calls in the file. For internationalized shells.

## Object attributes

An object declaration defines a type and the object hierarchy instantiated from it. Every
object may have these attributes (all optional, except as noted):

### The `id` attribute
- At most one `id` per object; provided by the language, cannot be overridden.
- Must begin with a **lowercase** letter or `_`, only letters/digits/underscores, not a JS
  keyword. Lowercase, like all identifiers.
- The `id` names the object **anywhere within its context** (the component/document) and must
  be **unique within that context**. It is *not* an ordinary property — you can't read
  `obj.id`, and once set it cannot be changed.
- **QS:** recall `id`s are document-local; don't reach for them across component boundaries
  (see [Scope](#scope-and-naming-resolution) and SKILL pitfalls).

### Property attributes
Definition syntax:
```qml
[default] [virtual] [override] [final] [required] [readonly] property <type> <name>[: <value>]
```
- Declaring a property **implicitly creates** a `<name>Changed` signal and `on<Name>Changed`
  handler. Property names are lowercase; can't be a JS reserved word.
- Any QML **value type** (`int`, `real`, `string`, `bool`, `url`, `var`, …) or **object type**
  works. `var` holds anything (lists, objects, numbers, strings). Enum values are just `int`.
- **Assigning:** on initialization (`name: <value>`) or imperatively
  (`obj.name = value`). A value may be **static** or a **binding expression** (see
  [qml-binding-signals.md](qml-binding-signals.md)).
- **Type safety:** mismatched types error. Some types auto-convert from strings (e.g.
  `color: "red"`).
- **List properties:** `property list<Item> children` / `property list<Rectangle> rects: [ … ]`.
  A single-element list may omit the brackets.
- **Grouped properties** (`font`, `anchors`, `margins`): assign via dot or group notation:
  ```qml
  Text { font.pixelSize: 12; font.bold: true }       // dot
  Text { font { pixelSize: 12; bold: true } }         // group
  ```
  If a grouped property holds an *object* type, the property itself must be **readonly**.

#### Property aliases
`property alias <name>: <aliasReference>` makes `name` a **direct reference** to an existing
property/object (no separate storage; assignments write through). Restrictions: refers only
to objects/properties in scope; no arbitrary JS; reference is mandatory; can't alias attached
properties; depth ≤ 2 (so `alias: rect.border.color` works, but not three levels). An alias's
type is the aliased property's type — inline-declared extras on the target aren't exposed
unless the target is its own component.

#### Default, required, readonly
- **`default`** — the property assigned when a child object is nested without a property name
  (e.g. `Item`'s default property is `data`, which auto-populates `children`). Any type can be
  default but it's only useful for `var`/object/list types. *Don't mix implicit and explicit
  assignment to the same default list property* (undefined ordering). A default property can
  alias another's children to reparent them.
- **`required`** — must be set at instantiation or the type won't load (warning + null for
  dynamic creation). Can't assign an initial value to a required property from within the
  same declaration. **In delegates**, required properties whose names match model roles are
  auto-filled with that role's value (the modern, `ComponentBehavior: Bound`-compatible way
  to get model data).
- **`readonly`** — must be initialized at declaration; can't be reassigned afterward. Can't
  also be `default`.

#### Property modifier objects ("on" syntax)
```qml
NumberAnimation on x { duration: 200 }   // an object that acts on an existing property
```
Instantiates a modifier object targeting a pre-existing property. Applicability isn't
language-enforced (a `NumberAnimation` on a non-numeric property silently does nothing).

### Signal attributes
```qml
signal <name>[([<param>: <type>[, …]])]      // parentheses optional with no params
```
Emit by invoking as a method (`root.activated(x, y)`). Two signals/methods can't share a name
in one type block, but a signal may reuse an inherited name (hides the old one — risky).
Parameter types are required when params are present (same types as properties). Prefer the
`param: type` colon form over the `signal foo(string x)` form.

### Signal handler attributes
- `on<Signal>` (capitalize first letter) — set to a function (preferred) or block:
  ```qml
  onErrorOccurred: (msg, line, col) => console.log(`${line}:${col}: ${msg}`)
  ```
  Omit trailing params you don't need; use `_` placeholders for leading ones. Handlers need
  **no type annotations** (the signal already provides them; annotations are forbidden on
  handlers). The old "inject params into a block" style is deprecated and warns.
- **Property change handlers:** every property `bar` has `onBarChanged`. A handler for a
  **value-type** property fires when *any* of its attributes change (not per-sub-property);
  there's no `onFont.pixelSizeChanged`.
- Don't call handlers directly — emit the signal, or factor shared code into a function.

### Method attributes
```qml
function <name>([<p>[: <type>][, …]]) [: <returnType>] { … }
```
Param types default to `var`; declaring them helps `qmlcachengen` and maintainability. A
method on a type's **root object is externally callable** (its public API); move private
logic to a non-root object or a `.js` file. Reusing an inherited method name hides it.

### Attached properties & attached signal handlers
`<AttachingType>.<property>` / `<AttachingType>.on<Signal>` annotate an object with extra
members provided by another type. Common ones: `ListView.isCurrentItem`, `Component.onCompleted`,
`Component.onDestruction`, `Keys.onPressed`, and quickshell's `WlrLayershell.layer`.
- The attaching instance is attached to a **specific object, not its children** — a child
  reading it must qualify the root: `delegateItem.ListView.isCurrentItem`.
- An attached read resolves on the **scope object** when unqualified, so qualify the intended
target when it lives on a child/ancestor.

### Enumeration attributes
```qml
// MyText.qml
Text {
  enum TextType { Normal, Heading }        // type & values must start uppercase
  property int textType: MyText.TextType.Heading
  font.bold: textType === MyText.TextType.Heading
}
```
Reference as `<Type>.<EnumType>.<Value>` or `<Type>.<Value>`. Enums are stored as their
underlying numeric type (see [qml-typesystem.md](qml-typesystem.md)).

## Defining object types through documents

### Naming
A type is defined by a file `<TypeName>.qml` where the name:
- is alphanumeric or underscores, and
- **begins with an uppercase letter**.

It is automatically available to other files in the **same directory**. (The engine does not
auto-search remote directories; a `qmldir` is needed there.) File-name case is significant on
UNIX — match it exactly to the type name.

### Inline components
Declare a type *inside* a file without a separate file:
```qml
// Images.qml
import QtQuick
Item {
    component LabeledImage: Column {        // declared inline
        property alias source: image.source
        property alias caption: text.text
        Image { id: image; width: 50; height: 50 }
        Text { id: text; font.bold: true }
    }
    Row {
        LabeledImage { source: "a.png"; caption: "Before" }   // used by name, in-file
        LabeledImage { source: "b.png"; caption: "After" }
    }
    property LabeledImage selectedImage                       // usable as a type
}
```
From **other files**, qualify with the declaring file: `Images.LabeledImage { … }`.
- Inline components **do not share scope** with their container — don't reference the
  container's `id`s from inside one (it will `ReferenceError` when used elsewhere).
- Inline components **cannot be nested**.

### Accessible attributes
A custom type exposes everything on its **root object**: its own declared properties, signals
and methods, plus everything inherited from the root's type. Consumers can override inherited
properties (e.g. set `color` on a `Rectangle`-rooted type). **`id`s are NOT exported** — they
are document-local; expose internal state via properties/`property alias`/signals instead.

## Scope and naming resolution

### JavaScript scope is respected
Local JS variables obey normal JS scoping; a local `a` in a function shadows the object's
`a` property. Each function/binding/file has its own variable object.

### Binding scope object
The object that **owns** a binding is its *scope object*; its properties are accessible
**unqualified** in that binding (you rarely need `this`):
```qml
Item {
    anchors.left: parent.left   // `parent` is the Item's own property
}
```
**Attached properties** also conceptually exist on the scope object — so an *unqualified*
attached read resolves on the scope object, which may not be what you want. Qualify the
intended object explicitly:
```qml
PathView {
    delegate: Rectangle {
        id: root
        Image { scale: root.PathView.scale }   // qualify: PathView attaches to `root`
    }
}
```
**QS:** this is why `WlrLayershell.layer` and `Component.onCompleted` work — they're attached
properties.

### Component scope
A component's scope = the union of its **object `id`s** and its **root object's properties**.
Both are reachable unqualified anywhere in the component. `id`s take precedence over
properties of the same name (except JS-local variables).

### Component instance hierarchy (dynamic scoping)
Component instances link their scopes into a hierarchy: an instance can reach the component
scopes of its **ancestors**. QML is **dynamically scoped** — the same component may resolve a
name differently depending on where it is used:
```qml
// TitlePage.qml
Item {
    property string title
    TitleText { size: 22 }     // TitleText can see `title` from here
}
// TitleText.qml
Text { property int size; text: "<b>" + title + "</b>" }   // `title` from the user's context
```
Dynamic scoping is powerful but fragile. **Prefer explicit property interfaces** for reusable
components:
```qml
TitleText { title: root.title }   // pass it in explicitly
```

### Do NOT reference a root object `id` from another component
An `id` is valid only within the document that declares it. Reaching for an outer `id` from a
different file "works" only by accident of dynamic scoping, breaks encapsulation, and fails
when the component is reused in another context or instantiated dynamically:
```qml
// CustomItem.qml — DON'T do this
Rectangle { width: root.width }     // `root` is not declared here!
```
Expose state through **properties, `property alias`, or signals** instead. This is the same
root cause as quickshell's most common bug (an `id` inside a `Variants`/`Repeater`/`Loader`
delegate not being reachable outside) — see [SKILL.md](../SKILL.md) pitfalls.

**QS:** quickshell makes this easy to hit because `Variants`, `Repeater`, `LazyLoader`, and
singletons create/replace components at runtime. Lift shared state onto the `ShellRoot`, a
`Scope`, or a `Singleton` property and bind to it.

### Overridden properties
If a derived type redeclares a property name from its base, the two are **entirely separate**:
each is resolved by the scope that references it, and each has its **own** change signal
(`onXChanged` for one is not fired by the other). An alias refers to exactly one of them.

### No clashes with the JS global object
QML forbids type/id/property names that conflict with global-object properties, so
`Math.min(10, 9)` etc. always behave as expected.

## Resource loading & network transparency

QML is **network-transparent**: any `url` property accepts a remote or local URL, and the
engine handles fetching.

```qml
Image { source: "http://example.com/images/logo.png" }   // remote
Image { source: "images/logo.png" }                      // relative (local during dev)
```

- **Relative URLs** resolve against the URL of the document that contains them (so the same
  `"images/logo.png"` means different absolute paths in different locations). An already-
  absolute URL is assigned as-is.
- **QRC scheme** (`qrc:/path`) references content compiled into a binary via Qt's resource
  system; content inside can use relative URLs unaware it is compiled in.
- **QS:** quickshell-specific URL schemes include `image://icon/<name>` (themed icons, used by
  `IconImage`/`Image`) and quickshell's `dataDir`/`stateDir`/`cacheDir` file paths.

### Import limitations on the network
`import` is network-transparent **only with an `as` clause**:
- `import "dir"` — local only
- `import ModuleURI` — local only
- `import "dir" as D` — works over the network
- `import "moduleUrl" as U` — works over the network

### Security
QML content is a chain of **trusted** content. Loading and executing remote/untrusted QML or
JavaScript is equivalent to downloading and running an executable — the engine will not block
it. Do **not** use `import`, `Loader`, or `XMLHttpRequest` to load untrusted code, and
validate any untrusted data you load. **QS:** a quickshell shell runs as your user with full
desktop access; treat any `Process` command, `Socket` connection, or remote `source` as
trusted input.
