# Settings overlay. Builds its own widgets and reports changes through
# signals; the main scene owns the actual settings and applies them.
extends Control

signal changed(key: String, value)
signal snap_requested(corner: String)      # "left" | "right"
signal reset_requested
signal closed
signal help_requested
signal stats_requested
signal export_requested
signal import_requested
signal backups_requested
signal update_check_requested

const LAYOUTS := ["auto", "full", "compact"]
const LAYOUT_NAMES := ["Auto", "Full", "Compact"]
const FPS := [15, 30, 60]
const FPS_NAMES := ["15", "30", "60"]
const WIDGETS := ["tiny", "small", "normal"]
const WIDGET_NAMES := ["Tiny", "Small", "Normal"]
const SCALES := [0.8, 1.0, 1.25, 1.5]
const SCALE_NAMES := ["80%", "100%", "125%", "150%"]
const DAYNIGHT := ["clock", "day", "night"]
const RETRO_NAMES := ["Off", "Light", "Strong"]
const DAYNIGHT_NAMES := ["Clock", "Day", "Night"]
const SEASONS := ["north", "south", "off"]
const SEASON_NAMES := ["North", "South", "Off"]
const TABS := ["window", "look", "game", "save"]
const TAB_NAMES := {"window": "Window", "look": "Look", "game": "Game", "save": "Save"}
const TAB_TIPS := {
	"window": "Borderless, on top, widget size and snapping, tray and start with Windows.",
	"look": "Text size, water light, day and night, seasons, sound and frame rate.",
	"game": "Visitors and dirt.",
	"save": "Export, import, backups, reset, and updates.",
}

var _borderless: CheckButton
var _on_top: CheckButton
var _transparent: CheckButton
var _layout: OptionButton
var _fps: OptionButton
var _scale: OptionButton
var _widget: OptionButton
var _volume: HSlider
var _volume_label: Label
var _eco: CheckButton
var _tray: CheckButton
var _autostart: CheckButton
var _update_check: CheckButton
var _dirt: CheckButton
var _fish_death: CheckButton
var _water_fx: CheckButton
var _retro: OptionButton
var _visitors: CheckButton
var _daynight: OptionButton
var _seasons: OptionButton
var _reset_button: Button
var _reset_armed := 0.0
var _scroll: ScrollContainer
var _outer: VBoxContainer
var _tab_row: HBoxContainer
var _bottom: HBoxContainer
var _pages := {}                  # tab -> its page
var _tab_buttons := {}
var _tab := "window"              # open tab; stays the same next time settings opens
var tab_style: StyleBox           # the open tab (set by the main scene, same as the shop's)
var tab_style_tight: StyleBox


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var backdrop := ColorRect.new()
	backdrop.color = Color(0, 0, 0, 0.6)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			closed.emit())
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := PanelContainer.new()
	center.add_child(panel)
	_outer = VBoxContainer.new()
	_outer.add_theme_constant_override("separation", 8)
	panel.add_child(_outer)

	var title := Label.new()
	title.text = "Settings"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.theme_type_variation = "Title"
	_outer.add_child(title)

	# Tabs, like the shop: only the open one's page shows (Tab switches).
	_tab_row = HBoxContainer.new()
	_tab_row.add_theme_constant_override("separation", 4)
	_outer.add_child(_tab_row)
	for t in TABS:
		var b := _button(TAB_NAMES[t], func(): set_tab(t))
		b.tooltip_text = TAB_TIPS[t]
		_tab_buttons[t] = b
		_tab_row.add_child(b)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_outer.add_child(_scroll)
	var pages := VBoxContainer.new()
	_scroll.add_child(pages)
	for t in TABS:
		var pg := VBoxContainer.new()
		pg.add_theme_constant_override("separation", 8)
		pg.minimum_size_changed.connect(_fit)
		pages.add_child(pg)
		_pages[t] = pg
	resized.connect(_fit)
	visibility_changed.connect(_fit)

	# -- Window: how and where the window sits.
	var win: VBoxContainer = _pages.window
	_borderless = _check(win, "Borderless window", "No title bar. Drag the top bar to move, the corner grip to resize.", "borderless")
	_on_top = _check(win, "Always on top", "Keep the tank above other windows.", "on_top")
	_transparent = _check(win, "Transparent background", "Experimental: only the tank shows; your desktop shows around it.", "transparent")
	_layout = _option(win, "Layout", LAYOUT_NAMES)
	_layout.tooltip_text = "Auto switches to compact (pop-up shop) when the window is small."
	_layout.item_selected.connect(func(i): changed.emit("layout", LAYOUTS[i]))
	_widget = _option(win, "Widget size", WIDGET_NAMES)
	_widget.tooltip_text = "Tiny 360x240, Small 460x300, Normal 560x360.\nResizes the window now (keeping it in its corner) and is used by the snap buttons."
	_widget.item_selected.connect(func(i): changed.emit("widget", WIDGETS[i]))
	var snap := HBoxContainer.new()
	snap.add_theme_constant_override("separation", 6)
	var snap_label := Label.new()
	snap_label.text = "Snap to"
	snap_label.tooltip_text = "Move the widget to a bottom corner, just above the taskbar."
	snap_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	snap.add_child(snap_label)
	snap.add_child(_button("left", func(): snap_requested.emit("left")))
	snap.add_child(_button("right", func(): snap_requested.emit("right")))
	win.add_child(snap)
	_tray = _check(win, "Keep running when closed", "Closing minimizes instead of quitting, so your fish keep earning. Quit from the tray icon menu.", "tray")
	_autostart = _check(win, "Start with Windows", "Open the tank automatically when you log in to Windows.", "autostart")
	_autostart.visible = OS.get_name() == "Windows"

	# -- Look: what you see and hear, and how smoothly.
	var look: VBoxContainer = _pages.look
	_scale = _option(look, "Text size", SCALE_NAMES)
	_scale.tooltip_text = "Scales text, buttons and the tank together."
	_scale.item_selected.connect(func(i): changed.emit("ui_scale", SCALES[i]))
	_water_fx = _check(look, "Water light", "Light rays from the surface, deeper water and shimmering sand. Off saves a little battery.", "water_fx")
	_retro = _option(look, "Retro screen", RETRO_NAMES)
	_retro.tooltip_text = "An old TV look for the tank: a curved screen, scanlines and a soft glow.
Strong adds color fringing, phosphor stripes, grain, a rolling band and afterglow trails."
	_retro.item_selected.connect(func(i):
		if i > 0:
			changed.emit("retro_strength", "light" if i == 1 else "strong")
		changed.emit("retro", i > 0))
	_daynight = _option(look, "Day and night", DAYNIGHT_NAMES)
	_daynight.tooltip_text = "Clock: the tank follows your clock through dawn, day, dusk and night. Day or Night: always that.\nDay fish sleep at night; night fish earn more."
	_daynight.item_selected.connect(func(i): changed.emit("daynight", DAYNIGHT[i]))
	_seasons = _option(look, "Seasons", SEASON_NAMES)
	_seasons.tooltip_text = "Snow in winter, petals in spring, sun in summer, leaves in autumn, from your calendar.\nSouth flips them for the southern half of the world."
	_seasons.item_selected.connect(func(i): changed.emit("seasons", SEASONS[i]))
	var vol := HBoxContainer.new()
	vol.add_theme_constant_override("separation", 12)
	var vol_name := Label.new()
	vol_name.text = "Sound"
	vol_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vol.add_child(vol_name)
	_volume = HSlider.new()
	_volume.min_value = 0
	_volume.max_value = 100
	_volume.step = 5
	_volume.custom_minimum_size.x = 110
	_volume.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_volume.focus_mode = Control.FOCUS_NONE
	_volume.value_changed.connect(func(v):
		_volume_label.text = _vol_text(v)
		changed.emit("volume", int(v)))
	vol.add_child(_volume)
	_volume_label = Label.new()
	_volume_label.custom_minimum_size.x = 48
	vol.add_child(_volume_label)
	look.add_child(vol)
	_fps = _option(look, "Frame rate", FPS_NAMES)
	_fps.tooltip_text = "Frames per second. 15 saves the most battery."
	_fps.item_selected.connect(func(i): changed.emit("fps", FPS[i]))
	_eco = _check(look, "Battery saver", "Drop to 10 FPS while you're using another window.", "eco")

	# -- Game: what happens in the tank.
	var game: VBoxContainer = _pages.game
	_visitors = _check(game, "Visitors", "Now and then something rare swims by. Click it before it leaves for a gift.", "visitors")
	_dirt = _check(game, "Tank gets dirty", "Grime builds up on the glass; scrub it off in clean mode (W). Off: the tank stays spotless.", "dirt")
	_fish_death = _check(game, "Fish can die from dirt", "A tank left fully covered starts losing fish (you can revive them with medicine). Off: the worst is losing levels.", "fish_death")

	# -- Save: your progress, and updates.
	var sv: VBoxContainer = _pages.save
	var save_row := HFlowContainer.new()
	save_row.add_theme_constant_override("h_separation", 6)
	save_row.add_theme_constant_override("v_separation", 6)
	var export := _button("Export", func(): export_requested.emit())
	export.tooltip_text = "Save a copy of your progress anywhere (e.g. to move it to another PC)."
	save_row.add_child(export)
	var import := _button("Import", func(): import_requested.emit())
	import.tooltip_text = "Load progress from an exported save or an automatic backup."
	save_row.add_child(import)
	var backups := _button("Backups", func(): backups_requested.emit())
	backups.tooltip_text = "Open the folder with automatic backups (the last 10 are kept)."
	save_row.add_child(backups)
	_reset_button = _button("Reset save...", _on_reset)
	_reset_button.add_theme_color_override("font_color", Color("ff8a8a"))
	save_row.add_child(_reset_button)
	sv.add_child(save_row)
	var upd := HBoxContainer.new()
	upd.add_theme_constant_override("separation", 6)
	var ver := Label.new()
	ver.text = "Version %s" % ProjectSettings.get_setting("application/config/version", "?")
	ver.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	upd.add_child(ver)
	var check_now := _button("Check for update", func(): update_check_requested.emit())
	check_now.tooltip_text = "Look on GitHub for a newer version now."
	upd.add_child(check_now)
	sv.add_child(upd)
	_update_check = _check(sv, "Check for updates", "When the game opens and every 5 hours while it runs. Tells you when a new version is out; nothing is downloaded unless you click Update.", "update_check")

	# Always there, whatever tab is open.
	_bottom = HBoxContainer.new()
	var stats := _button("Stats", func(): stats_requested.emit())
	stats.tooltip_text = "Totals: coins earned, time played, best fish..."
	_bottom.add_child(stats)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bottom.add_child(spacer)
	var help := _button("Help", func(): help_requested.emit())
	help.tooltip_text = "How to play and all shortcuts (F1)"
	_bottom.add_child(help)
	_bottom.add_child(_button("Close", func(): closed.emit()))
	_outer.add_child(_bottom)
	set_tab(_tab)


func _process(dt: float) -> void:
	if _reset_armed > 0.0:
		_reset_armed -= dt
		if _reset_armed <= 0.0:
			_reset_button.text = "Reset save..."


# Size the panel to its content, but never bigger than the window:
# it scrolls when the window is too short (or, rarely, too narrow).
func _fit() -> void:
	if _pages.is_empty():
		return
	var want := maxf(_tab_row.get_combined_minimum_size().x, _bottom.get_combined_minimum_size().x)
	for t in TABS:
		var pg: Control = _pages[t]
		pg.custom_minimum_size.x = 0.0
		want = maxf(want, pg.get_combined_minimum_size().x + 14.0)
	var w := minf(maxf(want, 380.0), maxf(200.0, size.x - 48.0))
	_outer.custom_minimum_size.x = w
	var page: Control = _pages[_tab]
	page.custom_minimum_size.x = w - 14.0       # room for the scrollbar
	# Every tab gets the tallest page's height, so the panel (and its tab
	# row) doesn't jump around when you switch tabs.
	var tallest := 0.0
	for t in TABS:
		tallest = maxf(tallest, (_pages[t] as Control).get_combined_minimum_size().y)
	var chrome := _outer.get_combined_minimum_size().y - _scroll.custom_minimum_size.y
	_scroll.custom_minimum_size.y = minf(tallest, maxf(60.0, size.y - 48.0 - chrome))


func set_tab(t: String) -> void:
	_tab = t
	for k in TABS:
		_pages[k].visible = k == t
		var b: Button = _tab_buttons[k]
		var tight := size.x > 0.0 and size.x < 460.0
		for state in ["normal", "hover", "pressed"]:
			var st: StyleBox = tab_style_tight if tight else tab_style
			if k == t and st != null:
				b.add_theme_stylebox_override(state, st)
			else:
				b.remove_theme_stylebox_override(state)
		# The open tab is a light pill: dark text on it.
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			if k == t:
				b.add_theme_color_override(c, Color("070b14"))
			else:
				b.remove_theme_color_override(c)
	_scroll.scroll_vertical = 0
	_fit.call_deferred()


func next_tab() -> void:
	set_tab(TABS[(TABS.find(_tab) + 1) % TABS.size()])


# Show the current values without re-emitting change signals.
func sync(values: Dictionary) -> void:
	_borderless.set_pressed_no_signal(values.borderless)
	_on_top.set_pressed_no_signal(values.on_top)
	_transparent.set_pressed_no_signal(values.transparent)
	_layout.select(max(0, LAYOUTS.find(values.layout)))
	_fps.select(max(0, FPS.find(int(values.fps))))
	var si := 1
	for i in SCALES.size():
		if is_equal_approx(SCALES[i], float(values.ui_scale)):
			si = i
	_scale.select(si)
	_widget.select(max(0, WIDGETS.find(values.widget)))
	_volume.set_value_no_signal(int(values.volume))
	_volume_label.text = _vol_text(int(values.volume))
	_eco.set_pressed_no_signal(values.eco)
	_tray.set_pressed_no_signal(values.tray)
	_autostart.set_pressed_no_signal(values.get("autostart", false))
	_update_check.set_pressed_no_signal(values.get("update_check", true))
	_dirt.set_pressed_no_signal(values.get("dirt", true))
	_water_fx.set_pressed_no_signal(values.get("water_fx", true))
	_retro.select(0 if not values.get("retro", false) else (2 if values.get("retro_strength", "light") == "strong" else 1))
	_visitors.set_pressed_no_signal(values.get("visitors", true))
	_daynight.select(max(0, DAYNIGHT.find(values.get("daynight", "clock"))))
	_seasons.select(max(0, SEASONS.find(values.get("seasons", "north"))))
	_fish_death.set_pressed_no_signal(values.get("fish_death", true))
	_fish_death.disabled = not values.get("dirt", true)
	_reset_armed = 0.0
	_reset_button.text = "Reset save..."


func _vol_text(v) -> String:
	return "off" if int(v) == 0 else "%d%%" % int(v)


func _on_reset() -> void:
	# Two clicks within a few seconds, so it can't happen by accident.
	if _reset_armed > 0.0:
		_reset_armed = 0.0
		_reset_button.text = "Reset save..."
		reset_requested.emit()
	else:
		_reset_armed = 4.0
		_reset_button.text = "Click again: erase ALL progress"


func _check(parent: Control, text: String, tip: String, key: String) -> CheckButton:
	var c := CheckButton.new()
	c.text = text
	c.tooltip_text = tip
	c.focus_mode = Control.FOCUS_NONE
	c.toggled.connect(func(on): changed.emit(key, on))
	parent.add_child(c)
	return c


func _option(parent: Control, label: String, items: Array) -> OptionButton:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.text = label
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var o := OptionButton.new()
	o.focus_mode = Control.FOCUS_NONE
	for it in items:
		o.add_item(it)
	row.add_child(o)
	parent.add_child(row)
	return o


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	return b
