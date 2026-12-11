class_name BattleHud
extends CanvasLayer
## Landscape HUD laid out inside the device safe area (ARCHITECTURE.md §9).
## Emits UI intents only; it holds no game rules.

signal command_pressed(command: StringName)

const BUTTON_MIN := Vector2(120, 64)  ## Large touch targets (logical px).
const MIN_MARGIN := 16.0

var _root: Control
var _bottom: PanelContainer
var _selection_label: Label
var _debug_label: Label
var _context: PanelContainer
var _buttons: Array[Button] = []
var _speed_button: Button


func _ready() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_bottom = PanelContainer.new()
	_bottom.add_theme_stylebox_override("panel", _panel_style())
	_root.add_child(_bottom)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_bottom.add_child(row)
	_selection_label = Label.new()
	_selection_label.custom_minimum_size = Vector2(330, 0)
	_selection_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_selection_label.add_theme_font_size_override("font_size", 18)
	row.add_child(_selection_label)
	for entry: Array in [[&"hold", "Dur"], [&"retreat", "Geri çekil"]]:
		var b := _make_button(entry[1], entry[0])
		row.add_child(b)
		_buttons.append(b)
	row.add_child(_make_button("Duraklat", &"pause"))
	_speed_button = _make_button("Hız 1x", &"speed")
	row.add_child(_speed_button)

	_debug_label = Label.new()
	_debug_label.add_theme_font_size_override("font_size", 16)
	_debug_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
	_debug_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_debug_label.add_theme_constant_override("outline_size", 4)
	_root.add_child(_debug_label)

	_context = PanelContainer.new()
	_context.add_theme_stylebox_override("panel", _panel_style())
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	_context.add_child(col)
	for entry: Array in [[&"hold", "Dur"], [&"retreat", "Geri çekil"]]:
		var b := _make_button(entry[1], entry[0])
		b.pressed.connect(hide_context)
		col.add_child(b)
	_context.visible = false
	_root.add_child(_context)

	get_viewport().size_changed.connect(_layout)
	set_selection(null)
	_layout.call_deferred()


func set_selection(formation: Formation, pending: Order = null, tick: int = 0) -> void:
	var has := formation != null
	for b in _buttons:
		b.disabled = not has
	if not has:
		_selection_label.text = "Birlik seç"
		return
	var side_name := "Roma" if formation.side == Formation.Side.ROME else "Kartaca"
	var state_names := ["düzenli", "düzensiz", "geri çekiliyor", "BOZGUN", "dağıldı"]
	var state: String = state_names[formation.condition]
	if formation.attacking >= 0:
		state += " · çarpışıyor"
	elif formation.is_moving():
		state += " · hareket"
	if formation.encircled:
		state += " · kuşatıldı"
	var line3 := "moral %d · düzen %d%% · güç %d%%" % [roundi(formation.morale), roundi(formation.cohesion * 100.0), roundi(formation.strength * 100.0)]
	if pending != null:
		line3 += "\nemir yolda: %.1f sn" % ((pending.delivery_tick - tick) * BattleState.TICK_SECONDS)
	_selection_label.text = "%s piyadesi #%d · %s\n%s" % [side_name, formation.id, state, line3]


func set_speed_label(speed: float) -> void:
	_speed_button.text = "Hız %dx" % int(speed)


func set_debug_text(text: String) -> void:
	_debug_label.text = text


func show_context(screen_pos: Vector2) -> void:
	_context.visible = true
	_context.reset_size()
	var safe := safe_rect()
	var size := _context.get_combined_minimum_size()
	var pos := screen_pos + Vector2(24, -size.y * 0.5)
	pos.x = clampf(pos.x, safe.position.x, safe.end.x - size.x)
	pos.y = clampf(pos.y, safe.position.y, safe.end.y - size.y)
	_context.position = pos


func hide_context() -> void:
	_context.visible = false


## Height of the bottom panel plus its margin, in viewport px (for camera padding).
func bottom_ui_height() -> float:
	return get_viewport().get_visible_rect().size.y - _bottom.position.y


func is_point_over_ui(screen_pos: Vector2) -> bool:
	if _bottom.get_global_rect().has_point(screen_pos):
		return true
	return _context.visible and _context.get_global_rect().has_point(screen_pos)


## Safe area converted from screen pixels to viewport (logical) coordinates.
func safe_rect() -> Rect2:
	var view := get_viewport().get_visible_rect().size
	var window := Vector2(DisplayServer.window_get_size())
	var safe := Rect2(DisplayServer.get_display_safe_area())
	var rect := Rect2(Vector2.ZERO, view)
	if window.x > 0 and window.y > 0 and safe.size.x > 0 and safe.size.y > 0:
		var k := view / window
		var converted := Rect2(safe.position * k, safe.size * k)
		rect = rect.intersection(converted) if rect.intersects(converted) else rect
	return rect.grow(-MIN_MARGIN)


func _layout() -> void:
	var safe := safe_rect()
	_bottom.reset_size()
	var size := _bottom.get_combined_minimum_size()
	_bottom.position = Vector2(safe.position.x + (safe.size.x - size.x) * 0.5, safe.end.y - size.y)
	_debug_label.position = safe.position


func _make_button(text: String, command: StringName) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = BUTTON_MIN
	b.add_theme_font_size_override("font_size", 22)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void: command_pressed.emit(command))
	return b


func _panel_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.13, 0.1, 0.07, 0.82)
	sb.border_color = Color(0.75, 0.62, 0.38, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(10)
	return sb
