# The Fishdex: every fish and rare color you've found, and the visitors
# you've caught. Opened with D or the "Fishdex" button in the shop. The
# main scene supplies what to show (update()).
extends Control

const DOT := "●"            # found
const NOT_YET := "·"        # not found yet

var _title: Label
var _summary: Label
var _scroll: ScrollContainer
var _rows: VBoxContainer
var _legend: Label
var _visitors: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	var backdrop := ColorRect.new()
	backdrop.color = Color(0, 0, 0, 0.55)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			hide())
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	panel.add_child(vb)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_color_override("font_color", Color("5fb3d9"))
	vb.add_child(_title)
	_summary = Label.new()
	_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary.add_theme_color_override("font_color", Color("b8d8ee"))
	vb.add_child(_summary)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(_scroll)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 2)
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(inner)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 2)
	inner.add_child(_rows)
	_legend = Label.new()
	_legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_legend.add_theme_color_override("font_color", Color("8fb8d0"))
	inner.add_child(_legend)
	var vhead := Label.new()
	vhead.text = "VISITORS"
	vhead.add_theme_color_override("font_color", Color("5fb3d9"))
	inner.add_child(vhead)
	_visitors = Label.new()
	_visitors.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inner.add_child(_visitors)

	var close := Button.new()
	close.text = "Close"
	close.focus_mode = Control.FOCUS_NONE
	close.size_flags_horizontal = Control.SIZE_SHRINK_END
	close.pressed.connect(hide)
	vb.add_child(close)

	resized.connect(_fit)
	visibility_changed.connect(func():
		if visible:
			_scroll.scroll_vertical = 0
		_fit())


# state: {title, summary, legend, compact,
#         species: [{icon, name, color, known, slots: [{found, color, tip}]}],
#         visitors: [{name, found}]}
func update(state: Dictionary) -> void:
	_title.text = state.title
	_summary.text = state.summary
	_legend.text = state.legend
	var compact: bool = state.get("compact", false)
	var list: Array = state.species
	while _rows.get_child_count() < list.size():
		_rows.add_child(_make_row())
	for i in _rows.get_child_count():
		var row: HBoxContainer = _rows.get_child(i)
		row.visible = i < list.size()
		if not row.visible:
			continue
		var e: Dictionary = list[i]
		var icon: Label = row.get_child(0)
		var name_l: Label = row.get_child(1)
		icon.visible = not compact
		icon.text = String(e.icon) if e.known else "???"
		icon.add_theme_color_override("font_color", e.color if e.known else Color("5a6878"))
		name_l.text = String(e.name) if e.known else "?"
		name_l.add_theme_color_override("font_color", Color("dfe6f0") if e.known else Color("5a6878"))
		var dots: HBoxContainer = row.get_child(2)
		for k in dots.get_child_count():
			var d: Label = dots.get_child(k)
			var s: Dictionary = e.slots[k]
			d.text = DOT if s.found else NOT_YET
			d.add_theme_color_override("font_color", s.color if s.found else Color("4a5868"))
			d.tooltip_text = s.tip
	var parts := []
	for v in state.visitors:
		parts.append(("%s %s" % [DOT, v.name]) if v.found else "%s ?" % NOT_YET)
	_visitors.text = "   ".join(parts)
	_fit()


func _make_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var icon := Label.new()
	icon.custom_minimum_size.x = 110
	icon.clip_text = true
	row.add_child(icon)
	var name_l := Label.new()
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.clip_text = true
	row.add_child(name_l)
	var dots := HBoxContainer.new()
	dots.add_theme_constant_override("separation", 6)
	for k in 5:
		var d := Label.new()
		d.mouse_filter = Control.MOUSE_FILTER_PASS    # so the tooltip shows
		d.custom_minimum_size.x = 12
		d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dots.add_child(d)
	row.add_child(dots)
	return row


func _fit() -> void:
	if _scroll == null:
		return
	var w := clampf(size.x - 48.0, 220.0, 520.0)
	_scroll.custom_minimum_size.x = w
	for l in [_summary, _legend, _visitors]:
		l.custom_minimum_size.x = w - 14.0
	var inner: Control = _scroll.get_child(0)
	var chrome := _title.get_combined_minimum_size().y + _summary.get_combined_minimum_size().y + 60.0
	_scroll.custom_minimum_size.y = minf(inner.get_combined_minimum_size().y, maxf(60.0, size.y - 48.0 - chrome))


func toggle() -> void:
	visible = not visible
