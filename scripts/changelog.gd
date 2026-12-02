# What changed in each version, newest first. Shown once after an update
# ("What's new") and any time from the help card. Keep lines short: they
# have to read well in a Tiny window too.
extends RefCounted

const ENTRIES := [
	{
		"version": "0.8.1",
		"notes": [
			"Any named fish can come along when you move, in a travel bag: big fish take 2 or 3 slots, and Old friends makes the bag bigger.",
			"Fish that come along get a free pack of their food. Only small fish open up the shop, and a starter guppy is always waiting.",
		],
	},
	{
		"version": "0.8.0",
		"notes": [
			"A new modern look: rounded cards and buttons, clearer text, and prices you can afford shown as green pills.",
			"A new icon: a tiny pixel tank, on the window, taskbar, tray and installer.",
			"fishy now starts on a dark screen instead of the Godot logo.",
		],
	},
	{
		"version": "0.7.1",
		"notes": [
			"Fixed: tips flashed one letter per line for a moment, and could hide behind open cards.",
			"Fixed: the goal bar could point at upgrades not in the shop yet.",
			"Fixed: Esc closes open cards before leaving cleaning mode, and no longer opens settings over the update card.",
			"Fixed: wrong prices on locked fish in x10 mode and on part-full food packs, and prices flickering while resizing.",
		],
	},
	{
		"version": "0.7.0",
		"notes": [
			"A new look: money and a goal bar up top, your tools under the tank, and in big windows the shop is a sidebar.",
			"Shop items show how many you own and what each earns. The buy button picks 1, 10 or as many as you can afford.",
			"Easier to read: brighter text, and prices you can afford are marked with >.",
			"Retro screen is now a curved old TV, in Light or Strong. Strong adds grain, a rolling band and afterglow trails.",
		],
	},
	{
		"version": "0.6.1",
		"notes": [
			"The $75 fish that loves pats is now the Axolotl, with a new look. Yours keep their levels and names.",
			"Fixed: algae eaters had a dark box behind them with water light on.",
		],
	},
	{
		"version": "0.6.0",
		"notes": [
			"Visitors: now and then a golden fish, a sea turtle, a message in a bottle, lanternfish at night or, in moved-to tanks, a whale swims by. Click it before it leaves for a gift.",
			"Day and night follow your clock. Day fish doze near the bottom at night; the Jellyfish, Octopus and Anglerfish earn more.",
			"Fishdex (D): any fish you buy might be a rare color (albino, golden, midnight or rainbow). Rare fish earn more, and every fish and color you find adds +0.5% coins forever.",
			"Seasons from your calendar: snow, petals, summer sun and falling leaves, plus a few holidays.",
			"Settings are sorted into tabs: Window, Look, Game and Save (Tab switches).",
			"New pearl perk, Keen eye: rare colors more likely. fishy also checks for updates every 5 hours while running.",
		],
	},
	{
		"version": "0.5.2",
		"notes": [
			"Light in the water: slow rays from the surface, deeper water toward the sand and a shimmer on the sand. Turn it off in settings (Water light).",
			"New in settings: Retro screen, with scanlines and a soft glow like an old monitor. Off by default.",
			"The update message shows only what changed.",
		],
	},
	{
		"version": "0.5.1",
		"notes": [
			"Fixed: a shop tab could open scrolled down and look empty. Every tab now opens at the top.",
			"Maxed upgrades stay listed on the \"Maxed\" line instead of disappearing.",
		],
	},
	{
		"version": "0.5.0",
		"notes": [
			"A longer game: fishy is paced like an idle game now. The first fish still come quickly, but the later ones take hours, then days, to save up for. Each extra fish of a kind costs a bit more than the last.",
			"Two new fish: the Betta, with long rippling fins, and the Stingray, which glides low over the sand.",
			"The Shark is the top fish now, after the Jellyfish. One guppy keeps a shark full for longer.",
			"New upgrade, Guppy hatchery: hatches little guppy fry for your sharks to hunt, even while the game is closed.",
			"While you're away, an Axolotl gets lonely but keeps making half its coins instead of stopping.",
			"Keys 1-9 and 0 buy fish.",
			"Pearls: once a tank has earned $1B, move to a new tank (O) for pearls, and spend them on perks that last forever. A named small fish can come along.",
			"New upgrades: Coral reef (+10% coins per level, keeps going) and Pearl diver (more pearls when you move).",
			"A tidier shop: tabs for Fish, Food, Upgrades and Pearls (Tab switches), upgrades in groups, maxed ones out of the way, and a dot on any tab with something you can afford.",
			"Three fish only for tanks you've moved to: the Seahorse (1st move), the Octopus (3rd) and the Anglerfish (6th), with a new food, krill.",
		],
	},
	{
		"version": "0.4.3",
		"notes": [
			"Happiness overload takes much longer now (about 20 seconds of patting a happy Axolotl), with hearts above it that fill up as you go. After a minute of super happy, it rests for 5 minutes.",
			"And it's a much bigger party: a flash, a ring of light, fireworks, rainbow confetti over the whole tank, and a sparkly rainbow trail while it's super happy.",
			"Patting reaches an Axolotl even when another fish swims in front of it.",
		],
	},
	{
		"version": "0.4.2",
		"notes": [
			"Fixed: patting a fully happy Axolotl into a happiness overload now works.",
			"Algae eaters are smarter: they head for the thickest grime nearby, graze with their mouth so they reach the edges of the glass too, and several of them spread out over different patches.",
		],
	},
	{
		"version": "0.4.1",
		"notes": [
			"A lonely Axolotl droops, more the lonelier it gets. A pat perks it up.",
			"Happiness overload: keep patting a fully happy Axolotl and it bursts with joy. Super happy Axolotls drop coins twice as often for a minute.",
			"Algae eaters graze properly: they crawl along a patch of grime eating it, instead of swimming past it and starving. With dirt turned off they never go hungry.",
		],
	},
	{
		"version": "0.4.0",
		"notes": [
			"Food! Each fish eats only its own: flakes are free, pellets, shrimp and plankton come from the shop. The auto-feeder uses your stock, even while you're away.",
			"The Axolotl doesn't eat anymore: pat it (move the mouse back and forth over it) when it's lonely.",
			"Treats: Gourmet (double XP) and Golden flakes (x1.5 coins). New upgrade: Food hopper stores more food.",
			"New fish: the Jellyfish, after the Shark. It pulses up and drifts down instead of swimming.",
			"Algae eaters are fish now (key 8): they eat only grime, grazing it off the glass. Your old ones moved in.",
			"Sharks don't eat pellets anymore: they hunt guppies. Name a guppy to keep it safe.",
			"New upgrade: Big sponge. Wider strokes, scrubs harder, needs rinsing less often.",
			"Dirty tanks no longer slow the game down.",
			"The sponge outline keeps up with the mouse.",
		],
	},
	{
		"version": "0.3.0",
		"notes": [
			"Dirty tanks! Grime slowly builds up on the glass.",
			"Press W (or [ clean ]) and scrub with the left button held. Slow strokes clean best; right-click rinses the sponge.",
			"Dirty water earns less, makes fish sick ( ~ ) and costs them levels. Left fully covered, fish start to die.",
			"Fish Medicine (shop) revives a dead fish within 5 minutes, or cures a sick one. Or flush it.",
			"New upgrades: Algae eater, Filter and UV lamp slow the grime down.",
			"Scrub the tank spotless for +25% coins for 3 minutes.",
			"Smaller, tidier shop in small windows.",
			"Don't want grime? Turn it (or fish deaths) off in settings.",
		],
	},
	{
		"version": "0.2.0",
		"notes": [
			"fishy updates itself: it tells you when a new version is out and asks first.",
			"Installer with a Start menu entry.",
			"Fish list (L), Shift-click to buy as many as you can afford, F feeds every hungry fish.",
			"Start with Windows, save backups, export / import, and a stats screen.",
		],
	},
]


# "0.10.0" > "0.9.3": compare number by number.
static func newer(a: String, b: String) -> bool:
	var pa := a.split(".")
	var pb := b.split(".")
	for i in maxi(pa.size(), pb.size()):
		var x := pa[i].to_int() if i < pa.size() else 0
		var y := pb[i].to_int() if i < pb.size() else 0
		if x != y:
			return x > y
	return false


# Notes for every version after `since` (all of them if since is "").
static func text_since(since: String, limit := 3) -> String:
	var parts := []
	for e in ENTRIES:
		if since != "" and not newer(e.version, since):
			break
		var lines := ["v%s" % e.version]
		for n in e.notes:
			lines.append("- " + n)
		parts.append("\n".join(lines))
		if parts.size() >= limit:
			break
	return "\n\n".join(parts)
