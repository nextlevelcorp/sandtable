class_name BattleHud
extends CanvasLayer
## Landscape HUD laid out inside the device safe area (ARCHITECTURE.md §9).
## Emits UI intents only; it holds no game rules.

signal command_pressed(command: StringName)
signal commit_pressed
signal next_round_pressed
signal retry_pressed

const BUTTON_MIN := Vector2(120, 64)  ## Large touch targets (logical px).
const MIN_MARGIN := 16.0

var _root: Control
var _bottom: PanelContainer
var _selection_label: Label
var _debug_label: Label
var _context: PanelContainer
var _buttons: Array[Button] = []
var _speed_button: Button
var _top: PanelContainer
var _phase_label: Label
var _commit_button: Button
var _overlay: PanelContainer
var _overlay_label: Label
var _overlay_button: Button
var _overlay_action: StringName = &""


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

	_top = PanelContainer.new()
	_top.add_theme_stylebox_override("panel", _panel_style())
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 12)
	_top.add_child(top_row)
	_phase_label = Label.new()
	_phase_label.custom_minimum_size = Vector2(230, 0)
	_phase_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_phase_label.add_theme_font_size_override("font_size", 20)
	top_row.add_child(_phase_label)
	_commit_button = Button.new()
	_commit_button.text = "Emirleri ver"
	_commit_button.custom_minimum_size = Vector2(170, 64)
	_commit_button.add_theme_font_size_override("font_size", 22)
	_commit_button.focus_mode = Control.FOCUS_NONE
	_commit_button.pressed.connect(func() -> void: commit_pressed.emit())
	top_row.add_child(_commit_button)
	_root.add_child(_top)

	_overlay = PanelContainer.new()
	_overlay.add_theme_stylebox_override("panel", _panel_style())
	var ocol := VBoxContainer.new()
	ocol.add_theme_constant_override("separation", 14)
	_overlay.add_child(ocol)
	_overlay_label = Label.new()
	_overlay_label.custom_minimum_size = Vector2(520, 0)
	_overlay_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_overlay_label.add_theme_font_size_override("font_size", 20)
	ocol.add_child(_overlay_label)
	_overlay_button = Button.new()
	_overlay_button.custom_minimum_size = Vector2(200, 64)
	_overlay_button.add_theme_font_size_override("font_size", 22)
	_overlay_button.focus_mode = Control.FOCUS_NONE
	_overlay_button.pressed.connect(_on_overlay_button)
	ocol.add_child(_overlay_button)
	_overlay.visible = false
	_root.add_child(_overlay)

	get_viewport().size_changed.connect(_layout)
	set_selection(null)
	_layout.call_deferred()


func set_selection(formation: Formation, pending: Order = null, tick: int = 0, title: String = "", note: String = "") -> void:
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
	if note != "":
		line3 += "\n" + note
	var head := title if title != "" else "%s piyadesi #%d" % [side_name, formation.id]
	_selection_label.text = "%s · %s\n%s" % [head, state, line3]


## Top-right phase indicator. can_commit enables the commit button (planning only).
func set_phase_info(text: String, can_commit: bool) -> void:
	_phase_label.text = text
	_commit_button.visible = can_commit
	_layout()


## kind: &"next" (round review), &"retry" (battle end), or &"" to hide.
func show_overlay(text: String, kind: StringName) -> void:
	_overlay_action = kind
	_overlay.visible = kind != &""
	if kind == &"":
		return
	_overlay_label.text = text
	_overlay_button.text = "Sonraki tur" if kind == &"next" else "Yeniden dene"
	_overlay.reset_size()
	_layout()


func _on_overlay_button() -> void:
	if _overlay_action == &"next":
		next_round_pressed.emit()
	elif _overlay_action == &"retry":
		retry_pressed.emit()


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
	if _bottom.get_global_rect().has_point(screen_pos) or _top.get_global_rect().has_point(screen_pos):
		return true
	if _overlay.visible and _overlay.get_global_rect().has_point(screen_pos):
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
	_top.reset_size()
	var tsize := _top.get_combined_minimum_size()
	_top.position = Vector2(safe.end.x - tsize.x, safe.position.y)
	_overlay.reset_size()
	var osize := _overlay.get_combined_minimum_size()
	_overlay.position = Vector2(safe.position.x + (safe.size.x - osize.x) * 0.5, safe.position.y + (safe.size.y - osize.y) * 0.4)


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
