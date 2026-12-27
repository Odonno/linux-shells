# Running & debugging quickshell

The quickshell binary is `qs`. It runs a config, manages instances, tails logs, and does IPC.
Quickshell **live-reloads** your QML on save, so the normal loop is: start it once, edit files,
watch logs.

## Config selection

Quickshell finds configs under each XDG config dir as `<xdg>/quickshell/<name>/shell.qml`.

- `~/.config/quickshell/shell.qml` → the `default` config (run with bare `qs`).
- `~/.config/quickshell/<name>/shell.qml` → run with `qs -c <name>`.
- Any file or folder: `qs -p <path>` (`-p file.qml` or `-p folder`).
- Environment overrides: `QS_CONFIG_PATH`, `QS_CONFIG_NAME`, `QS_BASE_PATH`, `QS_MANIFEST`.

```bash
qs                       # run the 'default' config
qs -c mybar              # run a named config
qs -p ./myshell          # run a folder (needs shell.qml inside) or a specific file
qs -p ~/myshell/foo.qml
qs --current             # print current path/config/manifest and what set them
```

### Manifest (optional, deprecated)
`~/.config/quickshell/manifest.conf` — lines of `name = path` (relative or absolute), `#` for
comments. `-m <file>` selects a manifest; `-c <name>` then picks an entry from it.
```properties
# ~/.config/quickshell/manifest.conf
myconf1 = myconf
myconf2 = ./myconf
myconf3 = myconf/shell.nix
myconf4 = ~/.config/quickshell/myconf
```

## Run options

```bash
qs -d, --daemonize       # detach from the controlling terminal
qs -n, --no-duplicate    # exit immediately if this config is already running
qs -V, --version
```

### Logging
```bash
qs -v                    # INFO level internal logs
qs -vv                   # DEBUG level
qs --log-times           # timestamp each message
qs --no-color            # (or set non-empty NO_COLOR)
qs --log-rules "category=true,*=false"   # QT_LOGGING_RULES format
```

### Debugging
```bash
qs --debug <port>            # open a port for the QML debugger (Qt Creator / GammaRay)
qs --debug 1234 --waitfordebug   # block until a debugger connects, then run
```
Errors print with `file:line` — e.g.
`file:///home/you/.config/quickshell/shell.qml:33: ReferenceError: clock is not defined`.
That line number is your bug; the usual cause is reaching for an `id` across a component
boundary (see `references/qml-quickstart.md` → "The `id` property" and pitfalls in SKILL.md).

## Live reload

On save, quickshell re-evaluates your config and rebuilds objects. Relevant:

- `Quickshell.watchFiles` (bool) — reload whenever watched files change.
- Signals `Quickshell.reloadCompleted` / `Quickshell.reloadFailed`.
- `Quickshell.inhibitReloadPopup()` — suppress the built-in reload-error popup so you can
  show your own (see pattern #14).

To force a reload from QML: `Quickshell.reload()`.

## Instance management

```bash
qs list                  # running instances of this config (oldest-first)
qs list -a               # all instances, all configs
qs list -j               # JSON output
qs list --show-dead      # include dead instances
qs kill                  # kill the oldest instance (default)
qs kill -n               # kill the newest
qs kill --pid 12345      # by pid
qs kill -i <id-prefix>   # by instance id (unique substring allowed)
```
Instance selection flags (`-i/--id`, `--pid`, `-n/--newest`, `--any-display`) work across
`log`, `list`, `kill`, and `ipc`.

## Logs

```bash
qs log                   # print this instance's log file
qs log -f                # follow (live tail)
qs log -t 200            # last 200 lines
qs log -r "rules"        # apply logging rules to the readout
qs log -i <id>           # read a specific instance's log
```

## IPC (talk to a running instance)

Define handlers in your shell, then call them from the CLI or another instance:

```qml
import Quickshell.Io
IpcHandler {
  target: "myshell"
  function greet(name: string): string { return `hi ${name}` }
  signal stuffHappened(info: string)
  property int volume: 50
}
```

```bash
qs ipc show                       # list targets, functions, signals, properties
qs ipc call myshell greet dustin  # call a function (returns its value)
qs ipc wait  myshell stuffHappened      # block until the signal fires once
qs ipc listen myshell stuffHappened     # stream the signal forever
qs ipc prop get myshell volume          # read a property
```
`msg` is the deprecated alias for `ipc call`. Instance selection flags apply here too.

## Common debugging flow

1. Start once: `qs -p .` (or `qs -c <name>`). In another terminal: `qs log -f`.
2. Edit a file and save → quickshell reloads automatically.
3. On a reload failure, read the `ReferenceError`/`TypeError` + `file:line` in the log:
   - `foo is not defined` → you referenced an `id` outside its component. Lift the value
     into a property on the root/singleton and bind to it.
   - `Cannot assign ... to property` → type/value mismatch; check the property's declared
     type with `./scripts/qs_lookup.py <Type>`.
   - Required property not set → add the property assignment at the call site.
4. If the shell wedges: `qs kill` then `qs` again. For a hard look, `qs --debug` + Qt Creator.
5. Compare with the worked examples in `references/patterns.md`.
