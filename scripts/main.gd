# Root of the game: money, shop, upgrades, save/load, window + UI.
extends Control

const Data = preload("res://scripts/data.gd")
const TankScript = preload("res://scripts/tank.gd")
const Settings = preload("res://scripts/settings.gd")
const SettingsPanel = preload("res://scripts/ui/settings_panel.gd")
const ResizeGrip = preload("res://scripts/ui/resize_grip.gd")
const Audio = preload("res://scripts/audio.gd")
const FishCard = preload("res://scripts/ui/fish_card.gd")
const InfoCard = preload("res://scripts/ui/info_card.gd")
const HelpCard = preload("res://scripts/ui/help_card.gd")
const FishList = preload("res://scripts/ui/fish_list.gd")
const PearlCard = preload("res://scripts/ui/pearl_card.gd")
const FishdexCard = preload("res://scripts/ui/fishdex_card.gd")
const Updater = preload("res://scripts/updater.gd")
const UpdateCard = preload("res://scripts/ui/update_card.gd")
const Changelog = preload("res://scripts/changelog.gd")
const BACKUP_DIR := "user://backups"
const BACKUP_KEEP := 10
const BACKUP_EVERY := 900.0        # seconds between automatic backups
const RUN_KEY := "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"
const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
const SAVE_PATH := "user://fishy_save.json"
const AUTOSAVE_SECONDS := 30.0
const WIDGET_SIZES := {
	"tiny": Vector2i(360, 240),
	"small": Vector2i(460, 300),
	"normal": Vector2i(560, 360),
}
const MIN_WINDOW := Vector2i(360, 240)
# In "auto" layout the window switches to compact below this size (x UI scale).
const COMPACT_BELOW := Vector2(720, 470)
const ECO_FPS := 10
const HIDDEN_FPS := 5
const DRAG_FPS := 60
# Dragging the window within this many pixels of a screen edge snaps it flush.
const SNAP_PX := 24
const UNDO_SECONDS := 8.0
# First-time tips, checked in this order; each is shown once per save.
var _typed := ""   # the last few keys typed, for the secret code
var _list_key_ms := -100000   # when L last opened the fish list

const TIP_ORDER := ["coin", "food", "buy", "snail", "name", "settings", "dirt", "shark", "axolotl"]
const MAX_MEDICINE := 99

var money := Data.START_MONEY
var lifetime := 0.0
var unlocked := 1                 # how far along Data.CHAIN the shop shows
# Prestige: moving to a new tank trades this run for pearls; perks last forever.
var pearls := 0
var perks := {}
var moves := 0
var run_earned := 0.0             # coins earned in this tank (pearls come from this)
var pearl_card
var pearl_button: Button
var upgrades := {}
var tips_seen := {}
var stats := {}
var medicine := 0                 # Fish Medicine in stock
var food_seen := {}               # paid foods the player has needed so far (they show in the shop)
var food_button: Button           # what a click drops, plus the food in stock
var food_label: Label
var food_flow: GridContainer
var food_buttons := {}            # paid food kind -> Button
var treat_buttons := {}           # "gourmet" / "golden" -> Button
var _save_predates_dirt := false         # true when the save predates dirty tanks
var _save_predates_food := false         # true when the save predates bought food

var settings := Settings.new()
var audio
var font: SystemFont                # monospace: the tank and other ASCII art
var ui_font: SystemFont             # everything else
var ui_bold: SystemFont
var tank
var bg: ColorRect
var top_bar: PanelContainer
var title_label: Label
var money_label: Label
var stats_label: Label
var goal_label: Label
var top_row: HBoxContainer
var outer_margin: MarginContainer
var settings_button: Button
var shop_scroll: ScrollContainer   # holds the shop inside the compact pop-up
var _compact_btn := {}              # tighter button styles for the compact top bar
var info_label: Label
var undo_button: Button
var clean_button: Button
var medicine_button: Button
var _dirt_stage := 0              # last warned dirt stage (0 ok, 1 dirty, 2 sick, 3 filthy)
var pin_button: Button
var shop_button: Button
var min_button: Button
var close_button: Button
var main_vb: VBoxContainer
var shop_box: VBoxContainer      # fish + upgrade buttons; lives in main_vb or shop_popup
var shop_popup: PanelContainer
var settings_panel
var fish_card
var info_card
var help_card
var updater
var update_card
var _manual_update_check := false
# While the game runs, it looks for a new version again every few hours.
const UPDATE_EVERY := 5 * 3600            # seconds
var _next_update_check := 0.0            # unix time of the next check
var _periodic_update_check := false      # the running check is one of those
var _found_version := ""                 # the version the update card is showing
var _later_version := ""                 # "Later" was clicked for this version
var auto_check_in_debug := false         # tests: let the timed check run from the editor too
var _card_queue: Array = []       # info cards waiting for the one on screen to close
var help_button: Button
var fish_list
var fish_list_button: Button
var fishdex_button: Button
var fishdex_card
# The Fishdex: species index (as text) -> rare colors found ("" = normal).
# Kept forever, through moves; only a reset clears it.
var dex := {}
var visitors_seen: Array = []
var _sell_armed = null            # a rare fish: the first Sell click only asks
var _sell_armed_time := 0.0
var fish_section_label: Label
# Shop tabs: one section of the shop shows at a time.
const SHOP_TABS := ["fish", "food", "upgrades", "pearls"]
const TAB_NAMES := {"fish": "Fish", "food": "Food", "upgrades": "Upgrades", "pearls": "Pearls"}
const UPGRADE_GROUPS := [
	["Income", ["minerals", "weed", "castle", "reef"]],
	["Care", ["snail", "feeder", "hopper", "hatchery"]],
	["Tank", ["tank", "sponge", "filter", "uv"]],
]
var shop_tab := "fish"
var tab_buttons := {}
var shop_sections := {}
var upgrade_groups: Array = []    # [label, flow] per group
var maxed_label: Label
var tank_full_label: Label
var pearl_info_label: Label
var shop_full_scroll: ScrollContainer   # holds the shop in the full layout (height capped)
var _tab_on: StyleBoxFlat
var _shop_h := -1.0               # shop height last fitted (refit when it changes)
var _tab_on_tight: StyleBoxFlat
var tip_box: PanelContainer
var tip_label: Label
var tray: StatusIndicator
var tray_menu: PopupMenu
var grip: Control
var fish_buttons: Array = []
var upgrade_buttons := {}
var compact := false
var wide := false                 # big window: the shop is a sidebar next to the tank
# How many one click buys: 1, 10, or 0 = as many as you can afford.
var buy_mode := 1
var buy_mode_button: Button
var tab_row: HFlowContainer
var shop_head: HBoxContainer       # under the tabs: a hint and the buy amount
var rate_label: Label
var money_row: HBoxContainer
var goal_row: HBoxContainer
var goal_bar: ProgressBar
var goal_left_label: Label
var goal_line: ProgressBar        # tiny windows: just a thin bar under the top bar
var body: HBoxContainer
var left_vb: VBoxContainer
var dock_bar: PanelContainer
var side_panel: PanelContainer
var side_scroll: ScrollContainer
# Shop rows: price Button -> {row, icon, name, sub, icon_w}
var row_parts := {}
var shop_grids: Array = []
var _row_style: StyleBoxFlat
var _row_hover: StyleBoxFlat
const GOAL_TIP := "The cheapest thing in the shop you can't afford yet."
# The shop is a sidebar from this window size (x UI scale).
const WIDE_FROM := Vector2(900, 470)
const UPGRADE_ICONS := {
	"snail": "_@'", "feeder": "[v]", "minerals": "<>", "tank": "[_]", "weed": ")(",
	"castle": "[~]", "sponge": "###", "hopper": "[:]", "hatchery": "o.o", "reef": "^^^",
	"diver": "(o)", "filter": "[=]", "uv": "-*-",
}

var _msg := ""
var _msg_time := 0.0
var _refresh_t := 0.0
var _save_t := 0.0
var _play_time := 0.0
var _focused := true
var _dragging := false
var _drag_grab := Vector2i.ZERO   # mouse position relative to the window's outer corner
var _undo := {}
var _undo_time := 0.0
var _tip_time := 0.0
var _tip_cooldown := 3.0
var _prev_volume := 60
var _backup_t := 0.0
var _pill_btn := {}                 # price buttons in shop rows
var _afford_pill := {}              # the same, when you can afford it
var _tabs := {}                     # "on" / "buy" / "off" tab pills
var _ghost := {}                    # flat window buttons in the top bar
var _ghost_close := {}
var _icon_tile: StyleBoxFlat
var _floating_labels: Array = []   # labels that need a backing when transparent
var _section_labels: Array = []
var _label_backing: StyleBoxFlat


func _ready() -> void:
	get_tree().set_auto_accept_quit(false)   # closing may hide to the tray instead
	for k in Data.UPGRADES:
		upgrades[k] = 0
	for k in Data.PERK_ORDER:
		perks[k] = 0
	settings.load_file()
	settings.values.autostart = _autostart_enabled()
	stats = _default_stats()
	font = SystemFont.new()
	font.font_names = PackedStringArray(["Cascadia Mono", "Consolas", "Lucida Console", "Courier New", "monospace"])
	ui_font = SystemFont.new()
	ui_font.font_names = PackedStringArray(["Segoe UI", "Inter", "Arial", "sans-serif"])
	ui_bold = ui_font.duplicate()
	ui_bold.font_weight = 600
	theme = _build_theme()
	audio = Audio.new()
	add_child(audio)
	_build_ui()
	_build_tray()
	_set_food_cursor()
	# Borderless first: Windows keeps the outer size when the frame is
	# removed, so sizing before that would make the inside grow.
	resized.connect(_update_layout)
	_apply_settings()
	_restore_window()
	_update_layout.call_deferred()
	var returning := _load_game()
	if not returning:
		_apply_upgrades()
		tank.add_fish(0, 0, 0, 0.3)
		_say("Welcome! Click the water to feed your fish. Esc for settings.")
	_backup_save("start")
	_refresh()
	updater.cleanup()
	_refresh_autostart_path()
	_check_whats_new(returning)
	if settings.values.update_check and OS.has_feature("template"):
		get_tree().create_timer(4.0 if not OS.is_debug_build() else 1.0).timeout.connect(func(): _check_for_update(false))
	_next_update_check = Time.get_unix_time_from_system() + UPDATE_EVERY


func _process(dt: float) -> void:
	_timed_update_check()
	_play_time += dt
	stats.play_seconds += dt
	stats.best_money = maxf(stats.best_money, money)
	_backup_t += dt
	if _backup_t >= BACKUP_EVERY:
		_backup_t = 0.0
		_save_game()
		_backup_save("auto")
	_msg_time -= dt
	_undo_time -= dt
	_sell_armed_time -= dt
	_tip_cooldown -= dt
	if tip_box.visible:
		_tip_time -= dt
		if _tip_time <= 0.0:
			_hide_tip()
	_refresh_t -= dt
	if _refresh_t <= 0.0:
		_refresh_t = 0.2
		_check_dirt_stage()
		_refresh()
		_check_tips()
	_save_t += dt
	if _dragging:
		_drag_step()
	if _save_t >= AUTOSAVE_SECONDS:
		_save_t = 0.0
		_save_game()
		_store_window()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_CLOSE_REQUEST:
			_save_game()
			_store_window()
			if settings.values.tray:
				_hide_to_tray()
			else:
				get_tree().quit()
		NOTIFICATION_APPLICATION_PAUSED:
			_save_game()
			_store_window()
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			_focused = false
			_apply_fps()
		NOTIFICATION_APPLICATION_FOCUS_IN:
			_focused = true
			_apply_fps()


func _exit_tree() -> void:
	# Release the custom cursor texture before the renderer shuts down.
	Input.set_custom_mouse_cursor(null, Input.CURSOR_CROSS)
	Input.set_custom_mouse_cursor(null, Input.CURSOR_CAN_DROP)


func _input(event: InputEvent) -> void:
	if _dragging and event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_end_drag()
	# Alt + drag anywhere moves the window (handy in compact/borderless mode).
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.alt_pressed:
		_begin_drag()
		get_viewport().set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.unicode > 32 and event.unicode < 127 and not event.ctrl_pressed:
		_typed = (_typed + char(event.unicode).to_lower()).right(24)
		if Data.typed_secret(_typed):
			_typed = ""
			# The code's "l" opened the fish list a moment ago: close it again.
			if fish_list.visible and Time.get_ticks_msec() - _list_key_ms < 5000:
				fish_list.hide()
			_unlock_secret()
			get_viewport().set_input_as_handled()
			return
	var k: int = event.keycode
	var handled := true
	if k == KEY_ESCAPE:
		if help_card.visible:
			help_card.hide()
		elif fish_list.visible:
			fish_list.hide()
		elif pearl_card.visible:
			pearl_card.hide()
		elif fishdex_card.visible:
			fishdex_card.hide()
		elif fish_card.visible:
			fish_card.close()
		elif info_card.visible:
			info_card.hide()
		elif update_card.visible:
			update_card.dismiss()
		elif settings_panel.visible:
			_toggle_settings()
		elif tank.clean_mode:
			_toggle_clean()
		elif shop_popup.visible:
			shop_popup.visible = false
		else:
			_toggle_settings()
	elif k == KEY_F1 or event.unicode == 63:      # F1 or "?"
		_toggle_help()
	elif k == KEY_TAB and settings_panel.visible:
		settings_panel.next_tab()
	elif settings_panel.visible or fish_card.visible or info_card.visible or help_card.visible or fish_list.visible or update_card.visible or pearl_card.visible or fishdex_card.visible:
		handled = false
	elif k == KEY_Z and event.ctrl_pressed:
		_undo_sell()
	elif k == KEY_S and compact:
		_toggle_shop()
	elif k >= KEY_1 and k <= KEY_9 and k - KEY_1 < Data.KEY_ORDER.size():
		_buy_fish(Data.KEY_ORDER[k - KEY_1])
	elif k == KEY_0 and Data.KEY_ORDER.size() >= 10:
		_buy_fish(Data.KEY_ORDER[9])
	elif k == KEY_F:
		_feed_key()
	elif k == KEY_W:
		_toggle_clean()
	elif k == KEY_Q:
		_cycle_food()
	elif k == KEY_SPACE:
		if tank.collect_all() == 0:
			_say("No coins to collect right now.")
	elif k == KEY_M:
		_toggle_mute()
	elif k == KEY_L:
		_toggle_fish_list()
		_list_key_ms = Time.get_ticks_msec() if fish_list.visible else -100000
	elif k == KEY_D:
		_toggle_fishdex()
	elif k == KEY_O:
		_toggle_pearls()
	elif k == KEY_TAB:
		_next_shop_tab()
	elif k == KEY_P:
		_set_setting("on_top", not settings.values.on_top)
		_say("Pinned on top." if settings.values.on_top else "Unpinned.")
	elif k == KEY_C:
		_set_setting("layout", "full" if compact else "compact")
	else:
		handled = false
	if handled:
		get_viewport().set_input_as_handled()


# F drops a pellet above every hungry fish. If nobody is hungry, it drops
# one at the mouse (or somewhere at the top) like a click would.
func _feed_key() -> void:
	var fed := 0
	var tried := 0
	for f in tank.fishes:
		var k: String = tank.drop_food_of(f)
		if f.hunger > 0.35 and fed < 12 and not f.dead and k != "":
			tried += 1
			if tank.drop_food(Vector2(f.pos.x + f.w * 0.5, maxf(2.0, f.pos.y - 1.0)), k):
				fed += 1
	if tried == 0:
		var p: Vector2 = tank.mouse_cell - Vector2(0.5, 0.5) if tank.mouse_in_tank() \
			else Vector2(randf_range(2.0, tank.cols - 3.0), 2.0)
		if tank.drop_food(p, tank.food_for_click(p)):
			fed = 1
	elif fed > 0:
		_say("Fed %d hungry fish." % fed if fed > 1 else "Fed a hungry fish.")
	stats.food += fed
	if fed > 0:
		audio.play("food")


# ---------------------------------------------------------------- food

func food_cap() -> int:
	return int(Data.FOOD_CAP[mini(int(upgrades.hopper), Data.FOOD_CAP.size() - 1)])


# Per piece; grows with your coin multiplier so it stays a fair share of income.
func food_price(kind: String) -> float:
	return maxf(1.0, floor(float(Data.FOODS[kind].price) * coin_mult()))


func treat_price() -> float:
	return maxf(200.0, floor(tank.estimate_rate() * Data.TREAT_PRICE_SECONDS))


func _eaters_of(kind: String) -> String:
	var names := []
	for i in Data.SPECIES.size():
		if Data.food_of(i) == kind:
			names.append(Data.SPECIES[i].name)
	return " and ".join(names)


func _buy_food(kind: String) -> void:
	var fd: Dictionary = Data.FOODS[kind]
	var many := Input.is_key_pressed(KEY_SHIFT)
	var got := 0
	while true:
		var n := mini(int(fd.pack), food_cap() - int(tank.food_stock.get(kind, 0)))
		if n <= 0:
			if got == 0:
				_say("No room for more %s. A Food hopper stores more." % String(fd.name).to_lower())
			break
		var cost := food_price(kind) * n
		if money < cost:
			break
		money -= cost
		tank.food_stock[kind] = int(tank.food_stock.get(kind, 0)) + n
		got += n
		if not many:
			break
	if got == 0:
		return
	audio.play("buy")
	_say("Bought %d %s. %d in stock." % [got, String(fd.name).to_lower(), tank.food_stock[kind]])
	_save_game()
	_refresh()


func _buy_treat(kind: String) -> void:
	var cost := treat_price()
	if money < cost:
		return
	money -= cost
	if kind == "gourmet":
		tank.gourmet_time = minf(tank.gourmet_time + Data.GOURMET_TIME, Data.GOURMET_TIME * 3.0)
		_say("Gourmet treat! Double XP from food and pats for %s." % Data.fmt_time(tank.gourmet_time))
	else:
		tank.golden_time = minf(tank.golden_time + Data.GOLDEN_TIME, Data.GOLDEN_TIME * 3.0)
		_say("Golden flakes! Coins are worth x%s for %s." % [str(Data.GOLDEN_BONUS), Data.fmt_time(tank.golden_time)])
	audio.play("sparkle")
	_save_game()
	_refresh()


# The first fish that needs a new food comes with a free pack of it.
func _introduce_food(species: int) -> void:
	var k := Data.food_of(species)
	if not Data.PAID_FOODS.has(k) or food_seen.has(k):
		return
	food_seen[k] = true
	tank.food_stock[k] = int(tank.food_stock.get(k, 0)) + int(Data.FOODS[k].pack)
	_say("%s eats only %s %s. Here's a free pack of %d; more in the shop." % [
		Data.SPECIES[species].name, String(Data.FOODS[k].name).to_lower(), Data.FOODS[k].glyph, int(Data.FOODS[k].pack)])


func _food_choices() -> Array:
	var c := ["auto", "flakes"]
	for k in Data.PAID_FOODS:
		if food_seen.has(k):
			c.append(k)
	return c


func _cycle_food() -> void:
	var c := _food_choices()
	if c.size() <= 2 and tank.food_choice == "auto":
		_say("Only flakes so far. Other fish need their own food.")
		return
	tank.food_choice = c[(c.find(tank.food_choice) + 1) % c.size()]
	if tank.food_choice == "auto":
		_say("Clicks drop whatever the hungriest fish nearby eats.")
	else:
		_say("Clicks drop %s." % String(Data.FOODS[tank.food_choice].name).to_lower())
	_refresh()


func _on_food_out(kind: String) -> void:
	_say("Out of %s! Buy more in the shop%s." % [String(Data.FOODS[kind].name).to_lower(), " (S)" if compact else ""])
	audio.play("warn", 0.5)


func _toggle_mute() -> void:
	if int(settings.values.volume) > 0:
		_prev_volume = int(settings.values.volume)
		_set_setting("volume", 0)
		_say("Sound off (M to turn it back on).")
	else:
		_set_setting("volume", max(10, _prev_volume))
		_say("Sound on.")


# ---------------------------------------------------------------- economy

func capacity() -> int:
	return 6 + 2 * int(upgrades.tank) + 2 * int(perks.get("room", 0))


func coin_mult(ups := upgrades) -> float:
	return pow(1.25, ups.minerals) * (1.0 + 0.05 * ups.weed + 0.25 * ups.castle) \
		* (1.0 + 0.1 * ups.reef) * (1.0 + 0.25 * int(perks.get("lucky", 0))) \
		* (1.0 + Data.DEX_BONUS * dex_count())


func owned(species: int) -> int:
	var n := 0
	for f in tank.fishes:
		if f.species == species and not f.dead and not f.fry:
			n += 1
	return n


func fish_cost(species: int) -> float:
	return floor(float(Data.SPECIES[species].cost) * pow(Data.cost_growth(species), owned(species)))


func sell_value(f) -> float:
	return floor(float(Data.SPECIES[f.species].cost) * 0.4 * (1.0 + 0.5 * f.level) * Data.variant_bonus(f.variant))


func fish_title(f) -> String:
	var species: String = Data.SPECIES[f.species].name
	if Data.VARIANTS.has(f.variant):
		species = "%s %s" % [Data.VARIANTS[f.variant].name, species]
	return species if f.nickname == "" else "%s the %s" % [f.nickname, species]


# ---------------------------------------------------------------- fishdex

func dex_count() -> int:
	var n := 0
	for k in dex:
		n += (dex[k] as Array).size()
	return n


func dex_total() -> int:
	var n := 0
	for i in Data.SPECIES.size():
		if _species_known(i):
			n += 1
	return n * Data.VARIANT_ORDER.size()


# A secret fish counts (shop, Fishdex) once unlocked or once you have one.
func _species_known(i: int) -> bool:
	return not Data.SPECIES[i].get("secret", false) or settings.values.secret or dex.has(str(i))


func _key_text(i: int) -> String:
	var k := Data.KEY_ORDER.find(i)
	return "" if k < 0 else "  (key %d)" % ((k + 1) % 10)


func _unlock_secret() -> void:
	# The code's "l" opened the fish list a moment ago: close it again.
	if fish_list.visible and Time.get_ticks_msec() - _list_key_ms < 5000:
		fish_list.hide()
	var sp: Dictionary = Data.SPECIES[Data.SECRET_FISH]
	if settings.values.secret:
		_say("The %s is already in your shop." % sp.name)
		return
	_set_setting("secret", true)
	_say("Psst. A secret fish is in the shop now: the %s %s" % [sp.name, sp.icon])
	tank.sparkle_at(Vector2(tank.cols * 0.5, tank.rows * 0.5), sp.color)
	_set_shop_tab("fish")


# Records a find. True if it's new (and then the coin bonus goes up).
func _dex_add(species: int, variant: String) -> bool:
	var k := str(species)
	if not dex.has(k):
		dex[k] = []
	if (dex[k] as Array).has(variant):
		return false
	dex[k].append(variant)
	tank.coin_mult = coin_mult()
	return true


func _toggle_fishdex() -> void:
	settings_panel.visible = false
	shop_popup.visible = false
	fishdex_card.toggle()
	if fishdex_card.visible:
		_refresh_fishdex()


func _refresh_fishdex() -> void:
	var rows := []
	for i in Data.SHOP_ORDER:
		if not _species_known(i):
			continue
		var sp: Dictionary = Data.SPECIES[i]
		var found: Array = dex.get(str(i), [])
		var slots := []
		for v in Data.VARIANT_ORDER:
			var vd: Dictionary = Data.VARIANTS.get(v, {})
			var vname: String = vd.get("name", "Normal")
			var tip := "%s %s" % [vname, sp.name] if found.has(v) else "%s: not found yet" % vname
			if not vd.is_empty():
				tip += "\n%s, +%d%% coins%s" % [_odds_text(v), int(round((float(vd.bonus) - 1.0) * 100.0)),
					", only bought at night" if vd.get("night", false) else ""]
			slots.append({"found": found.has(v), "color": sp.color if v == "" else vd.color, "tip": tip})
		rows.append({"icon": sp.icon, "name": sp.name, "color": sp.color, "known": not found.is_empty(), "slots": slots})
	var vis := []
	for k in Data.VISITORS:
		vis.append({"name": String(Data.VISITORS[k].name).to_lower(), "found": visitors_seen.has(k)})
	var n := dex_count()
	fishdex_card.update({
		"title": "Fishdex",
		"summary": "%d of %d found: +%s%% coins, forever." % [n, dex_total(), str(snappedf(n * Data.DEX_BONUS * 100.0, 0.1))],
		"legend": "Dots: normal, albino, golden, midnight, rainbow. Every fish you buy might be a rare color; midnight ones only at night. Each find adds +0.5% coins.",
		"compact": size.x < 460.0,
		"species": rows,
		"visitors": vis,
	})


func _odds_text(v: String) -> String:
	var c := float(Data.VARIANTS[v].chance) * pow(2.0, int(perks.get("keen", 0)))
	return "1 in %d" % int(round(1.0 / minf(0.25, c)))


func _apply_upgrades() -> void:
	tank.coin_mult = coin_mult()
	tank.feeder_level = upgrades.feeder
	tank.has_castle = upgrades.castle > 0
	tank.set_snails(upgrades.snail)
	tank.set_weeds(2 + upgrades.weed)
	tank.dirt_rate_mult = 1.0 - Data.dirt_slowdown(upgrades)
	tank.sponge_level = upgrades.sponge
	tank.hatchery_level = upgrades.hatchery
	tank.learn_level = int(perks.get("learn", 0))


# Hold Shift to buy as many as you can afford (and have room for).
func _buy_fish(i: int) -> void:
	if i < 0 or i >= Data.SPECIES.size():
		return
	var pos := Data.CHAIN.find(i)
	var chain := pos >= 0
	if (chain and pos > unlocked) or not _species_known(i):
		return
	if Data.SPECIES[i].get("cleaner", false) and not settings.values.dirt:
		return
	if moves < Data.needs_moves(i):
		_say("The %s only comes to tanks you've moved to %d times (O)." % [Data.SPECIES[i].name, Data.needs_moves(i)])
		return
	if tank.room_used() >= capacity():
		_say("The tank is full! Buy a bigger tank or sell a fish.")
		return
	var plan := _fish_bulk(i, Input.is_key_pressed(KEY_SHIFT))
	if plan[0] == 0 or money < plan[1]:
		return
	var n := 0
	var rares := []
	var new_finds := []
	while n < plan[0]:
		var cost := fish_cost(i)
		if money < cost or tank.room_used() >= capacity():
			break
		money -= cost
		var nf = tank.add_fish(i, 0, 0, 0.3, true)
		nf.variant = Data.roll_variant(tank.night > 0.6, int(perks.get("keen", 0)))
		if _dex_add(i, nf.variant):
			new_finds.append(nf)
		if nf.variant != "":
			rares.append(nf)
		n += 1
	if n == 0:
		return
	if chain:
		unlocked = max(unlocked, min(pos + 1, Data.CHAIN.size() - 1))
	stats.fish_bought += n
	audio.play("buy")
	var sp: Dictionary = Data.SPECIES[i]
	if n == 1:
		_say("A new %s %s splashes in!" % [sp.name, sp.icon])
	else:
		_say("%d new %s %s splash in!" % [n, sp.name, sp.icon])
	if not rares.is_empty():
		var r = rares.back()
		var vd: Dictionary = Data.VARIANTS[r.variant]
		tank.sparkle_at(r.pos + Vector2(r.w, r.h) * 0.5, vd.color)
		_say("A %s %s!%s" % [String(vd.name).to_lower(), sp.name,
			" New in your Fishdex (+0.5% coins)." if new_finds.has(r) else ""])
	elif not new_finds.is_empty():
		_say("A new %s %s splashes in! New in your Fishdex (+0.5%% coins)." % [sp.name, sp.icon])
	_introduce_food(i)
	_save_game()
	_refresh()


func _buy_upgrade(key: String) -> void:
	var u: Dictionary = Data.UPGRADES[key]
	var plan := _upgrade_bulk(key, Input.is_key_pressed(KEY_SHIFT))
	if plan[0] == 0 or money < plan[1]:
		return
	var n := 0
	while n < plan[0] and int(upgrades[key]) < int(u.max):
		var cost := Data.upgrade_cost(key, upgrades[key])
		if money < cost:
			break
		money -= cost
		upgrades[key] += 1
		n += 1
	if n == 0:
		return
	_apply_upgrades()
	audio.play("buy")
	if n == 1:
		_say("Bought %s (level %d)." % [u.name, upgrades[key]])
	else:
		_say("Bought %d levels of %s (now level %d)." % [n, u.name, upgrades[key]])
	_save_game()
	_refresh()


func _sell_fish(f) -> void:
	if f == null or not tank.fishes.has(f):
		return
	if f.dead:
		_flush_fish(f)
		return
	if tank.living() <= 1:
		_say("You can't sell your last fish. It would get lonely.")
		return
	if f.variant != "" and not (_sell_armed == f and _sell_armed_time > 0.0):
		_sell_armed = f
		_sell_armed_time = 4.0
		_say("That's a rare %s! Click Sell again to sell it anyway." % fish_title(f))
		return
	_sell_armed = null
	var v := sell_value(f)
	# Remember the fish so a misclick can be undone.
	_undo = {"s": f.species, "lv": f.level, "xp": f.xp, "hg": f.hunger,
		"n": f.nickname, "pos": f.pos, "value": v, "title": fish_title(f), "v": f.variant}
	_undo_time = UNDO_SECONDS
	money += v
	stats.fish_sold += 1
	tank.remove_fish(f)
	audio.play("sell")
	_say("Sold %s for $%s." % [fish_title(f), Data.fmt(v)])
	_save_game()
	_refresh()


# Down the toilet: gone for good, with a small refund (none for bones).
func _flush_fish(f) -> void:
	var refund := 0.0 if f.skeleton else floorf(sell_value(f) * Data.FLUSH_REFUND)
	money += refund
	stats.fish_flushed += 1
	tank.remove_fish(f)
	tank._popup("~@~ flush ~@~", f.pos + Vector2(f.w * 0.5, 0.0), Color("5fb3d9"))
	audio.play("flush")
	if refund > 0.0:
		_say("Flushed %s. Got $%s back." % [fish_title(f), Data.fmt(refund)])
	else:
		_say("Flushed what was left of %s." % fish_title(f))
	_save_game()
	_refresh()


# ---------------------------------------------------------------- pearls

# Moves needed for the next prestige fish you don't have yet (0: none left).
func _next_prestige_fish_moves() -> int:
	var best := 0
	for i in Data.SPECIES.size():
		var n := Data.needs_moves(i)
		if n > moves and (best == 0 or n < best):
			best = n
	return best


# The pearl button shows up once a move is worth thinking about.
func _pearls_known() -> bool:
	return moves > 0 or pearls > 0 or run_earned >= Data.PEARL_UNIT * 0.25


func _toggle_pearls() -> void:
	if not _pearls_known():
		_say("Pearls come later: earn $%s in this tank first." % Data.fmt(Data.PEARL_UNIT * 0.25))
		return
	shop_popup.visible = false
	pearl_card.toggle()
	if pearl_card.visible:
		_refresh_pearls()


func _perk_effect(key: String, lv: int) -> String:
	match key:
		"lucky":
			return "+%d%% coins" % (25 * lv)
		"start":
			return "start with $%s" % Data.fmt(Data.START_MONEY + Data.HEAD_START[lv])
		"learn":
			return "levels +%d%% faster" % (25 * lv)
		"friends":
			return "bag of %d" % (1 + lv)
		"room":
			return "+%d room" % (2 * lv)
		"habits":
			return "Snail %d, Feeder %d" % [mini(lv, int(Data.UPGRADES.snail.max)), lv]
		"pantry":
			return "food kept" if lv > 0 else "food lost"
		"keen":
			return "rare colors x%d" % int(pow(2.0, lv))
	return ""


func _refresh_pearls() -> void:
	var gain := Data.pearls_for(run_earned, upgrades.diver)
	var rows := []
	for k in Data.PERK_ORDER:
		var lv: int = perks[k]
		var mx := Data.perk_max(k)
		var p: Dictionary = Data.PERKS[k]
		var text: String
		var cost := Data.perk_cost(k, lv)
		if lv >= mx:
			text = "%s  MAX  (%s)" % [p.name, _perk_effect(k, lv)]
		elif compact:
			text = "%s %d  %dp" % [p.name, lv, cost]
		else:
			text = "%s  lv%d  ->  %s   %d pearls" % [p.name, lv, _perk_effect(k, lv + 1), cost]
		rows.append({"key": k, "text": text, "disabled": lv >= mx or pearls < cost,
			"tooltip": "%s\nNow: %s" % [p.desc, _perk_effect(k, lv) if lv > 0 else "none"]})
	var move_text: String
	if gain > 0:
		move_text = "This tank has earned $%s. Moving now gives you +%d pearls (the next one at $%s earned)." % [
			Data.fmt(run_earned), gain, Data.fmt(Data.next_pearl_at(run_earned))]
	else:
		move_text = "This tank has earned $%s. Your first pearl comes at $%s earned." % [
			Data.fmt(run_earned), Data.fmt(Data.next_pearl_at(run_earned))]
	move_text += "\nYou keep pearls, perks and stats. Coins, fish, upgrades, food and grime start over."
	var cands := []
	for f in tank.fishes:
		if f.dead or f.fry or f.nickname == "":
			continue
		var w := Data.bag_weight(f.species)
		cands.append({"fish": f, "weight": w, "color": Data.SPECIES[f.species].color,
			"text": "%s  lv%d%s" % [fish_title(f), f.level, "" if w == 1 else "  (%d slots)" % w]})
	pearl_card.update({
		"title": "%d pearls" % pearls,
		"summary": "Pearls buy perks that last in every tank. You get them by moving to a new tank: the more this tank earned, the more pearls.%s" % (
			"" if moves == 0 else " Moves so far: %d." % moves),
		"perks": rows,
		"move_text": move_text,
		"can_move": gain > 0,
		"move_button": "Move to a new tank  (+%d pearls)" % gain if gain > 0 else "Not enough earned yet",
		"keep_text": "Travel bag (%d/%d slots): any named fish can come. Big fish take 2 or 3 slots.",
		"keep_text_none": "Name a fish (right-click it) to bring it along.",
		"candidates": cands,
		"max_keep": bag_size(),
	})


func _buy_perk(key: String) -> void:
	var lv: int = perks[key]
	if lv >= Data.perk_max(key):
		return
	var cost := Data.perk_cost(key, lv)
	if pearls < cost:
		return
	pearls -= cost
	perks[key] = lv + 1
	audio.play("level")
	_say("%s: %s." % [Data.PERKS[key].name, _perk_effect(key, lv + 1)])
	_apply_upgrades()
	_save_game()
	_refresh()


# Slots in the travel bag (see Data.BAG_WEIGHT).
func bag_size() -> int:
	return 1 + int(perks.friends)


func _move_tank(kept: Array) -> void:
	var gain := Data.pearls_for(run_earned, upgrades.diver)
	if gain <= 0:
		return
	_save_game()
	_backup_save("before-move")
	var bring := []
	var room := bag_size()
	for f in kept:
		if tank.fishes.has(f) and not f.dead and not f.fry and f.nickname != "" and Data.bag_weight(f.species) <= room:
			room -= Data.bag_weight(f.species)
			bring.append({"s": f.species, "lv": f.level, "xp": f.xp, "n": f.nickname, "v": f.variant})
	var food: Dictionary = tank.food_stock.duplicate()
	pearls += gain
	moves += 1
	stats.moves = int(stats.get("moves", 0)) + 1
	money = Data.START_MONEY + Data.HEAD_START[int(perks.start)]
	run_earned = 0.0
	unlocked = 1
	for k in upgrades:
		upgrades[k] = 0
	upgrades.snail = mini(int(perks.habits), int(Data.UPGRADES.snail.max))
	upgrades.feeder = int(perks.habits)
	_undo = {}
	medicine = 0
	_dirt_stage = 0
	tank.set_clean_mode(false)
	tank.reset()
	if perks.pantry > 0:
		for k in food:
			tank.food_stock[k] = mini(int(food[k]), food_cap())
	else:
		food_seen.clear()
	_apply_upgrades()
	for b in bring:
		var f = tank.add_fish(int(b.s), int(b.lv), int(b.xp), 0.2, true)
		f.nickname = b.n
		f.variant = b.v
		_introduce_food(f.species)   # a free pack, and its food shows in the shop
		# Only small fish open up the shop; big ones would skip the early game.
		var pos := Data.CHAIN.find(f.species)
		if pos >= 0 and Data.bag_weight(f.species) == 1:
			unlocked = maxi(unlocked, mini(pos + 1, Data.CHAIN.size() - 1))
	tank.add_fish(0, 0, 0, 0.3, true)   # a starter guppy is always waiting
	pearl_card.hide()
	audio.play("level")
	_save_game()
	var names := ", ".join(bring.map(func(b): return b.n))
	_queue_card("A new tank!", "You moved to a new tank and got %d pearls (%d now).\n%s\nSpend pearls on perks with O." % [
		gain, pearls, ("%s came along, and a guppy is waiting." % names) if names != "" else "A guppy is waiting for you."])
	_refresh()


# ---------------------------------------------------------------- medicine

# About a third of the price of the best fish you keep, so it always stings.
func medicine_cost() -> float:
	var best := 0.0
	for f in tank.fishes:
		best = maxf(best, float(Data.SPECIES[f.species].cost))
	return maxf(25.0, floor(best / 3.0))


func _buy_medicine() -> void:
	var many := Input.is_key_pressed(KEY_SHIFT)
	var n := 0
	while medicine < MAX_MEDICINE and money >= medicine_cost():
		money -= medicine_cost()
		medicine += 1
		n += 1
		if not many:
			break
	if n == 0:
		return
	audio.play("buy")
	_say("Bought %s. You have %d." % ["a Fish Medicine" if n == 1 else "%d Fish Medicines" % n, medicine])
	_save_game()
	_refresh()


# Medicine on a fish: revives a dead one, cures a sick one. Buys one on
# the spot if you have none but can afford it.
func _use_medicine(f) -> void:
	if f == null or not tank.fishes.has(f):
		return
	if f.dead and f.skeleton:
		_say("Too late for medicine. All you can do is flush it.")
		return
	if not f.dead and not f.sick:
		return
	if f.dead and tank.dirt_level() >= Data.SICK_AT:
		_say("Clean the tank below %d%% first, or it'll just die again (W to clean)." % int(Data.SICK_AT * 100))
		audio.play("warn")
		return
	if medicine <= 0:
		if money < medicine_cost():
			_say("You need Fish Medicine ($%s) from the shop." % Data.fmt(medicine_cost()))
			return
		money -= medicine_cost()
		medicine += 1
	medicine -= 1
	if f.dead:
		tank.revive(f)
		stats.fish_revived += 1
		_say("%s is back! It's weak for a minute and lost a level." % fish_title(f))
	else:
		tank.cure(f)
		if tank.dirt_level() >= Data.SICK_AT:
			_say("%s is cured, but it'll get sick again unless you clean the tank." % fish_title(f))
		else:
			_say("%s is cured." % fish_title(f))
	_save_game()
	_refresh()


func _on_fish_died(f) -> void:
	stats.fish_died += 1
	_say("%s died from the dirty water! Right-click it: revive within %d min, or flush it." % [
		fish_title(f), int(Data.REVIVE_WINDOW / 60.0)])
	_save_game()


func _on_fish_eaten(prey, hunter) -> void:
	stats.fish_eaten = int(stats.get("fish_eaten", 0)) + 1
	if prey.fry:
		return
	_say("%s ate a %s! (Name a guppy to keep it safe.)" % [fish_title(hunter), Data.SPECIES[prey.species].name])
	_save_game()
	_refresh()


# One line about what makes a species different, or "".
func _species_note(i: int, prefix := "") -> String:
	var sp: Dictionary = Data.SPECIES[i]
	if sp.has("prey"):
		return prefix + "Eats %ss, not pellets. Named ones are safe. A Guppy hatchery feeds them." % Data.SPECIES[int(sp.prey)].name.to_lower()
	if sp.get("cleaner", false):
		return prefix + "Eats only algae: it grazes grime off the glass. No grime, no food."
	if Data.food_of(i) == "pat":
		return prefix + "Doesn't eat. Stroke it with the mouse to pat it."
	if sp.get("drifter", false):
		return prefix + "Eats only plankton. Pulses up and sinks slowly."
	if sp.get("upright", false):
		return prefix + "Eats only krill ~. Bobs along upright."
	if sp.get("shift", false):
		return prefix + "Eats only krill ~. Crawls over the sand, slowly changing color."
	if sp.has("glow"):
		return prefix + "Eats only krill ~. The lure on its head glows."
	var k := Data.food_of(i)
	if Data.PAID_FOODS.has(k):
		var low := " Glides low over the sand." if sp.get("bottom", false) else ""
		return prefix + "Eats only %s %s (from the shop).%s" % [String(Data.FOODS[k].name).to_lower(), Data.FOODS[k].glyph, low]
	return ""


# Caught a visitor: hand out its gift. Gifts are sized from what the tank
# earns, so they're worth the click at any stage of the game.
func _on_visitor(kind: String, at: Vector2) -> void:
	stats.visitors = int(stats.get("visitors", 0)) + 1
	if not visitors_seen.has(kind):
		visitors_seen.append(kind)
	var vd: Dictionary = Data.VISITORS[kind]
	var rate := maxf(1.0, tank.potential_rate())
	match String(vd.gift):
		"coins":
			var total := floorf(rate * float(vd.seconds))
			tank.drop_gift_coins(at, total, int(vd.pieces))
			_say("%s! It left $%s in coins." % [vd.name, Data.fmt(total)])
		"blessing":
			tank.blessing_time = minf(tank.blessing_time + Data.BLESSING_TIME, Data.BLESSING_TIME * 2.0)
			_say("Turtle's blessing! +%d%% coins for %s." % [int(round((Data.BLESSING_BONUS - 1.0) * 100.0)), Data.fmt_time(tank.blessing_time)])
		"golden":
			tank.golden_time = minf(tank.golden_time + float(vd.seconds), Data.GOLDEN_TIME * 3.0)
			_say("The lanternfish leave a glow: coins x%s for %s." % [str(Data.GOLDEN_BONUS), Data.fmt_time(tank.golden_time)])
		"bottle":
			_open_bottle(at)
	_save_game()
	_refresh()


# A message in a bottle: a note, and food for the fish you have.
func _open_bottle(at: Vector2) -> void:
	var kinds := []
	for f in tank.fishes:
		var k := Data.food_of(f.species)
		if not f.dead and not f.fry and Data.PAID_FOODS.has(k) and not kinds.has(k):
			kinds.append(k)
	var got := []
	for k in kinds:
		var n := mini(int(Data.FOODS[k].pack), food_cap() - int(tank.food_stock.get(k, 0)))
		if n > 0:
			tank.food_stock[k] = int(tank.food_stock.get(k, 0)) + n
			got.append("%d %s" % [n, String(Data.FOODS[k].name).to_lower()])
	var note: String = Data.BOTTLE_NOTES[randi() % Data.BOTTLE_NOTES.size()]
	if got.is_empty():
		# Nothing to feed from it (or the stock is full): a few coins instead.
		var total := floorf(maxf(1.0, tank.potential_rate()) * 60.0)
		tank.drop_gift_coins(at, total, 3)
		got.append("$" + Data.fmt(total))
	_say("A message in a bottle: %s  Inside: %s." % [note, ", ".join(got)])
	_msg_time = 10.0


func _on_spotless() -> void:
	stats.spotless += 1
	_say("Sparkling clean! +25%% coins for %d minutes." % int(Data.SPARKLE_TIME / 60.0))
	_save_game()


func _toggle_clean() -> void:
	if not settings.values.dirt:
		_say("Dirt is turned off in settings.")
		return
	tank.set_clean_mode(not tank.clean_mode)
	shop_popup.visible = false
	if tank.clean_mode:
		_say("Hold left and scrub slowly. Right-click rinses the sponge. W or Esc when done.")
	else:
		_say("Done cleaning. The tank is %d%% dirty." % int(round(tank.dirt_level() * 100.0)))
	_refresh()


# Warn once each time the tank gets into a worse stage.
func _check_dirt_stage() -> void:
	var lv: float = tank.dirt_level()
	var stage := 0
	if lv >= Data.FILTHY_AT:
		stage = 3
	elif lv >= Data.SICK_AT:
		stage = 2
	elif lv >= Data.DIRTY_AT:
		stage = 1
	if stage > _dirt_stage:
		if stage >= 2:
			audio.play("warn")
		if stage == 2:
			_say("The water is making your fish sick! Press W to clean the tank.")
		elif stage == 3:
			_say("The tank is filthy: sick fish are losing levels. Clean it (W)!")
	# A little slack so hovering around a threshold doesn't nag.
	if stage > _dirt_stage or lv < [0.0, Data.DIRTY_AT, Data.SICK_AT, Data.FILTHY_AT][_dirt_stage] - 0.05:
		_dirt_stage = stage


func _undo_sell() -> void:
	if _undo.is_empty() or _undo_time <= 0.0:
		return
	if money < _undo.value:
		_say("Can't undo: you've already spent that money.")
		return
	if tank.room_used() >= capacity():
		_say("Can't undo: the tank is full.")
		return
	money -= _undo.value
	stats.fish_sold -= 1
	var f = tank.add_fish(_undo.s, _undo.lv, _undo.xp, _undo.hg)
	f.nickname = _undo.n
	f.variant = String(_undo.get("v", ""))
	f.pos = _undo.pos
	f.target = _undo.pos
	_say("%s is back!" % _undo.title)
	_undo = {}
	_undo_time = 0.0
	audio.play("buy")
	_save_game()
	_refresh()


func _on_money(amount: float, coins: int, by_snail: bool) -> void:
	money += amount
	lifetime += amount
	run_earned += amount
	if by_snail:
		stats.earned_snails += amount
		stats.coins_snails += coins
	else:
		stats.earned_you += amount
		stats.coins_you += coins


# What to save up for: the cheapest thing in the shop you can't afford yet.
# Whether an upgrade is in the shop yet (some wait for a setting or a fish).
func _upgrade_shown(key: String) -> bool:
	match key:
		"sponge", "filter", "uv":
			return settings.values.dirt
		"hatchery":
			return Data.CHAIN.find(Data.SHARK) <= unlocked or upgrades.hatchery > 0
		"reef":
			return Data.CHAIN.find(4) <= unlocked or upgrades.reef > 0 or moves > 0
		"diver":
			return _pearls_known()
	return true


func _next_goal() -> Dictionary:
	var best := {}
	if tank.room_used() < capacity():
		for p in range(min(unlocked, Data.CHAIN.size() - 1) + 1):
			var i: int = Data.CHAIN[p]
			if moves < Data.needs_moves(i):
				continue
			var c := fish_cost(i)
			if c > money and (best.is_empty() or c < best.cost):
				best = {"name": Data.SPECIES[i].name, "cost": c}
	for key in Data.UPGRADES:
		if upgrades[key] < int(Data.UPGRADES[key].max) and _upgrade_shown(key):
			var c := Data.upgrade_cost(key, upgrades[key])
			if c > money and (best.is_empty() or c < best.cost):
				best = {"name": String(Data.UPGRADES[key].name).split(" ")[0], "cost": c}
	return best


# ---------------------------------------------------------------- UI

func _build_theme() -> Theme:
	var th := Theme.new()
	th.default_font = ui_font
	th.default_font_size = 15
	# ASCII art (fish, food, the logo) keeps the monospace font; titles and
	# the money count are bold.
	th.set_type_variation("Mono", "Label")
	th.set_font("font", "Mono", font)
	th.set_type_variation("MonoButton", "Button")
	th.set_font("font", "MonoButton", font)
	th.set_type_variation("Heading", "Label")
	th.set_font("font", "Heading", ui_bold)
	th.set_color("font_color", "Heading", Color("a9c6da"))
	th.set_type_variation("Title", "Label")
	th.set_font("font", "Title", ui_bold)
	th.set_font_size("font_size", "Title", 18)
	th.set_color("font_color", "Title", Color("e6f2ff"))

	var normal := _flat(Color("16283f"), 8)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 5
	normal.content_margin_bottom = 5
	var hover := _restyle(normal, Color("1f3a57"))
	var pressed := _restyle(normal, Color("2a4d70"))
	var disabled := _restyle(normal, Color("0e1828"))
	for type in ["Button", "CheckButton", "OptionButton"]:
		th.set_stylebox("normal", type, normal)
		th.set_stylebox("hover", type, hover)
		th.set_stylebox("pressed", type, pressed)
		th.set_stylebox("hover_pressed", type, hover)
		th.set_stylebox("disabled", type, disabled)
		th.set_stylebox("focus", type, StyleBoxEmpty.new())
		th.set_color("font_color", type, Color("e6f2ff"))
		th.set_color("font_hover_color", type, Color("ffffff"))
		th.set_color("font_pressed_color", type, Color("ffffff"))
		th.set_color("font_hover_pressed_color", type, Color("ffffff"))
		th.set_color("font_disabled_color", type, Color("8aa8bf"))
	th.set_color("font_color", "Label", Color("b8d4e8"))

	var edit := _flat(Color("0e1828"), 8)
	edit.border_color = Color("24405c")
	edit.set_border_width_all(1)
	edit.content_margin_left = 10
	edit.content_margin_right = 10
	var edit_focus := edit.duplicate() as StyleBoxFlat
	edit_focus.border_color = Color("5fb3d9")
	th.set_stylebox("normal", "LineEdit", edit)
	th.set_stylebox("focus", "LineEdit", edit_focus)
	th.set_color("font_color", "LineEdit", Color("ffffff"))
	th.set_color("font_placeholder_color", "LineEdit", Color("6a8299"))
	th.set_color("caret_color", "LineEdit", Color("5fb3d9"))

	# Cards and pop-ups: rounded, with a faint edge so they stand off the tank.
	var panel := _flat(Color("0b1322"), 12)
	panel.border_color = Color("1e3550")
	panel.set_border_width_all(1)
	panel.set_content_margin_all(16)
	th.set_stylebox("panel", "PanelContainer", panel)
	var menu := _flat(Color("0f1a2b"), 8)
	menu.border_color = Color("1e3550")
	menu.set_border_width_all(1)
	menu.set_content_margin_all(6)
	th.set_stylebox("panel", "PopupMenu", menu)
	th.set_stylebox("hover", "PopupMenu", _flat(Color("1f3a57"), 6))
	th.set_color("font_color", "PopupMenu", Color("e6f2ff"))
	th.set_color("font_hover_color", "PopupMenu", Color("ffffff"))
	var tip := menu.duplicate() as StyleBoxFlat
	tip.set_content_margin_all(8)
	th.set_color("font_color", "TooltipLabel", Color("e6f2ff"))
	th.set_stylebox("panel", "TooltipPanel", tip)
	# Thin rounded scroll bars.
	for sb in ["VScrollBar", "HScrollBar"]:
		var track := StyleBoxEmpty.new()
		track.set_content_margin_all(3)
		th.set_stylebox("scroll", sb, track)
		th.set_stylebox("scroll_focus", sb, track)
		th.set_stylebox("grabber", sb, _flat(Color("2b4a68"), 4))
		th.set_stylebox("grabber_highlight", sb, _flat(Color("3a6b8a"), 4))
		th.set_stylebox("grabber_pressed", sb, _flat(Color("5fb3d9"), 4))

	_label_backing = _flat(Color("0b1322"), 8)
	_label_backing.content_margin_left = 8
	_label_backing.content_margin_right = 8

	# Small buttons (tiny windows) and the pill-shaped prices in shop rows.
	for state in ["normal", "hover", "pressed", "disabled"]:
		var src: StyleBoxFlat = {"normal": normal, "hover": hover, "pressed": pressed, "disabled": disabled}[state]
		var tight := src.duplicate() as StyleBoxFlat
		tight.content_margin_left = 8
		tight.content_margin_right = 8
		tight.content_margin_top = 3
		tight.content_margin_bottom = 3
		_compact_btn[state] = tight
		var pill := tight.duplicate() as StyleBoxFlat
		pill.set_corner_radius_all(14)
		pill.content_margin_left = 12
		pill.content_margin_right = 12
		_pill_btn[state] = pill
	_pill_btn.disabled = _restyle(_pill_btn.normal, Color("16283f"))
	# Prices you can afford right now: a solid green pill with dark text.
	_afford_pill = {"normal": _restyle(_pill_btn.normal, Color("3fbf7f")),
		"hover": _restyle(_pill_btn.normal, Color("5fdf9f")),
		"pressed": _restyle(_pill_btn.normal, Color("2f9f68"))}
	# The shop and settings tabs: pills. The open one is bright.
	for kind in ["on", "buy", "off"]:
		var c: Color = {"on": Color("e6f2ff"), "buy": Color("123b2a"), "off": Color("16283f")}[kind]
		var hc: Color = {"on": Color("ffffff"), "buy": Color("19513a"), "off": Color("1f3a57")}[kind]
		var t := _flat(c, 14)
		t.content_margin_left = 12
		t.content_margin_right = 12
		t.content_margin_top = 4
		t.content_margin_bottom = 4
		var tt := t.duplicate() as StyleBoxFlat
		tt.content_margin_left = 8
		tt.content_margin_right = 8
		tt.content_margin_top = 2
		tt.content_margin_bottom = 2
		_tabs[kind] = {"normal": t, "hover": _restyle(t, hc), "pressed": _restyle(t, hc),
			"tight": {"normal": tt, "hover": _restyle(tt, hc), "pressed": _restyle(tt, hc)}}
	_tab_on = _tabs.on.normal
	_tab_on_tight = _tabs.on.tight.normal
	# Window buttons in the top bar: flat until you point at them.
	_ghost = {"normal": StyleBoxEmpty.new(), "hover": _flat(Color("1f3a57"), 8),
		"pressed": _flat(Color("2a4d70"), 8), "disabled": StyleBoxEmpty.new()}
	for k in _ghost:
		(_ghost[k] as StyleBox).content_margin_left = 7
		(_ghost[k] as StyleBox).content_margin_right = 7
		(_ghost[k] as StyleBox).content_margin_top = 3
		(_ghost[k] as StyleBox).content_margin_bottom = 3
	_ghost_close = _ghost.duplicate()
	_ghost_close.hover = _restyle(_ghost.hover, Color("8a2a35"))
	_ghost_close.pressed = _restyle(_ghost.hover, Color("a83240"))
	# Shop rows: soft cards; the little picture sits in a darker tile.
	_row_style = _flat(Color("101c2e"), 10)
	_row_style.content_margin_left = 6
	_row_style.content_margin_right = 6
	_row_style.content_margin_top = 4
	_row_style.content_margin_bottom = 4
	_row_hover = _restyle(_row_style, Color("152843"))
	_icon_tile = _flat(Color("0a1422"), 8)
	_icon_tile.content_margin_left = 6
	_icon_tile.content_margin_right = 6
	_icon_tile.content_margin_top = 3
	_icon_tile.content_margin_bottom = 3
	return th


func _flat(c: Color, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(radius)
	s.anti_aliasing = true
	return s


func _restyle(s: StyleBoxFlat, c: Color) -> StyleBoxFlat:
	var d := s.duplicate() as StyleBoxFlat
	d.bg_color = c
	return d


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg = ColorRect.new()
	bg.color = Color("070b14")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	outer_margin = margin
	add_child(margin)

	main_vb = VBoxContainer.new()
	main_vb.add_theme_constant_override("separation", 6)
	margin.add_child(main_vb)

	# Top bar. Dragging it moves the window (needed when borderless).
	top_bar = PanelContainer.new()
	var bar_style := _flat(Color("0b1322"), 12)
	bar_style.content_margin_left = 12
	bar_style.content_margin_right = 6
	bar_style.content_margin_top = 4
	bar_style.content_margin_bottom = 4
	top_bar.add_theme_stylebox_override("panel", bar_style)
	top_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	top_bar.mouse_default_cursor_shape = Control.CURSOR_MOVE
	top_bar.gui_input.connect(_on_top_bar_input)
	main_vb.add_child(top_bar)
	var top := HBoxContainer.new()
	top_row = top
	top.add_theme_constant_override("separation", 10)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(top)
	title_label = Label.new()
	title_label.text = "><> fishy"
	title_label.theme_type_variation = "Mono"
	title_label.add_theme_color_override("font_color", Color("5fb3d9"))
	title_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(title_label)
	# Money in the middle, the goal under it.
	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mid.add_theme_constant_override("separation", 0)
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(mid)
	money_row = HBoxContainer.new()
	money_row.alignment = BoxContainer.ALIGNMENT_CENTER
	money_row.add_theme_constant_override("separation", 10)
	money_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid.add_child(money_row)
	money_label = Label.new()
	money_label.add_theme_font_override("font", ui_bold)
	money_label.add_theme_color_override("font_color", Color("ffd84d"))
	money_row.add_child(money_label)
	rate_label = Label.new()
	rate_label.add_theme_color_override("font_color", Color("7fdbff"))
	rate_label.tooltip_text = "About how much your tank earns per second."
	rate_label.mouse_filter = Control.MOUSE_FILTER_PASS
	money_row.add_child(rate_label)
	# Timed boosts (2x XP, golden flakes, the turtle).
	stats_label = Label.new()
	stats_label.add_theme_color_override("font_color", Color("f2d25c"))
	money_row.add_child(stats_label)
	goal_row = HBoxContainer.new()
	goal_row.alignment = BoxContainer.ALIGNMENT_CENTER
	goal_row.add_theme_constant_override("separation", 8)
	goal_row.mouse_filter = Control.MOUSE_FILTER_PASS
	goal_row.tooltip_text = GOAL_TIP
	mid.add_child(goal_row)
	goal_label = Label.new()
	goal_label.add_theme_color_override("font_color", Color("9fc7e0"))
	goal_row.add_child(goal_label)
	goal_bar = _make_bar(Color("3fbf7f"))
	goal_bar.custom_minimum_size = Vector2(140, 6)
	goal_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	goal_row.add_child(goal_bar)
	goal_left_label = Label.new()
	goal_left_label.add_theme_color_override("font_color", Color("a9c6da"))
	goal_row.add_child(goal_left_label)
	shop_button = _make_button("shop", _toggle_shop)
	shop_button.tooltip_text = "Open the shop (S)"
	top.add_child(shop_button)
	pin_button = _make_button("pin", func(): _set_setting("on_top", not settings.values.on_top))
	pin_button.tooltip_text = "Keep the tank above other windows (P)."
	top.add_child(pin_button)
	help_button = _make_button("?", _toggle_help)
	help_button.tooltip_text = "Help (F1)"
	top.add_child(help_button)
	settings_button = _make_button("\u2261", _toggle_settings)
	settings_button.tooltip_text = "Settings (Esc)"
	top.add_child(settings_button)
	min_button = _make_button("–", _minimize)
	min_button.tooltip_text = "Minimize"
	top.add_child(min_button)
	close_button = _make_button("×", _close_pressed)
	close_button.tooltip_text = "Save and quit"
	top.add_child(close_button)
	for b in [shop_button, pin_button, help_button, settings_button, min_button, close_button]:
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.custom_minimum_size.x = 26
		var look: Dictionary = _ghost_close if b == close_button else _ghost
		for state in look:
			b.add_theme_stylebox_override(state, look[state])
		b.add_theme_color_override("font_color", Color("b8d4e8"))

	# Tiny windows: the goal as a thin line under the top bar.
	goal_line = _make_bar(Color("3fbf7f"))
	goal_line.custom_minimum_size.y = 3
	goal_line.mouse_filter = Control.MOUSE_FILTER_PASS
	goal_line.tooltip_text = GOAL_TIP
	goal_line.visible = false
	main_vb.add_child(goal_line)

	# The tank and its tool bar on the left; in big windows the shop on the right.
	body = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 6)
	main_vb.add_child(body)
	left_vb = VBoxContainer.new()
	left_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vb.add_theme_constant_override("separation", 6)
	body.add_child(left_vb)
	side_panel = PanelContainer.new()
	var side_style := _flat(Color("0b1322"), 12)
	side_style.set_content_margin_all(10)
	side_panel.add_theme_stylebox_override("panel", side_style)
	side_panel.visible = false
	body.add_child(side_panel)
	side_scroll = ScrollContainer.new()
	side_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	side_panel.add_child(side_scroll)

	# Tank.
	tank = TankScript.new()
	tank.font = font
	tank.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tank.custom_minimum_size = Vector2(200, 90)
	tank.money_earned.connect(_on_money)
	tank.fish_opened.connect(_open_fish_card)
	tank.fish_died.connect(_on_fish_died)
	tank.spotless.connect(_on_spotless)
	tank.fish_eaten.connect(_on_fish_eaten)
	tank.food_out.connect(_on_food_out)
	tank.visitor_caught.connect(_on_visitor)
	# For testing the light: --hour=22 pretends it's 10 pm.
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--hour="):
			tank.hour_override = float(a.substr(7))
		elif a.begins_with("--date="):       # --date=12-25
			var md := a.substr(7).split("-")
			if md.size() == 2:
				tank.date_override = Vector2i(int(md[0]), int(md[1]))
	# Snail pickups are quieter and rate-limited so they don't get annoying.
	tank.sfx.connect(func(sound, gain): audio.play(sound, gain, 140 if gain < 0.5 else 45))
	left_vb.add_child(tank)

	# The tool bar under the tank: food, cleaning, the message line, fish list, Fishdex.
	dock_bar = PanelContainer.new()
	var dock_style := _flat(Color("0b1322"), 12)
	dock_style.set_content_margin_all(4)
	dock_style.content_margin_left = 6
	dock_style.content_margin_right = 6
	dock_bar.add_theme_stylebox_override("panel", dock_style)
	left_vb.add_child(dock_bar)
	var info_row := HBoxContainer.new()
	info_row.add_theme_constant_override("separation", 6)
	dock_bar.add_child(info_row)
	food_button = _make_button("", _cycle_food)
	food_button.tooltip_text = "What a click drops, and the food you have.\nauto: whatever the hungriest fish nearby eats.\nClick (or Q) to change."
	food_button.visible = false
	info_row.add_child(food_button)
	clean_button = _make_button("clean", _toggle_clean)
	clean_button.tooltip_text = "Clean mode (W): hold left and scrub the glass.\nSlow strokes clean best. Right-click rinses the sponge."
	info_row.add_child(clean_button)
	info_label = Label.new()
	info_label.custom_minimum_size.y = 20
	info_label.clip_text = true
	info_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	info_label.mouse_filter = Control.MOUSE_FILTER_PASS
	info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	info_row.add_child(info_label)
	undo_button = _make_button("undo sell", _undo_sell)
	undo_button.tooltip_text = "Get the fish back (Ctrl+Z)"
	undo_button.visible = false
	info_row.add_child(undo_button)
	fish_list_button = _make_button("", _toggle_fish_list)
	fish_list_button.tooltip_text = "Your fish, with level and hunger (L)."
	info_row.add_child(fish_list_button)
	fishdex_button = _make_button("", _toggle_fishdex)
	fishdex_button.tooltip_text = "Every fish and rare color you've found (D).\nEach find: +0.5% coins."
	info_row.add_child(fishdex_button)

	# Shop: a row of tabs, and one section at a time under it.
	shop_box = VBoxContainer.new()
	shop_box.add_theme_constant_override("separation", 6)
	# Fill the pop-up's width so the flow rows put several buttons side by side.
	shop_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_full_scroll = ScrollContainer.new()
	shop_full_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_vb.add_child(shop_full_scroll)
	shop_full_scroll.add_child(shop_box)
	var tab_line := HBoxContainer.new()
	tab_line.add_theme_constant_override("separation", 4)
	shop_box.add_child(tab_line)
	tab_row = HFlowContainer.new()
	tab_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_row.add_theme_constant_override("h_separation", 4)
	tab_row.add_theme_constant_override("v_separation", 4)
	tab_line.add_child(tab_row)
	shop_head = HBoxContainer.new()
	shop_box.add_child(shop_head)
	fish_section_label = _hint_label("")
	fish_section_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_head.add_child(fish_section_label)
	# The buy amount sits in this row; in tiny windows at the end of the tabs.
	buy_mode_button = _make_button("", _cycle_buy_mode)
	buy_mode_button.tooltip_text = "How many one click buys: 1, 10, or as many as you can afford.\nShift-click always buys as many as you can."
	shop_head.add_child(buy_mode_button)
	for t in SHOP_TABS:
		var b := _make_button("", _set_shop_tab.bind(t))
		b.tooltip_text = "Tab: next shop tab"
		tab_row.add_child(b)
		tab_buttons[t] = b

	# Fish
	var fish_sec := VBoxContainer.new()
	fish_sec.add_theme_constant_override("separation", 6)
	shop_box.add_child(fish_sec)
	shop_sections.fish = fish_sec
	tank_full_label = _hint_label("")
	tank_full_label.add_theme_color_override("font_color", Color("d9a35f"))
	fish_sec.add_child(tank_full_label)
	var fish_flow := _shop_flow()
	fish_sec.add_child(fish_flow)
	for i in Data.SHOP_ORDER:
		fish_buttons.append(_shop_row(_buy_fish.bind(i), fish_flow, 9))

	# Food
	var food_sec := VBoxContainer.new()
	food_sec.add_theme_constant_override("separation", 6)
	shop_box.add_child(food_sec)
	shop_sections.food = food_sec
	food_label = _hint_label("Each fish eats only its own food. Treats help every fish.")
	food_label.clip_text = false
	food_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	food_sec.add_child(food_label)
	food_flow = _shop_flow()
	food_sec.add_child(food_flow)
	for k in Data.PAID_FOODS:
		food_buttons[k] = _shop_row(_buy_food.bind(k), food_flow, 3)
	for t in ["gourmet", "golden"]:
		treat_buttons[t] = _shop_row(_buy_treat.bind(t), food_flow, 3)

	# Upgrades, in small groups.
	var up_sec := VBoxContainer.new()
	up_sec.add_theme_constant_override("separation", 4)
	shop_box.add_child(up_sec)
	shop_sections.upgrades = up_sec
	for g in UPGRADE_GROUPS:
		var gl := _hint_label(String(g[0]))
		gl.add_theme_font_override("font", ui_bold)
		gl.add_theme_color_override("font_color", Color("a9c6da"))
		up_sec.add_child(gl)
		var flow := _shop_flow()
		up_sec.add_child(flow)
		upgrade_groups.append([gl, flow])
		for key in g[1]:
			upgrade_buttons[key] = _shop_row(_buy_upgrade.bind(key), flow, 3)
		if g[0] == "Care":
			medicine_button = _shop_row(_buy_medicine, flow, 3)
	maxed_label = _hint_label("")
	up_sec.add_child(maxed_label)

	# Pearls
	var pearl_sec := VBoxContainer.new()
	pearl_sec.add_theme_constant_override("separation", 6)
	shop_box.add_child(pearl_sec)
	shop_sections.pearls = pearl_sec
	pearl_info_label = _hint_label("")
	pearl_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pearl_info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pearl_sec.add_child(pearl_info_label)
	var pearl_flow := _shop_flow()
	pearl_sec.add_child(pearl_flow)
	pearl_button = _make_button("", _toggle_pearls)
	pearl_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	pearl_sec.add_child(pearl_button)
	for key in Data.UPGRADES:
		if not upgrade_buttons.has(key):
			# Upgrades that belong with pearls (Pearl diver).
			upgrade_buttons[key] = _shop_row(_buy_upgrade.bind(key), pearl_flow, 3)
	_show_shop_tab()

	# Shop pop-up used in compact mode: covers the bottom of the tank.
	shop_popup = PanelContainer.new()
	shop_popup.anchor_left = 0.0
	shop_popup.anchor_right = 1.0
	shop_popup.anchor_top = 1.0
	shop_popup.anchor_bottom = 1.0
	shop_popup.offset_left = 8
	shop_popup.offset_right = -8
	shop_popup.offset_bottom = -8
	shop_popup.grow_vertical = Control.GROW_DIRECTION_BEGIN
	shop_popup.visible = false
	add_child(shop_popup)
	shop_scroll = ScrollContainer.new()
	shop_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shop_popup.add_child(shop_scroll)

	# First-time tip bubble, just under the top bar.
	tip_box = PanelContainer.new()
	var tip_style := _flat(Color("0f2a22"), 12)
	tip_style.border_color = Color("3fbf7f")
	tip_style.set_border_width_all(1)
	tip_style.set_content_margin_all(12)
	tip_box.add_theme_stylebox_override("panel", tip_style)
	tip_box.anchor_left = 0.5
	tip_box.anchor_right = 0.5
	tip_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tip_box.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tip_box.tooltip_text = "Click to dismiss"
	tip_box.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			_hide_tip())
	tip_box.visible = false
	add_child(tip_box)
	tip_label = Label.new()
	tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip_label.add_theme_color_override("font_color", Color("b8ffd6"))
	tip_box.add_child(tip_label)

	grip = ResizeGrip.new()
	add_child(grip)

	fish_card = FishCard.new()
	fish_card.sell_requested.connect(_sell_fish)
	fish_card.action_requested.connect(_use_medicine)
	add_child(fish_card)

	info_card = InfoCard.new()
	info_card.visibility_changed.connect(_next_card)
	add_child(info_card)

	fish_list = FishList.new()
	fish_list.fish_selected.connect(func(f):
		fish_list.hide()
		_open_fish_card(f))
	add_child(fish_list)

	pearl_card = PearlCard.new()
	pearl_card.perk_requested.connect(_buy_perk)
	pearl_card.move_requested.connect(_move_tank)
	add_child(pearl_card)

	fishdex_card = FishdexCard.new()
	add_child(fishdex_card)

	help_card = HelpCard.new()
	help_card.tips_reset_requested.connect(_reset_tips)
	help_card.whats_new_requested.connect(func():
		_queue_card("What's new", Changelog.text_since("", 3), "Close", true))
	add_child(help_card)

	settings_panel = SettingsPanel.new()
	settings_panel.visible = false
	settings_panel.tab_style = _tab_on
	settings_panel.tab_style_tight = _tab_on_tight
	settings_panel.changed.connect(_set_setting)
	settings_panel.snap_requested.connect(_snap_to_corner)
	settings_panel.reset_requested.connect(_reset_game)
	settings_panel.closed.connect(func(): settings_panel.visible = false)
	settings_panel.help_requested.connect(_toggle_help)
	settings_panel.stats_requested.connect(_show_stats)
	settings_panel.export_requested.connect(func(): _open_save_dialog(true))
	settings_panel.import_requested.connect(func(): _open_save_dialog(false))
	settings_panel.backups_requested.connect(_open_backups)
	settings_panel.update_check_requested.connect(func(): _check_for_update(true))
	add_child(settings_panel)

	updater = Updater.new()
	updater.update_found.connect(_on_update_found)
	updater.up_to_date.connect(func(v):
		if _manual_update_check:
			_say("You have the latest version (v%s)." % v))
	updater.check_failed.connect(func(reason):
		if _manual_update_check:
			_say("Couldn't check for updates (%s)." % reason))
	updater.download_progress.connect(func(f): update_card.set_progress(f))
	updater.download_failed.connect(func(reason): update_card.set_failed(reason))
	updater.ready_to_restart.connect(_install_update)
	add_child(updater)
	update_card = UpdateCard.new()
	update_card.update_pressed.connect(func(): updater.download())
	update_card.later_pressed.connect(func(): _later_version = _found_version)
	add_child(update_card)


func _make_button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	return b


# A dim one-line note inside a shop tab.
func _hint_label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", Color("7a98b0"))
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_floating_labels.append(l)
	return l


# Shop rows sit in a grid: one column in the sidebar, more under a wide tank.
func _shop_flow() -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 1
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 4)
	shop_grids.append(grid)
	return grid


# One shop item: a little picture, its name with a line under it, and a
# price button. Clicking anywhere on the row buys too.
func _shop_row(cb: Callable, parent: Control, icon_chars: int) -> Button:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", _row_style)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	parent.add_child(row)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(hb)
	var icon := Label.new()
	icon.theme_type_variation = "Mono"
	icon.add_theme_stylebox_override("normal", _icon_tile)
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(icon)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", -2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(vb)
	var name_l := Label.new()
	name_l.add_theme_font_override("font", ui_bold)
	name_l.clip_text = true
	name_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	vb.add_child(name_l)
	var sub := Label.new()
	sub.clip_text = true
	sub.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sub.add_theme_color_override("font_color", Color("8aa8bf"))
	vb.add_child(sub)
	var b := _make_button("", cb)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	hb.add_child(b)
	row.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not b.disabled:
			b.pressed.emit())
	row.mouse_entered.connect(func(): row.add_theme_stylebox_override("panel", _row_hover))
	row.mouse_exited.connect(func(): row.add_theme_stylebox_override("panel", _row_style))
	row_parts[b] = {"row": row, "icon": icon, "name": name_l, "sub": sub, "icon_w": icon_chars}
	return b


func _set_row(b: Button, icon: String, icon_color: Color, name: String, sub: String, price: String, locked := false) -> void:
	var r: Dictionary = row_parts[b]
	r.icon.text = icon
	r.icon.add_theme_color_override("font_color", icon_color)
	r.name.text = name
	r.name.add_theme_color_override("font_color", Color("a9c6da") if locked else Color("e6f2ff"))
	r.sub.text = sub
	r.sub.visible = sub != "" and wide
	b.text = price


# Rows follow their price button: hidden with it, its tooltip, dim when locked.
func _sync_rows() -> void:
	for b in row_parts:
		var r: Dictionary = row_parts[b]
		r.row.visible = b.visible
		r.row.tooltip_text = b.tooltip_text


# "Snail _@'" -> "Snail": the row already shows the little picture.
func _plain_name(n: String) -> String:
	var parts := n.split(" ")
	if parts.size() > 1 and parts[-1].to_upper() == parts[-1].to_lower():
		parts.remove_at(parts.size() - 1)
	return " ".join(parts)


func _make_bar(fill: Color) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.show_percentage = false
	pb.min_value = 0.0
	pb.max_value = 1.0
	pb.step = 0.0
	var back := _flat(Color("16283f"), 3)
	var front := _flat(fill, 3)
	pb.add_theme_stylebox_override("background", back)
	pb.add_theme_stylebox_override("fill", front)
	pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pb


func _cycle_buy_mode() -> void:
	buy_mode = {1: 10, 10: 0, 0: 1}[buy_mode]
	_refresh()


func _buy_mode_text() -> String:
	return "max" if buy_mode == 0 else "x%d" % buy_mode


# How many of a fish the next click buys, and what they cost together.
func _fish_bulk(i: int, all := false) -> Array:
	var sp: Dictionary = Data.SPECIES[i]
	var room: int = capacity() - tank.room_used()
	var mode := 0 if all else buy_mode
	var want := 1000 if mode == 0 else mode
	var have := owned(i)
	var n := 0
	var total := 0.0
	for k in mini(want, maxi(room, 0)):
		var c: float = floor(float(sp.cost) * pow(Data.cost_growth(i), have + k))
		if mode == 0 and k > 0 and total + c > money:
			break
		total += c
		n += 1
	if n == 0:
		return [0, fish_cost(i)]
	return [n, total]


func _upgrade_bulk(key: String, all := false) -> Array:
	var lv: int = upgrades[key]
	var left: int = int(Data.UPGRADES[key].max) - lv
	var mode := 0 if all else buy_mode
	var want := 1000 if mode == 0 else mode
	var n := 0
	var total := 0.0
	for k in mini(want, maxi(left, 0)):
		var c := Data.upgrade_cost(key, lv + k)
		if mode == 0 and k > 0 and total + c > money:
			break
		total += c
		n += 1
	return [n, total]


func _price_text(n: int, total: float) -> String:
	return ("x%d $%s" % [n, Data.fmt(total)]) if n > 1 else "$" + Data.fmt(total)


func _tab_shown(t: String) -> bool:
	match t:
		"food":
			return not food_seen.is_empty()
		"pearls":
			return _pearls_known()
	return true


func _set_shop_tab(t: String) -> void:
	shop_tab = t
	_show_shop_tab()
	shop_scroll.scroll_vertical = 0
	shop_full_scroll.scroll_vertical = 0
	_refresh()
	# After the new tab has laid out, so its height is known.
	_fit_popups.call_deferred()


# Tab key: the next tab that's showing.
func _next_shop_tab() -> void:
	var i := SHOP_TABS.find(shop_tab)
	for n in range(1, SHOP_TABS.size() + 1):
		var t: String = SHOP_TABS[(i + n) % SHOP_TABS.size()]
		if _tab_shown(t):
			_set_shop_tab(t)
			return


func _show_shop_tab() -> void:
	if not _tab_shown(shop_tab):
		shop_tab = "fish"
	for t in SHOP_TABS:
		shop_sections[t].visible = t == shop_tab


# Tab labels, with a dot when something in that tab is affordable.
func _refresh_tabs() -> void:
	_show_shop_tab()
	var h := shop_box.get_combined_minimum_size().y
	if h != _shop_h:
		_shop_h = h
		_fit_popups.call_deferred()
	var any_buy := false
	for t in SHOP_TABS:
		var b: Button = tab_buttons[t]
		b.visible = _tab_shown(t)
		var dot := _section_has_buy(shop_sections[t])
		any_buy = any_buy or (dot and b.visible)
		var label: String = TAB_NAMES[t]
		if compact and t == "upgrades":
			label = "Upgr"
		if t == "pearls":
			label += " %d" % pearls
		b.text = label
		b.tooltip_text = "Something here is affordable.\nTab: next shop tab" if dot and not on_tab(t) else "Tab: next shop tab"
		var on: bool = on_tab(t)
		var look: Dictionary = _tabs["on" if on else ("buy" if dot else "off")]
		for state in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(state, look.tight[state] if compact else look[state])
		var fc := Color("070b14") if on else (Color("b8ffd6") if dot else Color("b8d4e8"))
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(c, fc)
	# Tiny windows: the shop button glows when there's something to buy.
	if any_buy:
		shop_button.add_theme_stylebox_override("normal", _afford_pill.normal)
		shop_button.add_theme_stylebox_override("hover", _afford_pill.hover)
		shop_button.add_theme_color_override("font_color", Color("052e1e"))
		shop_button.add_theme_color_override("font_hover_color", Color("052e1e"))
	else:
		shop_button.add_theme_stylebox_override("normal", _ghost.normal)
		shop_button.add_theme_stylebox_override("hover", _ghost.hover)
		shop_button.add_theme_color_override("font_color", Color("b8d4e8"))
		shop_button.remove_theme_color_override("font_hover_color")
	shop_button.tooltip_text = "Open the shop (S)" + ("
Something there is affordable." if any_buy else "")


func on_tab(t: String) -> bool:
	return t == shop_tab


func _section_has_buy(node: Node) -> bool:
	for c in node.get_children():
		if c is Button:
			if c.visible and not c.disabled and c != pearl_button:
				return true
		elif c is Control and c.visible and _section_has_buy(c):
			return true
	return false


func _section_label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", Color("7a98b0"))
	l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_floating_labels.append(l)
	_section_labels.append(l)
	return l


# A food-pellet cursor for "click here to feed".
func _set_food_cursor() -> void:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		for x in 16:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(8, 8))
			if d < 3.3:
				img.set_pixel(x, y, Color("d98c4a"))
			elif d < 4.6:
				img.set_pixel(x, y, Color("1a0f08"))
	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(img), Input.CURSOR_CROSS, Vector2(8, 8))


func _toggle_shop() -> void:
	if compact:
		shop_popup.visible = not shop_popup.visible
		_refresh()


func _toggle_settings() -> void:
	settings_panel.visible = not settings_panel.visible
	if settings_panel.visible:
		shop_popup.visible = false
		settings_panel.sync(settings.values)
		settings_panel.set_tab(settings_panel._tab)   # reopens on the last tab, at the top


func _open_fish_card(f) -> void:
	_fit_popups()
	var sp: Dictionary = Data.SPECIES[f.species]
	if Data.VARIANTS.has(f.variant):
		var vd: Dictionary = Data.VARIANTS[f.variant]
		fish_card.open(f, "%s  %s %s" % [sp.icon, vd.name, sp.name], vd.color)
	else:
		fish_card.open(f, "%s  %s" % [sp.icon, sp.name], sp.color)
	_refresh()


# ---------------------------------------------------------------- tips

func _toggle_help() -> void:
	settings_panel.visible = false
	shop_popup.visible = false
	help_card.toggle()


func _reset_tips() -> void:
	tips_seen.clear()
	_tip_cooldown = 1.0
	_play_time = 0.0
	_save_game()
	_say("Tips will show again as you play.")


func _toggle_fish_list() -> void:
	settings_panel.visible = false
	shop_popup.visible = false
	fish_list.toggle()
	_refresh()


func _check_tips() -> void:
	if tip_box.visible or _tip_cooldown > 0.0 or settings_panel.visible or info_card.visible or help_card.visible or fish_list.visible or update_card.visible 			or fish_card.visible or pearl_card.visible or fishdex_card.visible:
		return
	for id in TIP_ORDER:
		if tips_seen.has(id):
			continue
		var text := _tip_text(id)
		if text != "":
			tips_seen[id] = true
			tip_label.text = text
			_show_tip()
			_tip_time = 10.0
			return


# The bubble's label wraps by its width, and containers lay out a frame late,
# so a fresh bubble would flash one letter per line. Size the label first and
# keep the bubble invisible until the layout has settled.
func _show_tip() -> void:
	var w: float = min(520.0, size.x - (36.0 if compact else 80.0))
	tip_label.custom_minimum_size.x = w
	tip_label.size.x = w
	tip_box.modulate.a = 0.0
	tip_box.visible = true
	await get_tree().process_frame
	await get_tree().process_frame
	tip_box.modulate.a = 1.0


func _tip_text(id: String) -> String:
	match id:
		"coin":
			if upgrades.snail == 0:
				for c in tank.coins:
					if c.landed and c.life < tank.COIN_LIFE - 3.0:
						return "Coins sink to the sand. Click a $ or drag across them to collect.  (Space collects them all.)"
		"food":
			for f in tank.fishes:
				if f.hunger > 0.7 and not f.dead and tank.drop_food_of(f) != "":
					return "A fish is hungry ( ? ). Click the water to drop food *  (or press F)."
		"axolotl":
			for f in tank.fishes:
				if f.hunger > 0.7 and not f.dead and Data.food_of(f.species) == "pat":
					return "Your Axolotl is lonely ( ... ). It doesn't eat: move the mouse back and forth over it to pat it."
		"shark":
			for f in tank.fishes:
				if f.hunger > 0.7 and not f.dead and tank.is_hunter(f):
					return "Your shark is hungry ( ? ). Sharks don't eat pellets, they hunt guppies (named ones are safe). A Guppy hatchery keeps them fed."
		"buy":
			if lifetime > 0.0 and money >= fish_cost(0) and tank.room_used() < capacity():
				return "You can afford another fish! " + ("Open the shop (S)." if compact else "Buy one in the shop, or press 1.")
		"snail":
			if upgrades.snail == 0 and money >= Data.upgrade_cost("snail", 0):
				return "Tired of clicking coins? A snail collects them for you. It's in the shop."
		"name":
			if _play_time > 150.0:
				return "Tip: right-click a fish to name it or see its stats."
		"dirt":
			if settings.values.dirt and tank.dirt_level() >= 0.2:
				return "The glass is getting dirty. Press W (or the clean button) and scrub with the left button held. Right-click rinses the sponge."
		"settings":
			if _play_time > 240.0:
				return "Tip: Esc opens settings: desktop widget mode, always on top, sound, text size."
	return ""


func _hide_tip() -> void:
	tip_box.visible = false
	_tip_cooldown = 6.0


# ---------------------------------------------------------------- window + settings

func _set_setting(key: String, value) -> void:
	if key == "autostart":
		_set_autostart(value)
		settings.values.autostart = _autostart_enabled()
		settings_panel.sync(settings.values)
		if value and not settings.values.autostart:
			_say("Couldn't turn on Start with Windows.")
		else:
			_say("fishy will start with Windows." if value else "fishy won't start with Windows anymore.")
		return
	settings.values[key] = value
	_apply_settings()
	if key == "widget":
		_resize_widget()
	settings.save_file()
	settings_panel.sync(settings.values)


func _apply_settings() -> void:
	var v: Dictionary = settings.values
	var w := get_window()
	w.min_size = MIN_WINDOW
	if w.borderless != v.borderless:
		var inner := w.size                 # keep the same inside size
		w.borderless = v.borderless
		w.size = inner
	w.always_on_top = v.on_top
	# The window itself is always created transparent-capable (project setting
	# display/window/size/transparent): Windows ignores turning that on later.
	# So the toggle only decides whether we paint a background.
	get_viewport().transparent_bg = v.transparent
	bg.visible = not v.transparent
	tank.transparent_outside = v.transparent
	tank.dirt_enabled = v.dirt
	tank.deaths_enabled = v.fish_death
	tank.set_effects(v.water_fx, v.retro, v.get("retro_strength", "light") == "strong")
	tank.visitors_enabled = v.visitors
	if tank.daynight != v.daynight:
		tank.set_daynight(v.daynight)
	if tank.season_mode != v.seasons:
		tank.set_season_mode(v.seasons)
	if not v.dirt and tank.clean_mode:
		tank.set_clean_mode(false)
	# Text floating over the desktop is unreadable, so give it a dark backing.
	for l in _floating_labels:
		if v.transparent:
			l.add_theme_stylebox_override("normal", _label_backing)
		else:
			l.remove_theme_stylebox_override("normal")
	# Text and tank size.
	var s := float(v.ui_scale)
	theme.default_font_size = int(round(15.0 * s))
	theme.set_font_size("font_size", "Title", int(round(18.0 * s)))
	theme.set_font_size("font_size", "Heading", int(round(15.0 * s)))
	for l in _section_labels:
		l.add_theme_font_size_override("font_size", int(round(13.0 * s)))
	tank.base_font_size = int(round(16.0 * s))
	tank._recalc_grid()
	audio.volume = int(v.volume) / 100.0
	_apply_fps()
	pin_button.text = "unpin" if v.on_top else "pin"
	grip.visible = v.borderless
	min_button.visible = v.borderless
	close_button.visible = v.borderless
	close_button.tooltip_text = "Keep running minimized (quit from the tray icon)" if v.tray else "Save and quit"
	_update_layout()


func _apply_fps() -> void:
	var fps := int(settings.values.fps)
	if get_window().mode == Window.MODE_MINIMIZED:
		fps = HIDDEN_FPS
	elif _dragging:
		fps = DRAG_FPS
	elif settings.values.eco and not _focused:
		fps = min(fps, ECO_FPS)
	Engine.max_fps = fps


func _update_layout() -> void:
	if shop_box == null:
		return
	var mode: String = settings.values.layout
	var scale := float(settings.values.ui_scale)
	var limit: Vector2 = COMPACT_BELOW * scale
	var want := mode == "compact" or (mode == "auto" and (size.x < limit.x or size.y < limit.y))
	var want_wide := not want and size.x >= WIDE_FROM.x * scale and size.y >= WIDE_FROM.y * scale
	var changed := want != compact or want_wide != wide
	compact = want
	wide = want_wide
	title_label.visible = not compact
	goal_row.visible = not compact
	goal_line.visible = compact
	shop_button.visible = compact
	help_button.visible = not compact          # F1, and Help in settings
	money_row.alignment = BoxContainer.ALIGNMENT_BEGIN if compact else BoxContainer.ALIGNMENT_CENTER
	top_row.add_theme_constant_override("separation", 6 if compact else 10)
	# Very narrow widgets: the pin button steps aside (P, settings, tray menu).
	pin_button.visible = not (compact and size.x < 470.0 * scale)
	side_panel.custom_minimum_size.x = 380.0 * scale
	var buy_home: Control = tab_row if compact else shop_head
	if buy_mode_button.get_parent() != buy_home:
		buy_mode_button.get_parent().remove_child(buy_mode_button)
		buy_home.add_child(buy_mode_button)
	var home: Control = shop_scroll if compact else (side_scroll if wide else shop_full_scroll)
	if shop_box.get_parent() != home:
		shop_box.get_parent().remove_child(shop_box)
		home.add_child(shop_box)
	if not compact:
		shop_popup.visible = false
	shop_full_scroll.visible = not compact and not wide
	side_panel.visible = wide
	_style_for_size(compact, scale)
	if changed:
		_refresh.call_deferred()


# Small windows: tighter margins and buttons, smaller status text.
func _style_for_size(small: bool, scale: float) -> void:
	for side in ["left", "right", "top", "bottom"]:
		outer_margin.add_theme_constant_override("margin_" + side, 4 if small else 8)
	for c in [main_vb, left_vb, body]:
		c.add_theme_constant_override("separation", 3 if small else 6)
	undo_button.text = "undo" if small else "undo sell"
	fish_section_label.visible = not small
	food_label.visible = not small
	fishdex_button.visible = not small
	money_label.add_theme_font_size_override("font_size", int(round((17.0 if small else 22.0) * scale)))
	rate_label.add_theme_font_size_override("font_size", int(round((13.0 if small else 15.0) * scale)))
	for l in [goal_label, goal_left_label, stats_label]:
		l.add_theme_font_size_override("font_size", int(round(13.0 * scale)))
	goal_bar.custom_minimum_size.x = 140.0 * scale
	var small_font := int(round(13.0 * scale))
	for l in [info_label, tip_label]:
		if small:
			l.add_theme_font_size_override("font_size", small_font)
		else:
			l.remove_theme_font_size_override("font_size")
	info_label.custom_minimum_size.y = 16 if small else 20
	# The top bar's buttons and the price buttons in rows are always tight;
	# the rest only in small windows.
	var loose: Array = [undo_button, fish_list_button, fishdex_button, food_button, clean_button, pearl_button, buy_mode_button]
	for b in loose:
		for state in _compact_btn:
			if small:
				b.add_theme_stylebox_override(state, _compact_btn[state])
			else:
				b.remove_theme_stylebox_override(state)
	for b in row_parts:
		for state in _pill_btn:
			b.add_theme_stylebox_override(state, _pill_btn[state])
	# That reset the green "you can afford it" look; put it back right away,
	# or prices flicker while the window is being resized.
	for rb in row_parts:
		_mark_affordable(rb)
	_refresh_tabs()
	var char_w: float = font.get_string_size("0", HORIZONTAL_ALIGNMENT_LEFT, -1, theme.default_font_size).x
	var digit_w: float = ui_font.get_string_size("0", HORIZONTAL_ALIGNMENT_LEFT, -1, theme.default_font_size).x
	_row_style.content_margin_top = 2 if small else 4
	_row_style.content_margin_bottom = 2 if small else 4
	_row_hover.content_margin_top = _row_style.content_margin_top
	_row_hover.content_margin_bottom = _row_style.content_margin_bottom
	for b in row_parts:
		var r: Dictionary = row_parts[b]
		b.custom_minimum_size.x = ceil(7.0 * digit_w) + 24.0
		r.icon.custom_minimum_size.x = ceil(r.icon_w * char_w) + 12.0
		r.sub.add_theme_font_size_override("font_size", int(round(13.0 * scale)))
	_fit_popups()


# Keep pop-ups inside the window: the compact shop scrolls when it's
# taller than the space under the top bar, cards wrap to the window width.
func _fit_popups() -> void:
	var top := top_bar.get_global_rect().end.y
	# Space under the top bar, minus the pop-up's own padding and gap.
	var pad: float = shop_popup.get_theme_stylebox("panel").get_minimum_size().y
	var room := maxf(60.0, size.y - top - pad - 16.0)
	shop_scroll.custom_minimum_size.y = minf(shop_box.get_combined_minimum_size().y, room)
	# Full layout: the shop never takes more than about 45% of the window,
	# so the tank always keeps the bigger part.
	shop_full_scroll.custom_minimum_size.y = minf(shop_box.get_combined_minimum_size().y, maxf(80.0, size.y * 0.4))
	# Rows side by side under a wide tank; one column in the sidebar and pop-up.
	var cols := 1
	if not compact and not wide:
		cols = clampi(int((size.x - 16.0) / (300.0 * float(settings.values.ui_scale))), 1, 4)
	for g in shop_grids:
		g.columns = cols
	info_card.max_width = size.x - 40.0
	update_card.max_width = size.x - 40.0
	fish_card.max_width = size.x - 40.0


func _on_top_bar_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if event.double_click:
			# Double-click the bar to flip between full and compact.
			_set_setting("layout", "full" if compact else "compact")
		else:
			_begin_drag()
		accept_event()


func _snap_to_corner(corner: String) -> void:
	var w := get_window()
	w.mode = Window.MODE_WINDOWED
	var r := DisplayServer.screen_get_usable_rect(w.current_screen)
	var sz := _widget_size()
	w.size = sz
	var y := r.end.y - sz.y - 12
	var x := r.end.x - sz.x - 12 if corner == "right" else r.position.x + 12
	w.position = Vector2i(x, y)
	_store_window()


func _widget_size() -> Vector2i:
	return WIDGET_SIZES.get(settings.values.widget, WIDGET_SIZES.normal)


# Resize to the chosen widget size, keeping whichever screen corner the
# window is closest to in place (widgets usually live in a corner).
func _resize_widget() -> void:
	var w := get_window()
	w.mode = Window.MODE_WINDOWED
	var r := DisplayServer.screen_get_usable_rect(w.current_screen)
	var old := Rect2i(w.position, w.size)
	var sz := _widget_size()
	var center := old.get_center()
	var x := old.position.x if center.x < r.get_center().x else old.end.x - sz.x
	var y := old.position.y if center.y < r.get_center().y else old.end.y - sz.y
	x = clampi(x, r.position.x, max(r.position.x, r.end.x - sz.x))
	y = clampi(y, r.position.y, max(r.position.y, r.end.y - sz.y))
	w.size = sz
	w.position = Vector2i(x, y)
	_store_window()


func _restore_window() -> void:
	var v: Dictionary = settings.values
	var w := get_window()
	var sz := Vector2i(max(MIN_WINDOW.x, int(v.win_w)), max(MIN_WINDOW.y, int(v.win_h)))
	w.size = sz
	if int(v.win_x) < 0:
		return
	var rect := Rect2i(Vector2i(int(v.win_x), int(v.win_y)), sz)
	# Only restore the position if it is still on a connected screen.
	for i in DisplayServer.get_screen_count():
		if DisplayServer.screen_get_usable_rect(i).intersects(rect):
			w.position = rect.position
			return


func _store_window() -> void:
	var w := get_window()
	if w.mode != Window.MODE_WINDOWED:
		return
	settings.values.win_x = w.position.x
	settings.values.win_y = w.position.y
	settings.values.win_w = w.size.x
	settings.values.win_h = w.size.y
	settings.save_file()


# ---------------------------------------------------------------- dragging

# We move the window ourselves (instead of letting Windows do it) so it can
# snap to screen edges and never slide under the taskbar.
func _begin_drag() -> void:
	var w := get_window()
	if w.mode != Window.MODE_WINDOWED:
		w.start_drag()
		return
	_dragging = true
	_drag_grab = DisplayServer.mouse_get_position() - DisplayServer.window_get_position_with_decorations()
	_apply_fps()


func _end_drag() -> void:
	if not _dragging:
		return
	_dragging = false
	_store_window()
	_apply_fps()


func _drag_step() -> void:
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_end_drag()
		return
	var w := get_window()
	var mouse := DisplayServer.mouse_get_position()
	var outer_pos := DisplayServer.window_get_position_with_decorations()
	var outer_size := DisplayServer.window_get_size_with_decorations()
	var area := _usable_rect_at(mouse)
	var target := snap_to_area(mouse - _drag_grab, outer_size, area, SNAP_PX)
	# window.position is the client area; keep the title bar offset (0 if borderless).
	w.position = target + (w.position - outer_pos)


# The usable area (screen minus taskbar) of the monitor under the mouse.
func _usable_rect_at(p: Vector2i) -> Rect2i:
	for i in DisplayServer.get_screen_count():
		if Rect2i(DisplayServer.screen_get_position(i), DisplayServer.screen_get_size(i)).has_point(p):
			return DisplayServer.screen_get_usable_rect(i)
	return DisplayServer.screen_get_usable_rect(get_window().current_screen)


# Where a window of `sz` dragged to `p` should go: edges within `snap`
# pixels of the area's edges stick to them, and it always stays fully
# inside the area (so it never covers the taskbar).
static func snap_to_area(p: Vector2i, sz: Vector2i, area: Rect2i, snap: int) -> Vector2i:
	var x := p.x
	var y := p.y
	if abs(x - area.position.x) <= snap:
		x = area.position.x
	elif abs(x + sz.x - area.end.x) <= snap:
		x = area.end.x - sz.x
	if abs(y - area.position.y) <= snap:
		y = area.position.y
	elif abs(y + sz.y - area.end.y) <= snap:
		y = area.end.y - sz.y
	x = clampi(x, area.position.x, max(area.position.x, area.end.x - sz.x))
	y = clampi(y, area.position.y, max(area.position.y, area.end.y - sz.y))
	return Vector2i(x, y)


func _minimize() -> void:
	if settings.values.tray:
		_hide_to_tray()
	else:
		get_window().mode = Window.MODE_MINIMIZED


func _close_pressed() -> void:
	if settings.values.tray:
		_save_game()
		_store_window()
		_hide_to_tray()
	else:
		_quit()


func _quit() -> void:
	_save_game()
	_store_window()
	get_tree().quit()


func _load_dex(d: Dictionary) -> void:
	dex.clear()
	var dd = d.get("dex", null)
	if typeof(dd) == TYPE_DICTIONARY:
		for k in dd:
			var s := int(k)
			if s < 0 or s >= Data.SPECIES.size() or typeof(dd[k]) != TYPE_ARRAY:
				continue
			for v in dd[k]:
				if Data.VARIANT_ORDER.has(String(v)):
					_dex_add(s, String(v))
	visitors_seen.clear()
	var vs = d.get("visitors_seen", [])
	if typeof(vs) == TYPE_ARRAY:
		for k in vs:
			if Data.VISITORS.has(String(k)) and not visitors_seen.has(String(k)):
				visitors_seen.append(String(k))
	# Every fish in the tank is in the book. A save from before the Fishdex
	# gets the normal color of everything it owns, so it never starts empty.
	for f in tank.fishes:
		if f.fry:
			continue
		_dex_add(f.species, f.variant)
		if not d.has("dex"):
			_dex_add(f.species, "")
	_apply_upgrades()


func _reset_game() -> void:
	_save_game()
	_backup_save("before-reset")
	stats = _default_stats()
	tips_seen.clear()
	money = Data.START_MONEY
	lifetime = 0.0
	run_earned = 0.0
	pearls = 0
	moves = 0
	for k in perks:
		perks[k] = 0
	unlocked = 1
	for k in upgrades:
		upgrades[k] = 0
	_undo = {}
	medicine = 0
	food_seen.clear()
	dex.clear()
	visitors_seen.clear()
	_dirt_stage = 0
	tank.set_clean_mode(false)
	tank.reset()
	_apply_upgrades()
	tank.add_fish(0, 0, 0, 0.3, true)
	_dex_add(0, "")
	_save_game()
	settings_panel.visible = false
	_say("Fresh start! One guppy, $%d. Good luck." % int(Data.START_MONEY))
	_refresh()


# ---------------------------------------------------------------- tray

func _build_tray() -> void:
	tray_menu = PopupMenu.new()
	tray_menu.add_item("Show / hide tank", 0)
	tray_menu.add_check_item("Always on top", 1)
	tray_menu.add_separator()
	tray_menu.add_item("Quit fishy", 3)
	tray_menu.about_to_popup.connect(func(): tray_menu.set_item_checked(1, settings.values.on_top))
	tray_menu.id_pressed.connect(_on_tray_menu)
	add_child(tray_menu)
	tray = StatusIndicator.new()
	tray.icon = load("res://icon.svg")
	tray.tooltip = "fishy"
	add_child(tray)
	tray.menu = tray.get_path_to(tray_menu)
	tray.pressed.connect(func(button, _pos):
		if button == MOUSE_BUTTON_LEFT:
			_toggle_window())


func _on_tray_menu(id: int) -> void:
	match id:
		0:
			_toggle_window()
		1:
			_set_setting("on_top", not settings.values.on_top)
		3:
			_quit()


func _toggle_window() -> void:
	if get_window().mode == Window.MODE_MINIMIZED:
		_show_from_tray()
	else:
		_store_window()
		_hide_to_tray()


# Godot can't hide its main window, so "to the tray" means minimized and
# still running; the tray icon shows money and brings the tank back.
func _hide_to_tray() -> void:
	get_window().mode = Window.MODE_MINIMIZED
	_apply_fps()


func _show_from_tray() -> void:
	var w := get_window()
	w.mode = Window.MODE_WINDOWED
	w.move_to_foreground()
	w.grab_focus()
	_apply_fps()


# ---------------------------------------------------------------- refresh

func _say(text: String) -> void:
	_msg = text
	_msg_time = 6.0


func _refresh() -> void:
	if tank == null:
		return
	money_label.text = "$ " + Data.fmt(money)
	var rate: float = tank.estimate_rate()
	var rate_txt := "%.1f" % rate if rate < 100.0 else Data.fmt(rate)
	var dirt_pct := int(round(tank.dirt_level() * 100.0))
	tank.whale_ok = moves >= 1
	rate_label.text = "+$%s/s" % rate_txt
	var boosts := []
	if tank.gourmet_time > 0.0:
		boosts.append("2x XP %s" % Data.fmt_time(tank.gourmet_time))
	if tank.golden_time > 0.0:
		boosts.append("gold %s" % Data.fmt_time(tank.golden_time))
	if tank.blessing_time > 0.0:
		boosts.append("turtle %s" % Data.fmt_time(tank.blessing_time))
	stats_label.text = "  ".join(boosts)
	stats_label.visible = not compact and not boosts.is_empty()
	tray.tooltip = "fishy   $%s   (~$%s/s)" % [Data.fmt(money), rate_txt]

	var goal := _next_goal()
	if goal.is_empty():
		goal_label.text = "you can afford everything in the shop"
		goal_left_label.text = ""
		goal_bar.visible = false
		goal_line.value = 1.0
		goal_line.tooltip_text = "You can afford everything in the shop."
	else:
		var part := clampf(money / goal.cost, 0.0, 1.0)
		goal_label.text = "next: " + goal.name
		goal_left_label.text = "$%s to go" % Data.fmt(goal.cost - money)
		goal_bar.visible = true
		goal_bar.value = part
		goal_line.value = part
		goal_line.tooltip_text = "Next: %s, $%s to go.\n%s" % [goal.name, Data.fmt(goal.cost - money), GOAL_TIP]
	var room: int = tank.room_used()
	fish_list_button.text = ("%d/%d" if compact else "fish %d/%d") % [room, capacity()]
	if room >= capacity():
		fish_list_button.add_theme_color_override("font_color", Color("d9a35f"))
	else:
		fish_list_button.remove_theme_color_override("font_color")
	fishdex_button.text = "fishdex %d/%d" % [dex_count(), dex_total()]

	var f = tank.hovered
	var warning := _dirt_warning()
	if tank.clean_mode:
		var load_bars := int(round(tank.sponge_load * 5.0))
		var sponge := "#".repeat(load_bars) + "-".repeat(5 - load_bars)
		if compact:
			# Short enough for a Tiny window; the rinse hint shows when it's needed.
			# The dirt % is on the [done] button, which leaves room for the hint.
			info_label.text = "sponge [%s]%s" % [sponge, "  rinse: right-click" if tank.sponge_load >= 0.6 else ""]
		else:
			info_label.text = "Scrubbing: hold left, slow strokes.  dirt %d%%   sponge [%s]   right-click: rinse   W: done" % [
				dirt_pct, sponge]
		info_label.add_theme_color_override("font_color", Color("f2d25c"))
	elif f != null and f.dead:
		info_label.text = ("%s  dead  (right-click)" if compact else "%s is dead.  Right-click to revive it or flush it.") % fish_title(f)
		if f.skeleton:
			info_label.text = "%s: just bones. Right-click to flush." % fish_title(f)
		info_label.add_theme_color_override("font_color", Color("9aa3ad"))
	elif f != null:
		var sp: Dictionary = Data.SPECIES[f.species]
		var bars := int(round((1.0 - f.hunger) * 8.0))
		var lv_txt := "MAX" if f.level >= Data.MAX_LEVEL else "%d (xp %d/%d)" % [f.level, f.xp, Data.xp_needed(f.level)]
		if compact:
			info_label.text = "%s lv%s  [%s%s]  $%s/coin" % [
				fish_title(f), "MAX" if f.level >= Data.MAX_LEVEL else str(f.level),
				"#".repeat(bars / 2), "-".repeat(4 - bars / 2), Data.fmt(tank.fish_value(f))]
		else:
			info_label.text = "%s %s   lvl %s   %s [%s%s]   $%s per coin   right-click: name / sell" % [
				sp.icon, fish_title(f), lv_txt, "happy" if Data.food_of(f.species) == "pat" else "food",
				"#".repeat(bars), "-".repeat(8 - bars), Data.fmt(tank.fish_value(f))]
		info_label.add_theme_color_override("font_color", sp.color)
	elif _msg_time > 0.0:
		info_label.text = _msg
		info_label.add_theme_color_override("font_color", Color("9fc7e0"))
	elif warning != "":
		info_label.text = warning
		info_label.add_theme_color_override("font_color",
			Color("ff7a7a") if tank.dirt_level() >= Data.FILTHY_AT or tank.death_countdown() >= 0.0 else Color("ffcf5c"))
	elif compact:
		# Small windows have no goal in the top bar (just the line), so say it here.
		info_label.text = "" if goal.is_empty() else "next: %s  $%s" % [goal.name, Data.fmt(goal.cost - money)]
		info_label.add_theme_color_override("font_color", Color("a9c6da"))
	else:
		info_label.text = ""
	# Whatever doesn't fit gets "..."; hover the line to read all of it.
	info_label.tooltip_text = info_label.text
	undo_button.visible = _undo_time > 0.0 and not _undo.is_empty()
	clean_button.visible = settings.values.dirt and (tank.clean_mode or tank.dirt_level() >= 0.05)
	if tank.clean_mode:
		clean_button.text = "done %d%%" % dirt_pct if compact else "done"
	else:
		clean_button.text = ("clean %d%%" if not compact else "%d%%") % dirt_pct
	if tank.dirt_level() >= Data.SICK_AT and not tank.clean_mode:
		clean_button.add_theme_color_override("font_color", Color("ffcf5c") if tank.dirt_level() < Data.FILTHY_AT else Color("ff7a7a"))
	else:
		clean_button.remove_theme_color_override("font_color")

	if fish_card.visible:
		var cf = fish_card.fish
		if cf == null or not tank.fishes.has(cf):
			fish_card.close()
		else:
			_update_fish_card(cf)

	if fish_list.visible:
		_refresh_fish_list()
	if pearl_card.visible:
		_refresh_pearls()
	if fishdex_card.visible:
		_refresh_fishdex()

	if tip_box.visible:
		tip_label.custom_minimum_size.x = min(520.0, size.x - (36.0 if compact else 80.0))
		var y := top_bar.get_global_rect().end.y + (6.0 if compact else 30.0)
		tip_box.offset_top = y
		tip_box.offset_bottom = y

	_refresh_shop(rate)
	if compact and shop_popup.visible:
		_fit_popups()


func _update_fish_card(cf) -> void:
	var med := "use 1 medicine (you have %d)" % medicine if medicine > 0 else "buy medicine $%s" % Data.fmt(medicine_cost())
	if cf.dead and cf.skeleton:
		fish_card.update_stats("Too late to revive: just bones now.\nBones make the tank dirty faster.", "Flush")
		return
	if cf.dead:
		var left := int(ceil(cf.revive_left))
		var why := ""
		if tank.dirt_level() >= Data.SICK_AT:
			why = "\nClean the tank below %d%% to revive it." % int(Data.SICK_AT * 100)
		fish_card.update_stats("Died from dirty water.\nRevive within %d:%02d (game time).\nComes back one level lower.%s" % [
			left / 60, left % 60, why], "Flush  +$%s" % Data.fmt(floor(sell_value(cf) * Data.FLUSH_REFUND)),
			"Revive", "Revive with Fish Medicine: " + med)
		return
	var bars := int(round((1.0 - cf.hunger) * 10.0))
	var lv_txt := "MAX" if cf.level >= Data.MAX_LEVEL else "%d   (xp %d/%d)" % [cf.level, cf.xp, Data.xp_needed(cf.level)]
	var status := ""
	if cf.sick:
		status = "\nSick: slow, no XP, half the good from food."
	elif cf.weak > 0.0:
		status = "\nStill weak: no coins for %ds." % int(ceil(cf.weak))
	status += _species_note(cf.species, "\n")
	if Data.food_of(cf.species) == "pat":
		if cf.super_time > 0.0:
			status += "\nSUPER HAPPY! Coins twice as often for %ds." % int(ceil(cf.super_time))
		elif cf.super_cd > 0.0:
			status += "\nCan get super happy again in %s." % Data.fmt_time(cf.super_cd)
		else:
			status += "\nWhen it's fully happy, keep patting it..."
	fish_card.update_stats("Level  %s\n%s [%s%s]\nDrops  $%s every %ss%s" % [
		lv_txt, "Happy " if Data.food_of(cf.species) == "pat" else "Food  ", "#".repeat(bars), "-".repeat(10 - bars), Data.fmt(tank.fish_value(cf)),
		str(Data.SPECIES[cf.species].interval), status], "Sell for $%s" % Data.fmt(sell_value(cf)),
		"Cure" if cf.sick else "", "Cure with Fish Medicine: " + med)


# The most urgent thing about dirty water, for the info line.
func _dirt_warning() -> String:
	if not settings.values.dirt:
		return ""
	var pct := int(round(tank.dirt_level() * 100.0))
	var t: float = tank.death_countdown()
	if t >= 0.0 and t < 120.0:
		return "A fish will die in %d:%02d! Clean the tank (W)." % [int(t) / 60, int(t) % 60]
	if tank.dirt_level() >= Data.FILTHY_AT:
		return ("Filthy %d%%! Fish losing levels. W" if compact else "The tank is filthy (%d%%): sick fish are losing levels. Press W to clean.") % pct
	if tank.dirt_level() >= Data.SICK_AT:
		return ("Dirty %d%%: fish get sick. W" if compact else "The tank is dirty (%d%%): fish are getting sick. Press W to clean.") % pct
	return ""


func _refresh_shop(rate: float) -> void:
	var full: bool = tank.room_used() >= capacity()
	for j in fish_buttons.size():
		var b: Button = fish_buttons[j]
		var i: int = Data.SHOP_ORDER[j]
		var sp: Dictionary = Data.SPECIES[i]
		var plan := _fish_bulk(i)
		var cost: float = plan[1]
		var pos := Data.CHAIN.find(i)
		if pos < 0:
			b.visible = _species_known(i) and (settings.values.dirt or not sp.get("cleaner", false))
		var need := Data.needs_moves(i)
		if need > 0:
			# Prestige fish: hidden until you've moved once; the next locked one
			# shows how many moves it takes.
			b.visible = moves >= need or (moves > 0 and need == _next_prestige_fish_moves())
			if moves < need:
				_set_row(b, "?", Color("8aa8bf"), "???", "comes after %d moves" % need, "%d moves" % need, true)
				b.tooltip_text = "A new kind of fish, only for tanks you've moved to %d times (O)." % need
				b.disabled = true
				_mark_affordable(b)
				continue
		# The pop-up shop uses short labels so 2-3 buttons fit per row;
		# the tooltip has the full details.
		if pos >= 0:
			b.visible = pos <= unlocked + 1    # only the next fish to discover shows as ???
		if pos > unlocked:
			var prev: String = Data.SPECIES[Data.CHAIN[pos - 1]].name
			_set_row(b, "?", Color("8aa8bf"), "???", "buy a %s to discover" % prev, "$" + Data.fmt(fish_cost(i)), true)
			b.tooltip_text = "Buy a %s to discover this one." % prev
			b.disabled = true
		else:
			var coin: float = max(1.0, round(float(sp.value) * coin_mult()))
			var own := owned(i)
			var title: String = sp.name
			if not wide and own > 0:
				title = "%s x%d" % [sp.name, own]
			_set_row(b, sp.icon, sp.color, title, "x%d \u00b7 $%s/s each" % [own, _fmt_rate(coin / float(sp.interval))],
				_price_text(plan[0], plan[1]))
			b.tooltip_text = "%s%s\nIncome  +$%s/s   (a $%s coin every %ss)%s\nYou own %d.%s" % [
				sp.name, _key_text(i), _fmt_rate(coin / float(sp.interval)), Data.fmt(coin), str(sp.interval),
				_species_note(i, "\n"), own, "\nThe tank is full." if full else ""]
			b.disabled = plan[0] == 0 or money < cost or full
		_mark_affordable(b)

	for key in upgrade_buttons:
		var b: Button = upgrade_buttons[key]
		var u: Dictionary = Data.UPGRADES[key]
		var lv: int = upgrades[key]
		b.visible = true          # the checks below hide what doesn't apply
		b.tooltip_text = _upgrade_tooltip(key, rate)
		var label: String = u.short if compact else _plain_name(u.name)
		var icon: String = UPGRADE_ICONS.get(key, "+")
		var many := int(u.max) > 1
		if not wide and many:
			label += " %d" % lv
		if lv >= int(u.max):
			_set_row(b, icon, Color("8aa8bf"), label, "maxed", "MAX")
			b.disabled = true
		else:
			var plan := _upgrade_bulk(key)
			var sub := "level %d of %d" % [lv, int(u.max)] if many else ""
			if key in ["minerals", "weed", "castle", "reef"]:
				var after := upgrades.duplicate()
				after[key] = lv + 1
				var gain := rate * (coin_mult(after) / coin_mult() - 1.0)
				sub += ("" if sub == "" else " \u00b7 ") + "+$%s/s" % _fmt_rate(gain)
			_set_row(b, icon, Color("7fb8d9"), label, sub, _price_text(plan[0], plan[1]))
			b.disabled = plan[0] == 0 or money < plan[1]
		_mark_affordable(b)
	_set_row(medicine_button, "+", Color("ff8f8f"), "Medicine (%d)" % medicine if not wide else "Fish medicine",
		"you have %d" % medicine, "$" + Data.fmt(medicine_cost()))
	medicine_button.tooltip_text = "Revives a dead fish (within %d min) or cures a sick one.\nRight-click the fish to use it. You have %d." % [
		int(Data.REVIVE_WINDOW / 60.0), medicine]
	medicine_button.disabled = money < medicine_cost() or medicine >= MAX_MEDICINE
	_mark_affordable(medicine_button)
	_refresh_food()
	for key in ["sponge", "filter", "uv", "hatchery", "reef", "diver"]:
		upgrade_buttons[key].visible = _upgrade_shown(key)
	pearl_button.visible = _pearls_known()
	var gain := Data.pearls_for(run_earned, upgrades.diver)
	pearl_button.text = "Open pearls (O)"
	pearl_button.tooltip_text = "Spend pearls on perks that last forever, or move to a new tank for more pearls."
	pearl_button.disabled = false
	pearl_info_label.text = ("%d pearls. Moving now: +%d." % [pearls, gain]) if gain > 0 else (
		"%d pearls. First pearl at $%s earned in this tank." % [pearls, Data.fmt(Data.next_pearl_at(run_earned))])
	# Maxed upgrades step aside into one line.
	var maxed := []
	for key in upgrade_buttons:
		var b: Button = upgrade_buttons[key]
		if b.visible and upgrades[key] >= int(Data.UPGRADES[key].max):
			b.visible = false
			maxed.append(String(Data.UPGRADES[key].short))
	maxed_label.text = "Maxed: " + ", ".join(maxed)
	maxed_label.visible = not maxed.is_empty()
	medicine_button.visible = settings.values.dirt
	_sync_rows()
	for g in upgrade_groups:
		var any := false
		for c in g[1].get_children():
			any = any or c.visible
		g[0].visible = any
		g[1].visible = any
	var room: int = tank.room_used()
	tank_full_label.text = ("Full (%d/%d): sell a fish or get Tank+" if compact else "The tank is full (%d/%d): sell a fish, or buy a Bigger tank in Upgrades.") % [room, capacity()]
	tank_full_label.visible = room >= capacity()
	buy_mode_button.text = "buy " + _buy_mode_text()
	var buys := shop_tab == "fish" or shop_tab == "upgrades"
	buy_mode_button.visible = buys
	fish_section_label.text = "Keys 1-9 and 0 buy fish." if shop_tab == "fish" else "Shift-click: buy max."
	shop_head.visible = buys and not compact
	_refresh_tabs()


func _refresh_food() -> void:
	var cap := food_cap()
	var any := false
	for k in Data.PAID_FOODS:
		var b: Button = food_buttons[k]
		var fd: Dictionary = Data.FOODS[k]
		b.visible = food_seen.has(k)
		any = any or b.visible
		var have := int(tank.food_stock.get(k, 0))
		var n := mini(int(fd.pack), cap - have)
		var each := food_price(k)
		_set_row(b, fd.glyph, fd.color, "%s (%d)" % [fd.name, have] if not wide else "%s x%d" % [fd.name, fd.pack],
			"%d in stock, for %s" % [have, _eaters_of(k)], "$" + Data.fmt(each * (n if n > 0 else int(fd.pack))))
		b.tooltip_text = "%s %s: the only food %s eat.\nA pack of %d, $%s each.\nIn stock: %d / %d%s" % [
			fd.name, fd.glyph, _eaters_of(k), fd.pack, Data.fmt(each), have, cap,
			"\nFull: a Food hopper stores more." if n <= 0 else ""]
		b.disabled = n <= 0 or money < each * n
		_mark_affordable(b)
	var tp := treat_price()
	for t in treat_buttons:
		var b: Button = treat_buttons[t]
		b.visible = any
		if t == "gourmet":
			_set_row(b, "&", Color("e8c26a"), "Gourmet" if compact else "Gourmet treat",
				("2x XP, %s left" % Data.fmt_time(tank.gourmet_time)) if tank.gourmet_time > 0.0 else "2x XP for %d min" % int(Data.GOURMET_TIME / 60.0),
				"$" + Data.fmt(tp))
			b.tooltip_text = "Double XP from food and pats for %d minutes.%s" % [int(Data.GOURMET_TIME / 60.0),
				"\nActive: %s left." % Data.fmt_time(tank.gourmet_time) if tank.gourmet_time > 0.0 else ""]
		else:
			_set_row(b, "$", Color("ffd84d"), "Golden" if compact else "Golden flakes",
				("coins x%s, %s left" % [str(Data.GOLDEN_BONUS), Data.fmt_time(tank.golden_time)]) if tank.golden_time > 0.0 else "coins x%s for %d min" % [str(Data.GOLDEN_BONUS), int(Data.GOLDEN_TIME / 60.0)],
				"$" + Data.fmt(tp))
			b.tooltip_text = "Coins are worth x%s for %d minutes.%s" % [str(Data.GOLDEN_BONUS), int(Data.GOLDEN_TIME / 60.0),
				"\nActive: %s left." % Data.fmt_time(tank.golden_time) if tank.golden_time > 0.0 else ""]
		b.disabled = money < tp
		_mark_affordable(b)
	food_flow.visible = any
	# The food bar: what a click drops, and what's in stock.
	food_button.visible = any
	if any:
		if not _food_choices().has(tank.food_choice):
			tank.food_choice = "auto"
		var parts := []
		for k in Data.PAID_FOODS:
			if food_seen.has(k):
				parts.append("%s%d" % [Data.FOODS[k].glyph, int(tank.food_stock.get(k, 0))])
		var choice: String = "auto" if tank.food_choice == "auto" else String(Data.FOODS[tank.food_choice].glyph)
		food_button.text = ("%s %s" if compact else "food: %s  %s") % [choice, " ".join(parts)]


func _upgrade_tooltip(key: String, rate: float) -> String:
	var lv: int = upgrades[key]
	var maxed: bool = lv >= int(Data.UPGRADES[key].max)
	var after := upgrades.duplicate()
	after[key] = lv + 1
	var gain := rate * (coin_mult(after) / coin_mult() - 1.0)
	match key:
		"snail":
			return "A snail looks after its own stretch of sand and collects the coins there.\nYou have %d." % lv
		"feeder":
			var now := "off" if lv == 0 else "every %ds" % int(Data.FEEDER_INTERVAL[lv])
			if maxed:
				return "Drops food when fish get hungry.\nNow: %s (max)" % now
			return "Drops food when fish get hungry.\nNow: %s  ->  every %ds" % [now, int(Data.FEEDER_INTERVAL[lv + 1])]
		"sponge":
			var desc: String = Data.UPGRADES[key].desc
			var line := func(l: int) -> String:
				return "+%d%% reach, +%d%% strength, holds +%d%%" % [
					int(round(Data.SPONGE_REACH_PER_LV * l * 100.0)), int(round(Data.SPONGE_POWER_PER_LV * l * 100.0)),
					int(round(Data.SPONGE_HOLD_PER_LV * l * 100.0))]
			if maxed:
				return "%s\nNow: %s (max)" % [desc, line.call(lv)]
			return "%s\nNow: %s\nNext: %s" % [desc, line.call(lv) if lv > 0 else "the plain sponge", line.call(lv + 1)]
		"hopper":
			if maxed:
				return "Stores %d of each food (max)." % food_cap()
			return "Stores more food:  %d  ->  %d of each kind." % [food_cap(), int(Data.FOOD_CAP[lv + 1])]
		"filter", "uv":
			var now := int(round(Data.dirt_slowdown(upgrades) * 100.0))
			var after_pct := int(round(Data.dirt_slowdown(after) * 100.0))
			return "%s\nDirt builds up %d%% slower now%s (all together at most 50%%)." % [Data.UPGRADES[key].desc, now,
				"" if maxed else " -> %d%%" % after_pct]
		"hatchery":
			var every := func(l: int) -> String:
				return "a fry every %ds" % int(round(Data.HATCH_SECONDS / float(l)))
			var desc: String = Data.UPGRADES[key].desc
			if maxed:
				return "%s\nNow: %s (max)" % [desc, every.call(lv)]
			return "%s\nNow: %s  ->  %s" % [desc, "off" if lv == 0 else every.call(lv), every.call(lv + 1)]
		"tank":
			if maxed:
				return "Room for %d fish (max)." % capacity()
			return "Room for 2 more fish:  %d  ->  %d" % [capacity(), capacity() + 2]
		_:
			var desc: String = Data.UPGRADES[key].desc
			if maxed:
				return desc
			return "%s\nIncome  +$%s/s" % [desc, _fmt_rate(gain)]


func _fmt_rate(r: float) -> String:
	return "%.1f" % r if r < 100.0 else Data.fmt(r)


# In the pop-up shop every style keeps the tight padding.
# Prices you can afford are solid green pills with dark text; the rest
# stay dark. Only shop rows use this.
func _mark_affordable(b: Button) -> void:
	var look: Dictionary = _pill_btn if b.disabled else _afford_pill
	for state in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(state, look[state])
	if b.disabled:
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.remove_theme_color_override(c)
	else:
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(c, Color("052e1e"))


# ---------------------------------------------------------------- save / load

func _save_game() -> void:
	if tank == null:
		return
	var data := {
		"v": 1,
		"money": money,
		"lifetime": lifetime,
		"unlocked": unlocked,
		"chain": Data.CHAIN_VERSION,
		"pearls": pearls,
		"perks": perks,
		"moves": moves,
		"dex": dex,
		"visitors_seen": visitors_seen,
		"run_earned": run_earned,
		"upgrades": upgrades,
		"fish": tank.serialize_fish(),
		"tips": tips_seen.keys(),
		"stats": stats,
		"medicine": medicine,
		"food": tank.food_stock,
		"food_seen": food_seen.keys(),
		"treats": {"gourmet": tank.gourmet_time, "golden": tank.golden_time, "blessing": tank.blessing_time},
		"dirt": tank.dirt.serialize(),
		"time": Time.get_unix_time_from_system(),
	}
	stats.food += tank.player_food
	tank.player_food = 0
	data.stats = stats
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))


func _load_game(skip_offline := false) -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(d) != TYPE_DICTIONARY:
		return false
	money = float(d.get("money", Data.START_MONEY))
	lifetime = float(d.get("lifetime", 0.0))
	# Saves from before prestige: everything earned so far counts toward the
	# first move.
	run_earned = float(d.get("run_earned", lifetime))
	pearls = maxi(0, int(d.get("pearls", 0)))
	moves = maxi(0, int(d.get("moves", 0)))
	var pk = d.get("perks", {})
	for k in Data.PERK_ORDER:
		perks[k] = clampi(int(pk.get(k, 0)), 0, Data.perk_max(k)) if typeof(pk) == TYPE_DICTIONARY else 0
	unlocked = int(d.get("unlocked", 1))
	if int(d.get("chain", 1)) < Data.CHAIN_VERSION:
		# Older saves count along the old unlock order: find the same fish
		# in the new one.
		var old_pos := clampi(unlocked, 0, Data.OLD_CHAIN.size() - 1)
		unlocked = Data.CHAIN.find(Data.OLD_CHAIN[old_pos])
	unlocked = clampi(unlocked, 1, Data.CHAIN.size() - 1)
	var ups = d.get("upgrades", {})
	# v0.3.0 had algae eaters as an upgrade ("pleco"); now they're fish.
	var old_plecos := clampi(int(ups.get("pleco", 0)), 0, 3) if typeof(ups) == TYPE_DICTIONARY else 0
	if typeof(ups) == TYPE_DICTIONARY:
		for k in ups:
			if upgrades.has(k):
				upgrades[k] = clampi(int(ups[k]), 0, int(Data.UPGRADES[k].max))
	var st = d.get("stats", null)
	if typeof(st) == TYPE_DICTIONARY:
		for k in st:
			if stats.has(k):
				stats[k] = st[k]
	var tips = d.get("tips", null)
	if typeof(tips) == TYPE_ARRAY:
		for t in tips:
			tips_seen["axolotl" if String(t) == "\u0064\u0061\u0077\u0061" else String(t)] = true   # renamed tip
	elif lifetime > 1000.0:
		# An older save from someone who clearly knows the basics already.
		for t in ["coin", "food", "buy", "snail"]:
			tips_seen[t] = true
	_apply_upgrades()
	var fish_list = d.get("fish", [])
	if typeof(fish_list) == TYPE_ARRAY:
		for fd in fish_list:
			var s := int(fd.get("s", 0))
			if s >= 0 and s < Data.SPECIES.size():
				var f = tank.add_fish(s, clampi(int(fd.get("lv", 0)), 0, Data.MAX_LEVEL), int(fd.get("xp", 0)), float(fd.get("hg", 0.2)))
				f.nickname = String(fd.get("n", "")).left(16)
				f.sick = bool(fd.get("sick", false))
				var fv := String(fd.get("v", ""))
				f.variant = fv if Data.VARIANTS.has(fv) else ""
				if fd.has("dead"):
					f.dead = true
					f.revive_left = clampf(float(fd.dead), 0.0, Data.REVIVE_WINDOW)
					f.skeleton = bool(fd.get("bones", false)) or f.revive_left <= 0.0
					f.pos.y = 2.0
	if tank.living() == 0:
		tank.add_fish(0, 0, 0, 0.3)
	_load_dex(d)
	_convert_old_plecos(old_plecos)
	_load_food(d)
	# Owning a fish reveals the next one (e.g. the Jellyfish for shark owners).
	for f in tank.fishes:
		var pos := Data.CHAIN.find(f.species)
		if pos >= 0:
			unlocked = maxi(unlocked, mini(pos + 1, Data.CHAIN.size() - 1))
	medicine = clampi(int(d.get("medicine", 0)), 0, MAX_MEDICINE)
	tank.dirt.load_from(d.get("dirt", null))
	_save_predates_dirt = not d.has("dirt")

	var away := Time.get_unix_time_from_system() - float(d.get("time", Time.get_unix_time_from_system()))
	if skip_offline:
		_say("Save loaded.")
	elif away > 30.0:
		_offline_earnings(away)
	else:
		_say("Welcome back!")
	return true


func _load_food(d: Dictionary) -> void:
	var cap := food_cap()
	var stock = d.get("food", null)
	for k in Data.PAID_FOODS:
		tank.food_stock[k] = clampi(int(stock.get(k, 0)), 0, cap) if typeof(stock) == TYPE_DICTIONARY else 0
	food_seen.clear()
	var seen = d.get("food_seen", null)
	if typeof(seen) == TYPE_ARRAY:
		for k in seen:
			if Data.PAID_FOODS.has(String(k)):
				food_seen[String(k)] = true
	_save_predates_food = typeof(stock) != TYPE_DICTIONARY
	if _save_predates_food:
		# A save from before food was sold: two free packs of each food you need.
		for f in tank.fishes:
			var k := Data.food_of(f.species)
			if Data.PAID_FOODS.has(k) and not food_seen.has(k):
				food_seen[k] = true
				tank.food_stock[k] = mini(cap, 2 * int(Data.FOODS[k].pack))
	var tr = d.get("treats", {})
	if typeof(tr) == TYPE_DICTIONARY:
		tank.gourmet_time = clampf(float(tr.get("gourmet", 0.0)), 0.0, Data.GOURMET_TIME * 3.0)
		tank.golden_time = clampf(float(tr.get("golden", 0.0)), 0.0, Data.GOLDEN_TIME * 3.0)
		tank.blessing_time = clampf(float(tr.get("blessing", 0.0)), 0.0, Data.BLESSING_TIME * 2.0)


# Old algae eater upgrades become algae eater fish. Levels that don't fit
# in the tank are refunded at what they cost.
func _convert_old_plecos(n: int) -> void:
	if n <= 0:
		return
	var added := 0
	var refund := 0.0
	for k in n:
		if tank.room_used() < capacity():
			tank.add_fish(Data.ALGAE_EATER, 0, 0, 0.2)
			added += 1
		else:
			refund += floor(400.0 * pow(3.0, k))
	money += refund
	var msg := "Algae eaters are fish now: %d joined your tank." % added if added > 0 else ""
	if refund > 0.0:
		msg += (" " if msg != "" else "") + "No room for %d, so you got $%s back." % [n - added, Data.fmt(refund)]
	_queue_card("Algae eaters", msg + "\nThey graze grime off the glass, and the grime feeds them.")


func _offline_earnings(secs: float) -> void:
	secs = min(secs, Data.OFFLINE_CAP_SECONDS)
	# Without a snail most coins vanish before you get back.
	var collect := 0.85 if upgrades.snail > 0 else 0.15
	# Grime keeps building while you're away, but only up to a point, and
	# nothing gets sick or dies while the game is closed.
	var dirt_before: float = tank.dirt_level()
	# Saves from before dirt existed start with clean glass.
	if settings.values.dirt and not _save_predates_dirt:
		tank.dirt.rate_mult = 1.0 - Data.dirt_slowdown(upgrades)
		tank.dirt.grow_offline(secs, Data.OFFLINE_DIRT_CAP)
	var dirt_after: float = tank.dirt_level()
	var dirt_mult := (Data.dirt_penalty(dirt_before) + Data.dirt_penalty(dirt_after)) * 0.5 if settings.values.dirt else 1.0
	var earned := 0.0
	# The feeder feeds from your stock while you're away: share out what
	# there is between the fish that eat each food.
	var need := {}
	# Time away from before food was sold counts as fed for free.
	if upgrades.feeder > 0 and not _save_predates_food:
		for f in tank.fishes:
			var k := Data.food_of(f.species)
			if not f.dead and Data.PAID_FOODS.has(k):
				need[k] = float(need.get(k, 0.0)) + secs / Data.MEAL_SECONDS
	var share := {}
	var used := {}
	for k in need:
		var have := float(tank.food_stock.get(k, 0))
		share[k] = clampf(have / maxf(1.0, float(need[k])), 0.0, 1.0)
		used[k] = int(minf(have, ceilf(float(need[k]))))
		tank.food_stock[k] = int(have) - used[k]
	# Sharks eat what the hatchery hatches while you're away.
	var sharks := 0
	for f in tank.fishes:
		if not f.dead and tank.is_hunter(f):
			sharks += 1
	var shark_fed := 0.0
	if sharks > 0 and upgrades.hatchery > 0:
		var hatched := float(upgrades.hatchery) / Data.HATCH_SECONDS
		shark_fed = clampf(hatched / (float(sharks) / Data.SHARK_MEAL_SECONDS), 0.0, 1.0)
	var hungry_kinds := {}
	for f in tank.fishes:
		if f.dead:
			continue
		var k := Data.food_of(f.species)
		var full_for := maxf(0.0, (1.0 - f.hunger) * Data.hunger_time(f.species))
		var fed := 0.0           # share of the time after that the fish was fed
		if k == "flakes" or (_save_predates_food and Data.PAID_FOODS.has(k)):
			fed = 1.0 if upgrades.feeder > 0 else 0.0
		elif k == "algae":
			fed = 1.0 if dirt_after >= 0.1 or not settings.values.dirt else 0.0
		elif share.has(k):
			fed = share[k]
			if fed < 1.0:
				hungry_kinds[k] = true
		elif k == "pat":
			# Nobody pats it while the game is closed: it gets lonely, but it
			# keeps making half its coins.
			fed = 0.5
		elif k == "guppies":
			fed = shark_fed
		var active := minf(secs, full_for + fed * maxf(0.0, secs - full_for))
		if fed < 1.0:
			f.hunger = min(1.0, f.hunger + secs / Data.hunger_time(f.species))
		earned += tank.fish_value(f) / float(Data.SPECIES[f.species].interval) * active
	# fish_value already counts today's dirt; use the average over the time away.
	earned = floor(earned * collect * dirt_mult / maxf(0.01, tank.water_mult()))
	money += earned
	lifetime += earned
	run_earned += earned
	stats.earned_offline += earned
	if earned <= 0.0:
		_say("Welcome back! You were away %s." % Data.fmt_time(secs))
		return
	var lines := ["You were gone %s." % Data.fmt_time(secs), "Your fish made  $%s" % Data.fmt(earned)]
	if upgrades.snail == 0:
		lines.append(("" if compact else "\n") + "(A snail would have collected a lot more of it.)")
	if upgrades.feeder == 0:
		lines.append("Your fish are hungry: click the water to feed them.")
	var used_txt := []
	for k in used:
		if used[k] > 0:
			used_txt.append("%d %s" % [used[k], String(Data.FOODS[k].name).to_lower()])
	if not used_txt.is_empty():
		lines.append("The feeder used %s." % ", ".join(used_txt))
	for k in hungry_kinds:
		lines.append("Out of %s: the %s went hungry." % [String(Data.FOODS[k].name).to_lower(), _eaters_of(k)])
	if dirt_after - dirt_before > 0.05:
		lines.append("The tank got dirtier: %d%% now. Press W to clean." % int(round(dirt_after * 100.0)))
	_fit_popups()
	_queue_card("While you were away", "\n".join(lines))
	_say("You were away %s. Your fish made $%s." % [Data.fmt_time(secs), Data.fmt(earned)])


# ---------------------------------------------------------------- fish list

func _refresh_fish_list() -> void:
	var sorted: Array = tank.fishes.duplicate()
	sorted.sort_custom(func(a, b): return tank.fish_value(a) > tank.fish_value(b))
	var rows := []
	for f in sorted:
		if f.fry:
			continue
		var sp: Dictionary = Data.SPECIES[f.species]
		var bars := int(round((1.0 - f.hunger) * 6.0))
		var mark := "  !" if f.hunger >= 1.0 else ("  ?" if f.hunger > 0.7 else "")
		if f.sick:
			mark += "  sick"
		if f.dead:
			mark = "  bones" if f.skeleton else "  DEAD %d:%02d" % [int(ceil(f.revive_left)) / 60, int(ceil(f.revive_left)) % 60]
		rows.append({
			"fish": f,
			"color": sp.color,
			"text": "%s  %s  lv%s  [%s%s]  $%s%s" % [sp.icon, fish_title(f),
				"MAX" if f.level >= Data.MAX_LEVEL else str(f.level),
				"#".repeat(bars), "-".repeat(6 - bars), Data.fmt(tank.fish_value(f)), mark],
		})
	fish_list.update_rows("Your fish  %d/%d" % [tank.room_used(), capacity()], rows)


# ---------------------------------------------------------------- stats

func _default_stats() -> Dictionary:
	return {
		"earned_you": 0.0, "earned_snails": 0.0, "earned_offline": 0.0,
		"coins_you": 0, "coins_snails": 0,
		"fish_bought": 0, "fish_sold": 0, "food": 0,
		"fish_died": 0, "fish_revived": 0, "fish_flushed": 0, "spotless": 0, "fish_eaten": 0, "visitors": 0,
		"play_seconds": 0.0, "best_money": 0.0,
		"started": Time.get_unix_time_from_system(),
	}


func _show_stats() -> void:
	settings_panel.visible = false
	var d := Time.get_datetime_dict_from_unix_time(int(stats.started))
	var best = null
	for f in tank.fishes:
		if f.dead:
			continue
		if best == null or f.level > best.level or (f.level == best.level and tank.fish_value(f) > tank.fish_value(best)):
			best = f
	var row := func(label: String, value: String) -> String:
		return label.rpad(15) + value
	var lines := [
		row.call("Playing since", "%d %s %d" % [d.day, MONTHS[d.month - 1], d.year]),
		row.call("Time played", Data.fmt_time(stats.play_seconds)),
		row.call("Total earned", "$" + Data.fmt(lifetime)),
		row.call("  by you", "$" + Data.fmt(stats.earned_you)),
		row.call("  by snails", "$" + Data.fmt(stats.earned_snails)),
		row.call("  while away", "$" + Data.fmt(stats.earned_offline)),
		row.call("This tank", "$" + Data.fmt(run_earned)),
		row.call("Pearls", "%d  (moves: %d)" % [pearls, moves]),
		row.call("Coins clicked", str(int(stats.coins_you))),
		row.call("Snail coins", str(int(stats.coins_snails))),
		row.call("Most money", "$" + Data.fmt(stats.best_money)),
		row.call("Fish bought", str(int(stats.fish_bought))),
		row.call("Fish sold", str(int(stats.fish_sold))),
		row.call("Food dropped", str(int(stats.food) + tank.player_food)),
		row.call("Spotless cleans", str(int(stats.spotless))),
		row.call("Fish lost", str(int(stats.fish_died))),
		row.call("  revived", str(int(stats.fish_revived))),
		row.call("  flushed", str(int(stats.fish_flushed))),
		row.call("Guppies eaten", str(int(stats.get("fish_eaten", 0)))),
		row.call("Visitors caught", str(int(stats.get("visitors", 0)))),
		row.call("Fishdex", "%d / %d" % [dex_count(), dex_total()]),
		row.call("Best fish", "" if best == null else "%s, lv %d" % [fish_title(best), best.level]),
	]
	_fit_popups()
	info_card.open("Stats", "\n".join(lines), "Close", true)


# ---------------------------------------------------------------- backups, export, import

func _backup_save(tag: String) -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var dir := ProjectSettings.globalize_path(BACKUP_DIR)
	DirAccess.make_dir_recursive_absolute(dir)
	# Quick restarts shouldn't push older, more useful backups out of the folder.
	if tag == "start":
		for n in DirAccess.get_files_at(dir):
			var age := Time.get_unix_time_from_system() - FileAccess.get_modified_time("%s/%s" % [dir, n])
			if age < 600.0:
				return
	var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	DirAccess.copy_absolute(ProjectSettings.globalize_path(SAVE_PATH), "%s/save_%s_%s.json" % [dir, stamp, tag])
	# Keep only the newest few. Names start with the date, so sorting is by age.
	var files := Array(DirAccess.get_files_at(dir)).filter(func(n): return n.begins_with("save_") and n.ends_with(".json"))
	files.sort()
	while files.size() > BACKUP_KEEP:
		DirAccess.remove_absolute("%s/%s" % [dir, files.pop_front()])


func _open_backups() -> void:
	var dir := ProjectSettings.globalize_path(BACKUP_DIR)
	DirAccess.make_dir_recursive_absolute(dir)
	OS.shell_open(dir)


func _open_save_dialog(export: bool) -> void:
	settings_panel.visible = false
	var dlg := FileDialog.new()
	dlg.use_native_dialog = true
	dlg.access = FileDialog.ACCESS_FILESYSTEM
	dlg.filters = PackedStringArray(["*.json ; fishy save"])
	if export:
		dlg.file_mode = FileDialog.FILE_MODE_SAVE_FILE
		dlg.title = "Export save"
		var d := Time.get_date_dict_from_system()
		dlg.current_file = "fishy-save-%04d-%02d-%02d.json" % [d.year, d.month, d.day]
		dlg.file_selected.connect(export_save)
	else:
		dlg.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		dlg.title = "Import save"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BACKUP_DIR))
		dlg.current_dir = ProjectSettings.globalize_path(BACKUP_DIR)
		dlg.file_selected.connect(import_save)
	dlg.file_selected.connect(func(_p): dlg.queue_free())
	dlg.canceled.connect(dlg.queue_free)
	add_child(dlg)
	dlg.popup_centered()


func export_save(path: String) -> bool:
	_save_game()
	var ok := DirAccess.copy_absolute(ProjectSettings.globalize_path(SAVE_PATH), path) == OK
	_say(("Exported your save to " + path.get_file()) if ok else "Couldn't export the save there.")
	return ok


func import_save(path: String) -> bool:
	var text := FileAccess.get_file_as_string(path)
	var d = JSON.parse_string(text)
	if typeof(d) != TYPE_DICTIONARY or typeof(d.get("fish", null)) != TYPE_ARRAY or not d.has("money"):
		_say("That file isn't a fishy save.")
		return false
	# Keep the current progress as a backup, then load the chosen one.
	_save_game()
	_backup_save("before-import")
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		_say("Couldn't import the save.")
		return false
	f.store_string(text)
	f.close()
	money = Data.START_MONEY
	lifetime = 0.0
	run_earned = 0.0
	pearls = 0
	moves = 0
	for k in perks:
		perks[k] = 0
	unlocked = 1
	for k in upgrades:
		upgrades[k] = 0
	tips_seen.clear()
	stats = _default_stats()
	_undo = {}
	medicine = 0
	food_seen.clear()
	_dirt_stage = 0
	tank.set_clean_mode(false)
	tank.reset()
	_load_game(true)
	_say("Imported " + path.get_file())
	_refresh()
	return true


# ---------------------------------------------------------------- info cards

# One card at a time: the next one opens when the current one closes.
func _queue_card(title: String, body: String, button := "Nice!", align_left := false) -> void:
	if info_card.visible:
		_card_queue.append([title, body, button, align_left])
		return
	_fit_popups()
	info_card.open(title, body, button, align_left)


func _next_card() -> void:
	if info_card.visible or _card_queue.is_empty():
		return
	var c: Array = _card_queue.pop_front()
	_queue_card.call_deferred(c[0], c[1], c[2], c[3])


# After an update, show what changed once. Brand new players skip it.
func _check_whats_new(returning: bool) -> void:
	var current: String = updater.current_version
	var seen: String = settings.values.seen_version
	if returning and (seen == "" or Changelog.newer(current, seen)):
		# Saves from before this note existed come from v0.2.0 or older.
		var since := seen if seen != "" else "0.2.0"
		var body := Changelog.text_since(since)
		if body != "":
			_queue_card("What's new in v%s" % current, body, "Nice!", true)
	if seen != current:
		settings.values.seen_version = current
		settings.save_file()


# ---------------------------------------------------------------- updates

func _check_for_update(manual: bool, periodic := false) -> void:
	_manual_update_check = manual
	_periodic_update_check = periodic
	if manual:
		_say("Checking for updates...")
	updater.check()


# Every few hours of running, look again. Real time, so a PC that slept
# through it checks once when it wakes up, not once per missed check.
func _timed_update_check() -> void:
	if not settings.values.update_check or not (OS.has_feature("template") or auto_check_in_debug):
		return
	var now := Time.get_unix_time_from_system()
	if now < _next_update_check:
		return
	_next_update_check = now + UPDATE_EVERY
	if updater.busy or update_card.visible:
		return
	_check_for_update(false, true)


func _on_update_found(info: Dictionary) -> void:
	var v := str(info.get("version", ""))
	# Already said "Later" to this one: just a quiet note, no card.
	if _periodic_update_check and v == _later_version:
		_say("fishy v%s is out. Update any time from Settings > Save." % v)
		return
	_found_version = v
	settings_panel.visible = false
	update_card.open(info, updater.current_version, updater.can_self_update())


# Save everything first, so the new version starts exactly where we are.
func _install_update() -> void:
	_save_game()
	_backup_save("before-update")
	_store_window()
	settings.save_file()
	if not updater.install():
		update_card.set_failed("couldn't replace the game file")
		return
	updater.restart()
	get_tree().quit()


# ---------------------------------------------------------------- start with Windows

# If the game moved (installed somewhere new, or the folder was moved),
# point Start with Windows at where it is now.
func _refresh_autostart_path() -> void:
	if settings.values.autostart and OS.has_feature("template"):
		_set_autostart(true)


# Registered under HKCU\...\Run, so it only affects this Windows user.
func _autostart_command() -> String:
	var exe := OS.get_executable_path().replace("/", "\\")
	if OS.has_feature("template"):
		return "\"%s\"" % exe
	# Running from the Godot editor binary: point it at this project.
	var project := ProjectSettings.globalize_path("res://").trim_suffix("/").replace("/", "\\")
	return "\"%s\" --path \"%s\"" % [exe, project]


func _autostart_enabled() -> bool:
	if OS.get_name() != "Windows":
		return false
	return OS.execute("reg", ["query", RUN_KEY, "/v", "fishy"]) == 0


func _set_autostart(on: bool) -> void:
	if OS.get_name() != "Windows":
		return
	if on:
		# reg.exe needs the quotes inside the value escaped, or paths with
		# spaces (C:\Users\Some Name\...) would break at login.
		var value := _autostart_command().replace("\"", "\\\"")
		OS.execute("reg", ["add", RUN_KEY, "/v", "fishy", "/t", "REG_SZ", "/d", value, "/f"])
	else:
		OS.execute("reg", ["delete", RUN_KEY, "/v", "fishy", "/f"])
