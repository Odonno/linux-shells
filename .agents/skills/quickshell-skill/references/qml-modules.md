# QML modules & imports

> Adapted from the Qt 6 *QML Modules* topic and the import pages:
> [Import Statements](https://doc.qt.io/qt-6/qtqml-syntax-imports.html),
> [Directory Imports](https://doc.qt.io/qt-6/qtqml-syntax-directoryimports.html),
> [Importing JavaScript Resources](https://doc.qt.io/qt-6/qtqml-javascript-imports.html),
> [QML Modules](https://doc.qt.io/qt-6/qtqml-modules-topic.html),
> [qmldir Files](https://doc.qt.io/qt-6/qtqml-modules-qmldir.html),
> [Identified Modules](https://doc.qt.io/qt-6/qtqml-modules-identifiedmodules.html), and
> [Legacy Modules](https://doc.qt.io/qt-6/qtqml-modules-legacymodules.html).
> © The Qt Company Ltd, [GNU FDL 1.3](https://www.gnu.org/licenses/fdl-1.3.html).

**QS context:** quickshell ships its types as identified QML modules (`Quickshell`,
`Quickshell.Io`, `Quickshell.Services.Pipewire`, …). You *consume* modules by importing them; you
almost never *author* a module or write C++/CMake — that's how quickshell itself is built. This
file covers the import system in depth and summarizes module authoring so you understand what's
behind the types.

## Import statements (in detail)
Every QML document begins with imports telling the engine where to resolve type names. Three
kinds:

### Module (namespace) imports
```qml
import <ModuleIdentifier> [<Major.Minor>] [as <Qualifier>]
```
- `ModuleIdentifier` — dotted URI (`Quickshell.Io`, `QtQuick.Controls`).
- `Major.Minor` — optional version. Omit for latest; omit the minor for the latest minor of a
  given major. Pinning matters more for quickshell than Qt (its API moves faster).
- `Qualifier` — optional **uppercase** local namespace; types must then be prefixed
  (`import QtQuick as Core; Core.Rectangle {}`). Multiple modules may share one qualifier.
- Without an import, using a type it provides is a load error.

Examples:
```qml
import QtQuick
import QtQuick.Controls 6.0
import Quickshell.Io as Io
```

### Directory imports
```qml
import "<DirectoryPath>" [as <Qualifier>]
```
- Relative or absolute local path; the types in it become available by filename
  (`import "../widgets"` → use `MyWidget {}`).
- **Implicit import:** a document's own directory is auto-imported (no `"."` needed) — that's
  why neighboring uppercase `.qml` files are usable without an import.
- Directory imports rank **below** module imports (a module type wins on name clash).
- Remote directories require a directory-listing `qmldir`; local ones don't. Keep imports local
  unless you really mean a URL.

### JavaScript resource imports
```qml
import "<file>.js" as <Qualifier>
```
The qualifier is **unique** (one-to-one with the file) and **uppercase**. See
[qml-javascript.md](qml-javascript.md) for code-behind vs shared-library `.js`.

## Import path & debugging
Identified modules are found on the **import path** (app dir, `qrc:/qt/qml`, `QML_IMPORT_PATH`
env, Qt's install path). Add paths via `QQmlEngine::addImportPath()` or the `qml -I <path>` tool.
For load problems, set `QML_IMPORT_TRACE=1`. **QS:** `qs`/quickshell wire the quickshell modules
into the engine for you; you don't manage the import path in a shell.

## What a "module" is
A **QML module** is an installable, versioned collection of types/resources under a unique
namespace URI, typically packaged in a binary (via `qt_add_qml_module` in CMake). Two maturity
tiers in Qt 6:

- **Modern modules** (preferred): QML files + optional C++ types, described by CMake
  (`qt_add_qml_module`), `QTP0001` puts them under `qrc:/qt/qml`, loaded by
  `QQmlApplicationEngine::loadFromModule("Uri", "TypeName")`. Types are registered with
  `QML_ELEMENT`/`QML_NAMED_ELEMENT`/`QML_SINGLETON`/etc.; a generated `qmldir` + `.qmltypes`
  describes the API for tooling. **This is how quickshell and QtQuick are packaged.**
- **Old/legacy modules**: hand-written `qmldir`, plugin `.so`, `qmlplugindump`-generated
  `.qmltypes`. Supported but discouraged for new modules.

**Identified modules** are referenced by URI (`import Quickshell.Io`); **directory** "modules"
are just folders imported by path (no versioning, no namespace registration).

## qmldir files (two kinds)
- **Module-definition `qmldir`** — starts with `module <URI>`; declares types, singletons,
  internal files, versions, plugins. Modern modules generate this from CMake; you shouldn't
  hand-write it.
- **Directory-listing `qmldir`** — *no* `module` line; just maps type names to files for a folder
  imported by path. Only needed for remote/shared directories (local folders auto-derive names).

## Module authoring you can skip (quickshell-internal)
These describe building types in C++ and wiring them via CMake — useful context for *how*
quickshell's types exist, but a shell author doesn't do this:
- **Define C++ types** with `QML_ELEMENT`/`QML_NAMED_ELEMENT`; expose properties via `Q_PROPERTY`
  (with a `NOTIFY` signal), methods via `Q_INVOKABLE`/slots, signals via `Q_SIGNAL`; mark
  singletons `QML_SINGLETON`, attached types with `QML_ATTACHED`.
- **Register** types (modern: CMake `qt_add_qml_module` + macros; legacy: `qmlRegisterType`).
- **CMake integration**: `qt_standard_project_setup()`, `qt_add_qml_module(target URI …
  QML_FILES …)`, `DEPENDENCIES`/`IMPORT_PATH`, `loadFromModule` to launch.
- **Migration** helpers: `qt6-modernize-qml-modules`, the `port-to-qt-add-qml-module` guide
  (remove hand-written `qmldir`/`qmltypes`/`qrc`/registration plugins; replace directory imports
  with module imports).

For the rare case you extend quickshell itself with C++, read the upstream
[Defining QML Types from C++](https://doc.qt.io/qt-6/qtqml-cppintegration-overview.html) and
[CMake integration](https://doc.qt.io/qt-6/qtqml-modules-cmake-integration.html) pages. For shell
authoring, stay in QML + the occasional `.js`.
