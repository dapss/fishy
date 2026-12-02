# fishy guide

Everything about playing fishy. For downloading and installing, see the [README](../README.md).

- [How to Play](#how-to-play)
- [Food](#food)
- [Pearls and New Tanks](#pearls-and-new-tanks)
- [Fishdex and Rare Colors](#fishdex-and-rare-colors)
- [Visitors](#visitors)
- [Day and Night, Seasons](#day-and-night-seasons)
- [Dirty Tanks](#dirty-tanks)
- [Desktop Widget](#desktop-widget)
- [Controls](#controls)
- [Saves and Backups](#saves-and-backups)

## How to Play

Fish swim around the tank and drop `$` coins that sink to the sand. Click a coin, or drag across several, to collect them.

Over time, fish get hungry and show a `?` above them. Click anywhere in the water to drop food. Eating gives XP and levels a fish up (max level 5), increasing the value of every coin it drops. Starving fish (`!`) stop dropping coins until fed.

Each fish eats only its own food (see [Food](#food)).

Spend coins in the shop on new fish and upgrades. The shop has tabs for Fish, Food, Upgrades and Pearls (`Tab` switches); a tab's name turns green when it has something you can afford. In big windows the shop is a sidebar next to the tank; in medium ones it sits under the tank, and in small ones it pops up over the tank (`S`). Each item shows how many you own and what it earns. The **buy** button next to the tabs picks how many one click buys: 1, 10, or as many as you can afford. Right-click or double-click any fish to name it, check its stats, or sell it (you have 8 seconds to undo a sale with `Ctrl+Z`).

Keep the glass clean (see [Dirty Tanks](#dirty-tanks)).

Your tank keeps earning while the game is closed, up to 12 hours per session. Without a snail, 15% of offline coins are collected before they disappear; owning at least one snail raises that to 85%. Nobody pats an Axolotl while you're away, so it gets lonely but keeps making half its coins. Sharks eat what the Guppy hatchery hatches.

fishy is paced as an idle game: the first fish come within minutes, but the later ones take hours and then days to save up for, and each extra fish of a kind costs more than the last (15% more for the cheap ones, up to 27% more for sharks).

<details>
<summary>Fish species (13)</summary>

| Species | Sprite | Cost | Base coin | Interval |
|---|---|---:|---:|---:|
| Guppy | `><'>` | $10 | $1 | 5s |
| Axolotl | `~=={o.o}` | $75 | $5 | 7s |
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

- A click drops whatever the hungriest fish nearby eats. The food button under the tank (or `Q`) picks a food yourself.
- The auto-feeder drops each hungry fish's own food from your stock, also while the game is closed. When a food runs out, those fish go hungry and stop making coins (they don't die).
- You can store 100 of each food; the **Food hopper** upgrade raises that to 250, 500 and 1,000.
- The **Axolotl** doesn't eat. When it's lonely (`...`), move the mouse back and forth over it to pat it: pats cheer it up and teach it like meals do. A lonely Axolotl droops, its tail going limp, and a neglected one sulks (`:(`) and stops making coins.
- **Happiness overload.** Keep patting an Axolotl that's already fully happy: five hearts above it fill up over about 20 seconds of steady stroking (stop for 3 seconds and they empty). When they're full it bursts: a white flash, a ring of light, a shower of sparks, three fireworks and rainbow confetti over the whole tank. Then it's **super happy** for a minute: rainbow colors, a sparkly trail, little hops and hearts, and coins twice as often. After that it's back to normal, and it can't overload again for 5 minutes.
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
| Old friends | 3, 6, 12, 24 | One more slot in the travel bag per level |
| Roomy tank | 5, 10, 20, 40 | Room for 2 more fish per level |
| Old habits | 3, 6, 12 | New tanks start with a Snail and the Auto-feeder at this level |
| Pantry | 4 | Keep your food stock when you move |
| Keen eye | 4, 8, 16 | Rare colors are twice as likely per level |

You keep pearls, perks, stats and settings, plus named fish that fit in your travel bag, with their levels. The bag has 1 slot, plus 1 per Old friends level. Guppies, Axolotls, Classics, Angels and Algae eaters take 1 slot; the Puffer, Betta and Stingray take 2; the Shark, Jellyfish, Seahorse, Octopus and Anglerfish take 3. Only small fish open up the shop in the new tank, and a starter guppy is always waiting. Everything else starts over: coins, the other fish, upgrades, food and grime. Your save is backed up before every move.

## Fishdex and Rare Colors

Press `D` (or the **fishdex** button under the tank) to see every fish and color you've found, and the visitors you've caught.

Every fish you buy might be a rare color:

| Color | Chance | Coins | Note |
|---|---|---:|---|
| Albino | 1 in 40 | +25% | Pale, with pink eyes |
| Golden | 1 in 60 | +50% | Shimmers |
| Midnight | 1 in 30 | +50% | Only when bought at night; glows in the dark and earns 25% more at night |
| Rainbow | 1 in 400 | +100% | Slowly cycles through colors |

Each species has five entries (its normal color plus the four rare ones), 65 in all. **Every entry you find adds +0.5% coins forever**, in every tank: the Fishdex survives moving to a new tank, and only a full reset clears it. The **Keen eye** pearl perk makes rare colors twice as likely per level. Selling a rare fish takes a second click, and a named rare fish keeps its color when it moves with you.

## Visitors

Now and then (about every 7 to 15 minutes while the game is open) something rare crosses the tank. Click it before it leaves:

| Visitor | When | Gift |
|---|---|---|
| Golden fish | Any time | Coins worth about 3 minutes of income |
| Sea turtle | Any time | Turtle's blessing: +25% coins for 5 minutes |
| Message in a bottle | Any time | A note, plus a pack of food for each fish you own |
| Lanternfish | At night | Golden flakes: coins x1.5 for 3 minutes |
| Whale | Tanks you've moved to | A big pile of coins, about 15 minutes of income |

Gifts are sized from what your tank earns, so they're worth the click at any stage. Visitors don't come while the game is closed or minimized, and you can turn them off in **Settings > Game**.

## Day and Night, Seasons

The tank follows your computer's clock: warm light at dawn (5 to 7 am) and dusk (6 to 8 pm), and at night darker water with a single moonbeam. At night the **Guppy, Classic, Angel and Betta** doze near the bottom: they make coins and get hungry 40% slower (food or a hunting shark wakes them). The **Jellyfish, Octopus and Anglerfish** earn 25% more at night. Offline earnings ignore the time of day.

It also follows the calendar: snow drifting down in winter, petals in spring, brighter sun and more bubbles in summer, falling leaves in autumn, and a few holiday touches (New Year, Valentine's Day, Halloween, Christmas). Seasons are looks only.

Change both in **Settings > Look**: Day and night (**Clock**, **Day** or **Night**) and Seasons (**North**, **South** or **Off**).

## Dirty Tanks

Grime slowly builds up on the glass: it starts at random spots, spreads like algae, and favours the sand, the sides and the waterline. From spotless to fully covered takes about 1.7 hours of play.

| Dirt | What happens |
|---|---|
| 0-30% | Up to -10% coins |
| 30-60% | Down to -30% coins; food that lands in grime is lost, snails skip buried coins |
| 60-85% | Down to -60% coins; fish get sick (`~`): slow, no XP, half the benefit from food; snails crawl at half speed |
| 85-100% | Down to -90% coins; sick fish drop a level every 2.5 minutes |
| Fully covered for 10 min | The weakest sick fish dies, then another every 3 minutes (never your last fish) |

**Cleaning.** Press `W` (or click **clean** under the tank), hold the left button and scrub. Slow, steady strokes clean best; fast ones mostly smear the grime ahead. The sponge fills up as it works and cleans worse: right-click to rinse it, or lift it out of the water for a moment. Old grime gets stubborn and takes more passes. Scrub the tank spotless for +25% coins for 3 minutes.

**Dead fish** float belly-up with a revive countdown (5 minutes, counted only while the game is open). Right-click one to revive it with Fish Medicine (the tank must be below 60%; it comes back one level lower) or flush it for a small refund. Too late and it turns to bones, which can only be flushed. Dead fish left in the tank make grime grow faster. Medicine also cures sick fish.

While the game is closed, grime only grows to 85% and nothing gets sick or dies. Don't want any of this? Turn off **Tank gets dirty** or **Fish can die from dirt** in settings.

## Desktop Widget

Press `Esc` (or click the `≡` button) to configure fishy as a corner desktop companion:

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
- **Retro screen** (off by default) makes the tank look like an old TV: a slightly curved screen with rounded corners, scanlines and a soft glow around bright characters. **Strong** adds color fringing, phosphor stripes, grain, a slow rolling band and short afterglow trails behind moving things. Only the tank gets the effect; the rest of the window stays sharp.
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
| Pat the Axolotl | Move the mouse back and forth over it |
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
| `L` | Open fish list (or the **fish** button under the tank) |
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
