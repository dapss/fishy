<div align="center">

<img src="icon.svg" alt="fishy" width="84" />

# fishy

An ASCII fish tank idle game for Windows that doubles as a desktop widget.

[![Release](https://img.shields.io/github/v/release/dapss/fishy?style=flat-square&color=5fb3d9)](https://github.com/dapss/fishy/releases)
[![Godot 4.7](https://img.shields.io/badge/Godot-4.7-478cbf?style=flat-square&logo=godotengine&logoColor=white)](https://godotengine.org)
[![Windows x64](https://img.shields.io/badge/Windows-x64-0078d4?style=flat-square)](#download)

[Download](#download) · [Features](#features) · [How to Play](#how-to-play) · [Dirty Tanks](#dirty-tanks) · [Desktop Widget](#desktop-widget) · [Controls](#controls) · [Build from Source](#build-from-source)

</div>

## Download

Get the latest version from [Releases](https://github.com/dapss/fishy/releases/latest):

- **Installer (recommended):** run `fishy-setup-vX.Y.Z.exe`. It installs fishy for your user only (no admin prompt) into `%LOCALAPPDATA%\Programs\fishy` and adds a Start menu entry. Uninstall it from **Settings > Apps** like any other program.
- **Portable zip:** unzip `fishy-vX.Y.Z-windows.zip` anywhere and run `fishy.exe`.

Your save is stored separately (see [Saves and Backups](#saves-and-backups)), so switching between the two, updating, or uninstalling never touches your progress.

### Updates

From v0.2.0 on, fishy checks GitHub for a new version a few seconds after launch (and, from v0.6.0, again every 5 hours while it runs). If one is out, it shows what's new and asks first: **Update and restart** downloads the new `fishy.exe`, swaps it in and restarts, and **Later** leaves everything as is. You can also check from **Settings > Save > Check for update**, or turn the checks off there. If you click **Later**, the 5-hour check only mentions that version in the message line instead of asking again. If you're on v0.1.0, download v0.2.0 once by hand.

> [!NOTE]
> `fishy.exe` is not code-signed, so Windows Defender SmartScreen may show a warning on first launch. Click **More info**, then **Run anyway**.

## Features

- Character-grid ASCII aquarium with animated swimming, blinking eyes, drifting bubbles, rising floating text, seaweed, snails, and a tiny castle.
- Thirteen fish species to collect, from Guppy (`><'>`) to Anglerfish, each with its own sprite, speed, coin interval, and XP leveling up to level 5. Sharks hunt guppies instead of eating pellets, and algae eaters graze grime off the glass.
- Desktop widget mode with borderless window, always-on-top pinning, experimental transparent background, size presets, and corner/edge snapping.
- Compact layout with a pop-up shop and responsive font scaling so the tank stays readable in small windows down to `360x240`.
- Code-synthesized sound effects (coins, food, splashes, level-ups, purchases, sales, pats, chomps, sponge squeaks) with volume control and one-key mute.
- Individual fish cards for naming and inspecting fish, a fish list overlay (`L`) to jump to any fish, sell undo (`Ctrl+Z`), and lifetime stats.
- Offline earnings for up to 12 hours while closed, plus optional system tray mode, battery saver (`10` FPS unfocused), and Start with Windows.
- Automatic saving, rolling backups (last 10 kept), and save export/import built into Settings.
- Food that matters: every fish eats only its own kind (free flakes, or pellets, shrimp and plankton from the shop), and the auto-feeder draws from your stock.
- A Dawa that wants pats instead of food: it droops when it's lonely, and if you keep patting a happy one it bursts into a celebration of fireworks and rainbow confetti, then drops coins twice as often for a minute.
- Dirty tanks: grime grows on the glass in random algae patches, and you scrub it off by hand in clean mode, with sponge physics (stroke speed, smearing, a sponge that fills up and needs rinsing).
- Dirty water has consequences: fewer coins, sick fish, lost levels and, if left fully covered, dead fish you can revive with Fish Medicine or flush.
- A Fishdex (`D`): every fish you buy might be a rare color (albino, golden, midnight when bought at night, or very rarely rainbow). Rare fish earn 25% to 100% more, and every fish and color you find adds +0.5% coins forever, through every tank.
- Seasons from your calendar: snow in winter, petals in spring, brighter sun in summer, falling leaves in autumn, plus a few holiday touches (New Year, Valentine's, Halloween, Christmas).
- Visitors: now and then a golden fish, a sea turtle, a message in a bottle, a school of lanternfish (at night) or, in tanks you've moved to, a whale swims by. Click it before it leaves for a gift sized to your income: coins, a coin bonus or free food.
- Day and night from your computer's clock: warm light at dawn and dusk, darker water and a moonbeam at night. Day fish (Guppy, Classic, Angel, Betta) doze near the bottom at night, earning and getting hungry more slowly, while the Jellyfish, Octopus and Anglerfish earn 25% more.
- One-click updates from GitHub releases (always asks first), a per-user installer, and a "What's new" card after each update.

## How to Play

Fish swim around the tank and drop `$` coins that sink to the sand. Click a coin, or drag across several, to collect them.

Over time, fish get hungry and show a `?` above them. Click anywhere in the water to drop food. Eating gives XP and levels a fish up (max level 5), increasing the value of every coin it drops. Starving fish (`!`) stop dropping coins until fed.

Each fish eats only its own food (see [Food](#food)).

Spend coins in the shop on new fish and upgrades. The shop has tabs for Fish, Food, Upgrades and Pearls (`Tab` switches); a dot marks any tab with something you can afford. Right-click or double-click any fish to name it, check its stats, or sell it (you have 8 seconds to undo a sale with `Ctrl+Z`).

Keep the glass clean (see [Dirty Tanks](#dirty-tanks)).

Your tank keeps earning while the game is closed, up to 12 hours per session. Without a snail, 15% of offline coins are collected before they disappear; owning at least one snail raises that to 85%. Nobody pats a Dawa while you're away, so it gets lonely but keeps making half its coins. Sharks eat what the Guppy hatchery hatches.

fishy is paced as an idle game: the first fish come within minutes, but the later ones take hours and then days to save up for, and each extra fish of a kind costs more than the last (15% more for the cheap ones, up to 27% more for sharks).

<details>
<summary>Fish species (13)</summary>

| Species | Sprite | Cost | Base coin | Interval |
|---|---|---:|---:|---:|
| Guppy | `><'>` | $10 | $1 | 5s |
| Dawa | `())==D` | $75 | $5 | 7s |
| Classic | `><((((o>` | $400 | $22 | 8s |
| Angel | `><(::o>` | $3,000 | $90 | 9s |
| Betta | `{{(~~~o>` | $50,000 | $300 | 10s |
| Puffer | `><( :: o)` | $1.2M | $1,100 | 10s |
| Stingray | `-~~<______o>` | $25M | $3,800 | 11s |
| Jellyfish | `(o.o)` | $500M | $13,000 | 14s |
| Shark | `` >=|||  o`-. `` | $12B | $50,000 | 12s |
| Algae eater | `=<(##)o` | $400 | $3 | 8s |
| Seahorse | `(o>=` | $300B | $180,000 | 12s |
| Octopus | `(o  o)` | $8T | $700,000 | 13s |
| Anglerfish | `><(  O \|vv` | $200T | $2.8M | 14s |

Each species unlocks once you buy the one before it. The algae eater is always in the shop while dirt is on.

**Sharks** don't eat pellets: a hungry shark chases the nearest guppy and eats it, and nearby guppies try to dart away. Named guppies are never eaten. A guppy keeps a shark full for about three minutes. With no guppies, a shark goes hungry and stops dropping coins when starving. The auto-feeder doesn't feed sharks, but the **Guppy hatchery** does: it hatches pale little guppy fry for them to hunt. Fry don't take up room in the tank and don't make coins.

**Stingrays** glide low over the sand, slowly flapping their wings. **Bettas** trail long rippling fins.

**Seahorses**, **octopuses** and **anglerfish** only come to tanks you've moved to (see [Pearls and New Tanks](#pearls-and-new-tanks)): the Seahorse after your 1st move, the Octopus after your 3rd and the Anglerfish after your 6th. Seahorses bob along upright, octopuses crawl over the sand slowly changing color, and the anglerfish's lure glows. All three eat krill.

**Jellyfish** don't swim: they pulse up in quick squeezes and sink slowly in between, drifting toward food rather than chasing it.

**Algae eaters** look over the glass for the thickest grime they can reach, then crawl slowly along the patch, scraping it off with their mouth. Mouth first, they reach right into the corners, the side walls and the waterline, and several algae eaters spread out over different patches. Grime is the only thing they eat: in a spotless tank they go hungry (with dirt turned off in settings, they never do).

</details>

## Food

| Food | Glyph | Eaten by | Price |
|---|---|---|---|
| Flakes | `*` | Guppy | Free |
| Pellets | `•` | Classic, Angel, Betta | Packs of 20, $30 each |
| Shrimp | `c` | Puffer, Stingray | Packs of 10, $500 each |
| Plankton | `°` | Jellyfish | Packs of 10, $8,000 each |
| Krill | `~` | Seahorse, Octopus, Anglerfish | Packs of 10, $150,000 each |

Prices grow with your coin multiplier (Minerals, Seaweed, Castle), so food stays a small share of what a fish earns between meals. Fish ignore food that isn't theirs. The first fish that needs a new food comes with a free pack.

- A click drops whatever the hungriest fish nearby eats. The food bar next to the info line (or `Q`) picks a food yourself.
- The auto-feeder drops each hungry fish's own food from your stock, also while the game is closed. When a food runs out, those fish go hungry and stop making coins (they don't die).
- You can store 100 of each food; the **Food hopper** upgrade raises that to 250, 500 and 1,000.
- The **Dawa** doesn't eat. When it's lonely (`...`), move the mouse back and forth over it to pat it: pats cheer it up and teach it like meals do. A lonely Dawa droops, its head curving down, and a neglected one sulks (`:(`) and stops making coins.
- **Happiness overload.** Keep patting a Dawa that's already fully happy: five hearts above it fill up over about 20 seconds of steady stroking (stop for 3 seconds and they empty). When they're full it bursts: a white flash, a ring of light, a shower of sparks, three fireworks and rainbow confetti over the whole tank. Then it's **super happy** for a minute: rainbow colors, a sparkly trail, little hops and hearts, and coins twice as often. After that it's back to normal, and it can't overload again for 5 minutes.
- **Algae eaters** eat only grime, **sharks** only guppies.
- **Treats**, priced at two minutes of your income: Gourmet treat (double XP for 10 minutes) and Golden flakes (coins x1.5 for 5 minutes).

<details>
<summary>Upgrades (13)</summary>

| Upgrade | Base cost | Max level | Effect |
|---|---:|---:|---|
| Snail `_@'` | $120 | 4 | Crawls the sand and collects coins for you |
| Auto-feeder | $200 | 5 | Drops food when fish get hungry, faster each level |
| Minerals | $300 | 10 | Multiplies coin value by x1.25 per level |
| Bigger tank | $150 | 8 | Adds room for 2 more fish per level |
| Guppy hatchery | $2B | 8 | Hatches guppy fry for your sharks, faster each level (shows up once you discover the Shark) |
| Coral reef | $1M | 60 | +10% coin value per level; keeps going long after the rest is maxed |
| Pearl diver | $100M | 40 | +10% pearls when you move to a new tank, per level |
| Seaweed `)(` | $50 | 8 | +5% coin value per plant |
| Castle `[~]` | $5,000 | 1 | +25% coin value |
| Big sponge | $150 | 3 | +20% reach, +10% scrubbing strength and +50% grime held per level |
| Food hopper | $500 | 3 | Stores more food: 100, 250, 500, 1,000 of each kind |
| Filter `[=]` | $250 | 3 | Grime builds up 12% slower per level |
| UV lamp | $25,000 | 1 | Grime builds up 20% slower |

Filter and UV lamp together slow grime by at most 50%. **Fish Medicine** is a consumable in the same shop, priced at about a third of your best fish.

</details>

## Pearls and New Tanks

Once a tank has earned $1B, you can **move to a new tank** (press `O`, or the Pearls tab in the shop). You start over with a guppy and a bit of money, and get **pearls**: the square root of what the tank earned, in billions (so $1B gives 1 pearl, $100B gives 10, $1T gives 31). The Pearl diver upgrade adds 10% per level. Your first move counts everything you earned before pearls existed.

New tanks also bring new fish: the Seahorse after your 1st move, the Octopus after your 3rd and the Anglerfish after your 6th.

Pearls buy perks that last in every tank from then on:

| Perk | Cost (pearls) | Effect |
|---|---|---|
| Lucky water | 2, 4, 6, ... | +25% coin value per level, no limit |
| Head start | 2, 5, 10, 20 | Start each tank with $515, $20K, $2M, then $200M |
| Quick learners | 3, 6, 9, 12 | Fish level up 25% faster per level |
| Old friends | 3, 6, 12, 24 | Bring one more named fish along per level |
| Roomy tank | 5, 10, 20, 40 | Room for 2 more fish per level |
| Old habits | 3, 6, 12 | New tanks start with a Snail and the Auto-feeder at this level |
| Pantry | 4 | Keep your food stock when you move |
| Keen eye | 4, 8, 16 | Rare colors are twice as likely per level |

You keep pearls, perks, stats and settings, plus one named fish (more with Old friends). Only small fish fit in the move: a named Guppy, Dawa, Classic or Angel, with its level. Everything else starts over: coins, the other fish, upgrades, food and grime. Your save is backed up before every move.

## Dirty Tanks

Grime slowly builds up on the glass: it starts at random spots, spreads like algae, and favours the sand, the sides and the waterline. From spotless to fully covered takes about 1.7 hours of play.

| Dirt | What happens |
|---|---|
| 0-30% | Up to -10% coins |
| 30-60% | Down to -30% coins; food that lands in grime is lost, snails skip buried coins |
| 60-85% | Down to -60% coins; fish get sick (`~`): slow, no XP, half the benefit from food; snails crawl at half speed |
| 85-100% | Down to -90% coins; sick fish drop a level every 2.5 minutes |
| Fully covered for 10 min | The weakest sick fish dies, then another every 3 minutes (never your last fish) |

**Cleaning.** Press `W` (or click `[ clean ]`), hold the left button and scrub. Slow, steady strokes clean best; fast ones mostly smear the grime ahead. The sponge fills up as it works and cleans worse: right-click to rinse it, or lift it out of the water for a moment. Old grime gets stubborn and takes more passes. Scrub the tank spotless for +25% coins for 3 minutes.

**Dead fish** float belly-up with a revive countdown (5 minutes, counted only while the game is open). Right-click one to revive it with Fish Medicine (the tank must be below 60%; it comes back one level lower) or flush it for a small refund. Too late and it turns to bones, which can only be flushed. Dead fish left in the tank make grime grow faster. Medicine also cures sick fish.

While the game is closed, grime only grows to 85% and nothing gets sick or dies. Don't want any of this? Turn off **Tank gets dirty** or **Fish can die from dirt** in settings.

## Desktop Widget

Press `Esc` (or click `[ = ]`) to configure fishy as a corner desktop companion:

1. Turn on **Borderless window** and **Always on top**.
2. Pick a **Widget size**: Tiny (`360x240`), Small (`460x300`), or Normal (`560x360`).
3. Click **Snap to left** or **Snap to right** to park the tank in a bottom corner above the taskbar, or drag the top bar to snap against any screen edge.

Optional settings for running all day:
- **Transparent background** (experimental) hides the outer frame so only the tank floats over your desktop.
- **Battery saver** drops the frame rate to `10` FPS while another window is focused.
- **Keep running when closed** minimizes to the system tray instead of quitting (hover the tray icon to see your balance, or right-click to quit).
- **Start with Windows** launches the tank automatically at login.

Looks:
- **Water light** (on by default) adds slow light rays from the surface, deeper water toward the sand and a shimmer on the sand. It costs well under a millisecond per frame.
- **Retro screen** (off by default) adds scanlines and a soft glow around bright characters, like an old monitor.
- **Day and night** follows your clock by default (**Clock**); pick **Day** or **Night** to keep it that way.
- **Seasons** follow your calendar (**North**); pick **South** if you live in the southern half of the world, or **Off**.
- **Visitors** (on by default) can be turned off for a calmer tank.

## Controls

### Mouse

| Action | Input |
|---|---|
| Drop food | Left-click water |
| Collect coins | Click or drag over `$` |
| Open fish card (name, stats, sell, cure, revive, flush) | Right-click or double-click a fish |
| Pat the Dawa | Move the mouse back and forth over it |
| Scrub the glass (clean mode) | Hold left and drag |
| Rinse the sponge (clean mode) | Right-click |
| Buy as many as you can afford | `Shift` + click any shop button |
| Move window | Drag top bar, or `Alt` + drag anywhere |
| Resize borderless window | Drag bottom-right corner grip |

### Keyboard

| Key | Action |
|---|---|
| `1` to `9`, `0` | Buy fish (hold `Shift` to buy max) |
| `F` | Feed every hungry fish |
| `W` | Clean mode on / off |
| `Q` | What a click drops: auto, or a food |
| `Space` | Collect all coins |
| `L` | Open fish list |
| `D` | Open the Fishdex |
| `Tab` | Next shop tab (Fish, Food, Upgrades, Pearls), or next settings tab while settings are open |
| `O` | Pearls and moving to a new tank |
| `S` | Toggle shop pop-up (compact layout) |
| `C` | Toggle compact / full layout |
| `P` | Pin or unpin always on top |
| `M` | Mute or unmute sound |
| `Ctrl+Z` | Undo the last fish sale |
| `F1` or `?` | Open help card |
| `Esc` | Open settings, or close the current overlay |

## Saves and Backups

The game saves every 30 seconds and immediately after purchases, upgrades, and sales. On Windows, files are stored in:

```text
%APPDATA%\Godot\app_userdata\fishy\
```

- `fishy_save.json` holds your tank, money, upgrades, and stats.
- `settings.cfg` is stored separately so resetting a save keeps your window layout and preferences.
- `backups/` stores automatic rolling backups (taken on launch if the last one is older than 10 minutes, every 15 minutes while running, and before an update, import, or reset; the last 10 are kept).

From **Settings > Save**, you can export a save file to move it to another PC, import a save or backup, open the backups folder, or reset your progress.

## Build from Source

You need **Godot 4.7** (the project uses the `GL Compatibility` renderer).

```powershell
git clone https://github.com/dapss/fishy.git
cd fishy
godot --path .
```

You can also open `project.godot` directly in the Godot editor and press `F5`.

To export a standalone Windows binary (uses the `Windows Desktop` preset in `export_presets.cfg`, outputting `build/fishy.exe` with the PCK embedded):

```powershell
godot --headless --export-release "Windows Desktop"
```

To build the installer, install [Inno Setup 6](https://jrsoftware.org/isinfo.php) and run it with the version from `project.godot` (outputs `build/fishy-setup-vX.Y.Z.exe`):

```powershell
ISCC.exe /DAppVersion=X.Y.Z installer\fishy.iss
```

When publishing a release, tag it `vX.Y.Z` (matching `application/config/version` in `project.godot`) and upload the installer, the zip, and the bare `fishy.exe`. The in-game updater downloads the asset named exactly `fishy.exe`.

<details>
<summary>Project structure</summary>

All UI, gameplay, and audio are built in GDScript with no external runtime dependencies:

```text
fishy/
├── project.godot             # Godot 4.7 project config (GL Compatibility, transparent window)
├── export_presets.cfg        # Windows x64 single-exe export preset
├── main.tscn                 # Root scene entry point
├── icon.svg                  # App and tray icon
├── installer/
│   ├── fishy.iss             # Inno Setup script (per-user installer)
│   └── README.txt            # Readme shipped with the installer and the zip
└── scripts/
    ├── main.gd               # Game loop, HUD, shop, pearls, window/widget modes, tray, saves & backups
    ├── tank.gd               # Character-grid ASCII simulation and renderer
    ├── data.gd               # Species sprites, color masks, upgrades, perks, tuning, formatting helpers
    ├── dirt.gd               # Grime grid: algae growth, sponge wiping, save format
    ├── changelog.gd          # Release notes for the "What's new" card
    ├── audio.gd              # Procedurally synthesized sound effects
    ├── settings.gd           # Preference defaults and config file persistence
    ├── updater.gd            # GitHub release check, download, and exe swap
    ├── water.gdshader        # Water light: rays, depth gradient, sand shimmer, night and dawn/dusk
    ├── retro.gdshader        # Retro screen: scanlines, glow, dark corners
    └── ui/                   # Cards and panels shown over the tank
        ├── settings_panel.gd # Settings overlay (tabs: Window, Look, Game, Save)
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
