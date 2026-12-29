pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Coding agents running in herdr-core terminals (`hc`), here and on connected machines.
// Two JSON-RPC lines to the core (`hc connect`, one message per line): one is subscribed to
// events, the other answers `terminal.list`, asked again on every notification, so the model is
// always a whole fresh snapshot (the 15 s heartbeats count: it heals on its own too).
Singleton {
  id: root

  // one pill per OSC 7501 state; `error` needs you as much as `blocked` does
  readonly property var statuses: ({
    idle:    { label: "idle",      color: "#a6adc8", glyph: "\uf017", states: ["idle"] },
    done:    { label: "done",      color: "#89b4fa", glyph: "\uf00c", states: ["done"] },
    needs:   { label: "needs you", color: "#ff4444", glyph: "\uf0f3", states: ["blocked", "error"] },
    working: { label: "working",   color: "#f9e2af", glyph: "\uf110", states: ["working"] }
  })
  readonly property var pillOrder: ["idle", "done", "needs", "working"]
  // the hover card lists the urgent ones first
  readonly property var cardOrder: ["needs", "working", "done", "idle"]

  // live terminals that report a status (plain shells report none)
  property var agents: []
  readonly property int count: agents.length

  readonly property date now: clock.date

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  // the agents of a pill, the longest in that state first
  function group(id): var {
    return agents.filter(a => statuses[id].states.includes(a.status.state))
      .sort((x, y) => (x.status_ms ?? 0) - (y.status_ms ?? 0))
  }

  // how long ago `ms` was: "2m", "1h 5m" (remote cores may run skewed clocks: never negative)
  function elapsed(ms): string {
    if (!(ms > 0))
      return ""
    const m = Math.max(0, Math.floor((now.getTime() - ms) / Time.minute))
    const h = Math.floor(m / 60)
    return h ? h + "h " + m % 60 + "m" : m + "m"
  }

  property int requestId: 0

  function send(proc, method) {
    proc.write(JSON.stringify({ jsonrpc: "2.0", id: ++requestId, method: method }) + "\n")
  }

  Process {
    id: eventsProc
    command: ["hc", "connect"]
    stdinEnabled: true
    stdout: SplitParser {
      onRead: line => { if (line) list() }
    }
    onStarted: send(eventsProc, "events.subscribe")
    // the core went away (restart, logout): come back shortly
    onExited: retryTimer.restart()
    Component.onCompleted: running = true
  }

  Process {
    id: apiProc
    command: ["hc", "connect"]
    stdinEnabled: true
    stdout: SplitParser {
      onRead: line => {
        if (!line)
          return
        const terminals = JSON.parse(line).result?.terminals
        if (terminals)
          agents = terminals.filter(t => t.status)
      }
    }
    onStarted: list()
    onExited: retryTimer.restart()
    Component.onCompleted: running = true
  }

  function list() {
    send(apiProc, "terminal.list")
  }

  Timer {
    id: retryTimer
    interval: 2000
    onTriggered: { eventsProc.running = true; apiProc.running = true }
  }

  Component.onCompleted: {
    agents = [{ address: "t1", status: { state: "blocked" } }, { address: "t2", status: { state: "error" } },
      { address: "t3", status: { state: "working" } }, { address: "t4", status: { state: "idle" } }]
    console.assert(group("needs").length === 2 && group("working").length === 1 && group("idle").length === 1 && group("done").length === 0, "Agents.group")
    agents = []
    console.assert(elapsed(now.getTime() - 2 * Time.minute) === "2m" && elapsed(now.getTime() - 65 * Time.minute) === "1h 5m"
      && elapsed(0) === "" && elapsed(now.getTime() + Time.hour) === "0m", "Agents.elapsed")
  }
}
