pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  property int interval: Time.minute
  property bool loaded: false
  property string level: ""
  property var windows: []
  property string apiKey: ""

  // minute-precision clock driving the "resets in" countdown
  readonly property date now: clock.date

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  FileView {
    // the key `pi /login` writes; the same file the pi-quotas extension reads
    path: Quickshell.env("HOME") + "/.pi/agent/auth.json"
    onLoadedChanged: if (loaded) apiKey = JSON.parse(text())?.zai?.key ?? ""
  }

  Timer {
    interval: root.interval
    running: root.apiKey !== ""
    repeat: true
    triggeredOnStart: true
    onTriggered: fetch()
  }

  // the key stays in-process: it never appears on a curl command line
  function fetch() {
    const xhr = new XMLHttpRequest()
    xhr.open("GET", "https://api.z.ai/api/monitor/usage/quota/limit")
    xhr.setRequestHeader("Authorization", "Bearer " + apiKey)
    xhr.setRequestHeader("Accept", "application/json")
    xhr.timeout = 10000
    xhr.onload = () => {
      if (xhr.status !== 200) return
      const data = JSON.parse(xhr.responseText)?.data
      if (!data) return
      windows = parse(data)
      level = data.level ?? ""
      loaded = true
    }
    xhr.send()
  }

  // Z.ai limits[]: CREDIT_LIMIT/TOKENS_LIMIT windows with unit 3=hour, 4=day, 6=week.
  // `percentage` is used %, `usage` the allowance (0 on percent-only plans), `currentValue` the spend.
  function parse(data): var {
    const out = []
    for (const l of data.limits ?? []) {
      const n = l.number ?? 1
      const hours = l.unit === 3 ? n : l.unit === 4 ? n * 24 : l.unit === 6 ? n * 168 : 0
      if ((l.type !== "CREDIT_LIMIT" && l.type !== "TOKENS_LIMIT") || !hours) continue
      const limit = l.usage ?? 0
      const used = l.currentValue ?? 0
      out.push({
        label: n + (l.unit === 3 ? "h" : l.unit === 4 ? "d" : "w"),
        percent: l.percentage ?? (limit > 0 ? 100 * used / limit : 0),
        used: used,
        limit: limit,
        resetsAt: l.nextResetTime ?? 0,
        hours: hours
      })
    }
    return out.sort((a, b) => a.hours - b.hours)
  }

  function countdown(ms): string {
    if (!(ms > 0)) return ""
    const m = Math.floor(ms / Time.minute)
    const d = Math.floor(m / 1440)
    const h = Math.floor(m / 60) % 24
    return d ? d + "d " + h + "h" : h ? h + "h " + m % 60 + "m" : m + "m"
  }

  Component.onCompleted: {
    const w = parse({ limits: [
      { type: "CREDIT_LIMIT", unit: 3, number: 5, usage: 2000, currentValue: 130, percentage: 6, nextResetTime: 1798502851467 },
      { type: "CREDIT_LIMIT", unit: 6, number: 1, usage: 10000, currentValue: 971, percentage: 9, nextResetTime: 1798625728983 }
    ] })
    console.assert(w.length === 2 && w[0].label === "5h" && w[0].percent === 6 && w[0].used === 130 && w[0].limit === 2000
      && w[1].label === "1w" && w[1].percent === 9, "Quotas.parse", JSON.stringify(w))
    console.assert(countdown(37 * Time.hour) === "1d 13h" && countdown(45 * Time.minute) === "45m" && countdown(0) === "", "Quotas.countdown")
  }
}
