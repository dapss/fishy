<div align="center">

<img src="icon.svg" alt="fishy" width="84" />

# fishy

**An ASCII fish tank idle game for Windows that doubles as a desktop widget.**

Feed your fish, collect their coins, grow a tank full of rare fish, and let it keep earning in a corner of your screen.

[![Release](https://img.shields.io/github/v/release/dapss/fishy?style=flat-square&color=5fb3d9)](https://github.com/dapss/fishy/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/dapss/fishy/total?style=flat-square&color=7fcf9f)](https://github.com/dapss/fishy/releases)
[![License: GPL v3](https://img.shields.io/badge/license-GPL--3.0-e0b040?style=flat-square)](LICENSE)
[![Windows x64](https://img.shields.io/badge/Windows-x64-0078d4?style=flat-square)](#download)
[![Godot 4.7](https://img.shields.io/badge/Godot-4.7-478cbf?style=flat-square&logo=godotengine&logoColor=white)](https://godotengine.org)

**[Download](https://github.com/dapss/fishy/releases/latest)** · [Features](#features) · [Quick start](#quick-start) · [Guide](docs/GUIDE.md) · [FAQ](#faq) · [Build](#build-from-source)

<img src="docs/images/demo.gif" alt="A golden fish visitor crossing a busy fishy tank" width="800" />

</div>

## Features

<table>
<tr>
<td width="50%"><img src="docs/images/hero.png" alt="A full tank by day" /></td>
<td width="50%"><img src="docs/images/night.png" alt="The same tank at night, with sleeping fish and a moonbeam" /></td>
</tr>
<tr>
<td><b>A living ASCII aquarium.</b> 13 species, from the humble Guppy <code>&gt;&lt;'&gt;</code> to the glowing Anglerfish, each with its own food, sprite and personality. Sharks hunt guppies, jellyfish pulse, stingrays glide over the sand.</td>
<td><b>Day and night, and seasons.</b> The tank follows your clock and calendar: warm dawns, moonlit nights with sleeping fish, snow in winter and falling leaves in autumn.</td>
</tr>
<tr>
<td><img src="docs/images/fishdex.png" alt="The Fishdex: fish and rare colors found" /></td>
<td><img src="docs/images/widget.png" alt="fishy as a tiny desktop widget" /></td>
</tr>
<tr>
<td><b>Collect them all.</b> Any fish might be a rare color: albino, golden, midnight or rainbow. The Fishdex tracks every find, and each one adds a little to your income forever.</td>
<td><b>Made for the corner of your screen.</b> Borderless, always on top, snaps above the taskbar, readable down to 360x240. Keeps earning while closed, and sips battery when you're busy.</td>
</tr>
</table>

**And more:**

- **An idle game that lasts.** The first fish come in minutes; later ones take hours, then days. Move to a new tank for pearls and buy perks that last forever.
- **Visitors.** A golden fish, a sea turtle, a message in a bottle or even a whale swims by now and then. Click it in time for a gift.
- **Pets, not just numbers.** Name your fish, pat the Axolotl until it bursts with joy, and keep the glass clean (with real sponge physics), or fish get sick.
- **Light in the water.** Slow light rays and a shimmering sand floor, plus an optional retro monitor look.
- **No hassle.** Auto-saves with rolling backups, one-click updates that always ask first, and a per-user installer with no admin prompt.

## Download

Get the latest version from **[Releases](https://github.com/dapss/fishy/releases/latest)**:

| File | What it is |
|---|---|
| `fishy-setup-vX.Y.Z.exe` | **Installer (recommended).** Installs for your user only (no admin prompt) and adds a Start menu entry. Uninstall from **Settings > Apps**. |
| `fishy-vX.Y.Z-windows.zip` | **Portable.** Unzip anywhere and run `fishy.exe`. |

fishy updates itself: it checks for a new version when it opens and every 5 hours, and always asks before downloading. Your save is stored separately from the game, so updating, switching between installer and zip, or uninstalling never touches your progress.

> [!NOTE]
> fishy isn't code-signed yet, so Windows SmartScreen may warn you the first time. Click **More info**, then **Run anyway**.

## Quick start

1. **Click the water** to drop food when a fish is hungry (`?`).
2. **Click the `$` coins** on the sand to collect them (or press `Space`).
3. **Buy more fish and upgrades** in the shop below the tank. A snail collects coins for you; an auto-feeder feeds for you.
4. **Press `Esc`** for settings, where you can turn fishy into a desktop widget: borderless, always on top, snapped to a corner.

| Key | Does | Key | Does |
|---|---|---|---|
| `1`-`9`, `0` | Buy a fish | `F` | Feed every hungry fish |
| `Space` | Collect all coins | `W` | Clean the glass |
| `D` | Fishdex | `O` | Pearls and new tanks |
| `Tab` | Next tab (shop or settings) | `F1` | Help |

Everything else (food, pearls, dirt, visitors, every control) is in the **[guide](docs/GUIDE.md)**.

## System requirements

- Windows 10 or 11, 64-bit
- A graphics card with OpenGL 3.3 (anything from the last ten years)
- About 110 MB of disk space

## Privacy

fishy has no accounts, ads or tracking. The only thing it sends over the internet is the update check: a request to GitHub's public releases page for this repository. You can turn it off in **Settings > Save**. Your save stays on your computer in `%APPDATA%\Godot\app_userdata\fishy\`.

## FAQ

<details>
<summary><b>Windows says the app is unrecognized. Is it safe?</b></summary>

That's SmartScreen warning about an app that isn't code-signed, which costs money most hobby projects don't have. The full source is in this repository and every release is built from it. Click **More info**, then **Run anyway**.

</details>

<details>
<summary><b>Do my fish keep earning when fishy is closed?</b></summary>

Yes, for up to 12 hours at a time. A snail collects most of the coins dropped while you're away. With **Keep running when closed** (Settings > Window), fishy hides in the system tray instead of quitting.

</details>

<details>
<summary><b>Where is my save, and how do I move it to another PC?</b></summary>

In `%APPDATA%\Godot\app_userdata\fishy\`, with automatic backups in the `backups` folder. Use **Settings > Save > Export** on the old PC and **Import** on the new one.

</details>

<details>
<summary><b>The tank looks too dark, or I'd rather not deal with dirt.</b></summary>

Turn off **Water light** or set **Day and night** to **Day** in Settings > Look. Dirt and fish dying from it can each be turned off in Settings > Game.

</details>

## Build from source

You need **[Godot 4.7](https://godotengine.org)** (the project uses the GL Compatibility renderer).

```powershell
git clone https://github.com/dapss/fishy.git
cd fishy
godot --path .
```

Or open `project.godot` in the Godot editor and press `F5`.

To export the Windows exe (the `Windows Desktop` preset, writing `build/fishy.exe` with everything embedded):

```powershell
godot --headless --export-release "Windows Desktop"
```

To build the installer, install [Inno Setup 6](https://jrsoftware.org/isinfo.php) and run it with the version from `project.godot` (writes `build/fishy-setup-vX.Y.Z.exe`):

```powershell
ISCC.exe /DAppVersion=X.Y.Z installer\fishy.iss
```

Releases are tagged `vX.Y.Z` (matching `application/config/version` in `project.godot`) and carry the installer, the zip and the bare `fishy.exe`. The in-game updater downloads the asset named exactly `fishy.exe`.

<details>
<summary>Project structure</summary>

Everything (UI, gameplay, sound) is GDScript, with no other dependencies:

```text
fishy/
├── project.godot             # Godot 4.7 project config (GL Compatibility, transparent window)
├── export_presets.cfg        # Windows x64 single-exe export preset
├── main.tscn                 # Root scene entry point
├── icon.svg                  # App and tray icon
├── LICENSE                   # GPL v3
├── docs/
│   ├── GUIDE.md              # The full game guide
│   └── images/               # Screenshots for the README
├── installer/
│   ├── fishy.iss             # Inno Setup script (per-user installer)
│   └── README.txt            # Readme shipped with the installer and the zip
└── scripts/
    ├── main.gd               # Game loop, HUD, shop, pearls, Fishdex, window/widget modes, tray, saves & backups
    ├── tank.gd               # Character-grid ASCII simulation and renderer
    ├── data.gd               # Species, colors, visitors, seasons, upgrades, perks, tuning
    ├── dirt.gd               # Grime grid: algae growth, sponge wiping, save format
    ├── changelog.gd          # Release notes for the "What's new" card
    ├── audio.gd              # Procedurally synthesized sound effects
    ├── settings.gd           # Preference defaults and config file persistence
    ├── updater.gd            # GitHub release check, download, and exe swap
    ├── water.gdshader        # Water light: rays, depth gradient, sand shimmer, night, seasons
    ├── retro.gdshader        # Retro screen: curved glass, scanlines, glow, afterglow
    └── ui/                   # Cards and panels shown over the tank
        ├── settings_panel.gd # Settings (tabs: Window, Look, Game, Save)
        ├── fish_card.gd      # Fish naming, stats, sell / cure / revive / flush
        ├── fish_list.gd      # Fish roster
        ├── pearl_card.gd     # Pearl perks and moving to a new tank
        ├── fishdex_card.gd   # Fishdex: fish, rare colors and visitors found
        ├── help_card.gd      # In-game help and shortcuts
        ├── info_card.gd      # Offline earnings and lifetime stats
        ├── update_card.gd    # "New version" prompt with progress
        └── resize_grip.gd    # Corner resize handle for borderless mode
```

</details>

## Changelog

See [Releases](https://github.com/dapss/fishy/releases) for what changed in each version. The game also shows a "What's new" card after every update.

## License

fishy is free software: you can redistribute it and/or modify it under the terms of the [GNU General Public License v3.0](LICENSE). In short, anyone may use, share and change it, and anyone who distributes a version of it must share its source under the same license.
