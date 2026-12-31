# My Linux shells

<div align="center">

A custom module for Hyprland using Quickshell.

![Quickshell](https://img.shields.io/badge/Quickshell-0.3.2-blue?style=flat-square)
![Hyprland](https://img.shields.io/badge/Hyprland-Compatible-purple?style=flat-square)
![Qt6](https://img.shields.io/badge/Qt-6-green?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-orange?style=flat-square)

</div>

## Components & Widgets

Here is the list of components & widgets in this project.

### Top bar

A minimalistic top bar with the following features:

* a home menu button (open menu widget)
* an Hyprland workspace view (with icon for each workspace when possible)
* utility links (bluetooth, network, volume)
* system metrics (CPU, GPU, RAM)
* AI quotas for the Z.ai GLM coding plan (radial 5-hour and weekly gauges; hover for used/resets details)
* Herdr agents: pills counting the coding agents running in herdr-core terminals per status (idle / done / needs you / working), shown only while there are any; hover for the list (address, project, time in that state), click a row to show that agent in Herdr or the pill to raise its window
* Apple Music (apple-music-rust) player: title and previous/play/next in the bar; hover (or click to pin) for artwork, artist, album, seek bar, shuffle/repeat and volume, tinted by the cover's dominant color; launches the player when it is not running (configured in `Settings.qml`)
* current weather
* current time
* a button displayed when system updates are available

![Top bar image](images/topbar.png)

## Get started

First, let's start by copying the project file in the quickshell configuration folder:

```sh
cp -r icons ~/.config/quickshell/icons
cp *.qml ~/.config/quickshell/
```

If you want to make some changes, start this task to ensure the changes are synced:

```sh
while inotifywait -e close_write *.qml; do
  cp *.qml ~/.config/quickshell/
done
```

Finally, run the quickshell project:

```sh
qs
```
