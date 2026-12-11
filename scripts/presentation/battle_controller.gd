class_name BattleController
extends Node2D
## Cannae battle scene (M3): wires scenario, WEGO round flow, presentation, input and HUD.
## Planning: time stands still and the player drafts orders for Carthage. Commit: the AI
## drafts for Rome, every draft is issued together and arrives after the messenger delay.
## Resolution: the simulation advances in fixed ticks; rendering only interpolates (ARCHITECTURE.md §6).

const SCENARIO_PATH := "res://data/battles/cannae.json"
const CAVALRY_SOLDIER_SCALE := 1.3
const TERRAIN_TEXTURE := "res://assets/_placeholder/terrain/terrain_field_placeholder.png"
const MIN_TOUCH_TARGET_PX := 44.0  ## Selection hit area grows to at least this on screen.
const RETREAT_DISTANCE := 120.0
const MAX_TICKS_PER_FRAME := 5

var scenario: Scenario
var state: BattleState
var wego: WegoController
var map_size := Vector2(2048, 1280)
var views: Dictionary = {}  # formation id -> FormationView
var selected_id: int = -1

var _accumulator: float = 0.0
var _camera: BattleCamera
var _gestures: TouchGestures
var _hud: BattleHud
var _soldier_layer: Node2D
var _marker_layer: Node2D
var _facing_drag_id: int = -1
var _pan_drag_last: Vector2
var _panning: bool = false
var _paused: bool = false
var _speed: float = 1.0
var _commander_layer: Node2D
var _round_start_event: int = 0
var _round_start_strength: Dictionary = {}


func _ready() -> void:
	scenario = Scenario.load_file(SCENARIO_PATH)
	if not scenario.is_valid():
		push_error("Scenario failed to load: %s" % ", ".join(scenario.load_errors))
		return
	state = scenario.state
	wego = WegoController.new(state)
	wego.phase_changed.connect(_on_phase_changed)
	map_size = state.bounds.size
	var ground := Sprite2D.new()
	ground.texture = load(TERRAIN_TEXTURE)
	ground.centered = false
	ground.z_index = -10
	add_child(ground)

	_marker_layer = Node2D.new()
	add_child(_marker_layer)
	_soldier_layer = Node2D.new()
	_soldier_layer.y_sort_enabled = true
	add_child(_soldier_layer)

	_camera = BattleCamera.new()
	_camera.map_rect = Rect2(Vector2.ZERO, map_size)
	_camera.position = Vector2(1024, 720)
	_camera.zoom = Vector2(1.0, 1.0)
	add_child(_camera)
	_camera.make_current()

	_hud = BattleHud.new()
	add_child(_hud)
	_hud.command_pressed.connect(_on_command)
	_hud.commit_pressed.connect(_on_commit)
	_hud.next_round_pressed.connect(_on_next_round)
	_hud.retry_pressed.connect(func() -> void: get_tree().reload_current_scene())

	_gestures = TouchGestures.new()
	_gestures.ui_hit_test = _hud.is_point_over_ui
	add_child(_gestures)
	_gestures.tapped.connect(_on_tap)
	_gestures.long_pressed.connect(_on_long_press)
	_gestures.drag_started.connect(_on_drag_started)
	_gestures.drag_moved.connect(_on_drag_moved)
	_gestures.drag_ended.connect(_on_drag_ended)
	_gestures.pinched.connect(func(f: float, c: Vector2) -> void:
		_hud.hide_context()
		_camera.zoom_at(f, c))
	_gestures.two_finger_panned.connect(func(d: Vector2) -> void: _camera.pan_by_screen(d))

	_spawn_formations()
	_on_phase_changed(wego.phase)


func _spawn_formations() -> void:
	for f in state.formations:
		_add(f)
	_commander_layer = Node2D.new()
	_commander_layer.z_index = 5
	_commander_layer.draw.connect(_draw_commanders)
	add_child(_commander_layer)


func _add(formation: Formation) -> void:
	var view := FormationView.new()
	_marker_layer.add_child(view)
	if formation.category == SimParams.Category.CAVALRY:
		view.setup(formation, _soldier_layer, 5, 2, CAVALRY_SOLDIER_SCALE)
	else:
		view.setup(formation, _soldier_layer)
	views[formation.id] = view


func _process(delta: float) -> void:
	if wego == null:
		return
	var resolving := wego.phase == WegoController.Phase.RESOLUTION
	if resolving and not _paused:
		_accumulator += delta * _speed
	var ticks := 0
	while resolving and _accumulator >= BattleState.TICK_SECONDS and ticks < MAX_TICKS_PER_FRAME:
		var running := wego.step()
		for f in state.formations:
			(views[f.id] as FormationView).push_snapshot(f)
		_accumulator -= BattleState.TICK_SECONDS
		ticks += 1
		if not running:
			break
	if ticks == MAX_TICKS_PER_FRAME:
		_accumulator = 0.0  # Drop backlog after a long stall instead of spiralling.
	if wego.phase != WegoController.Phase.RESOLUTION:
		_accumulator = 0.0
	var alpha := 1.0 if wego.phase != WegoController.Phase.RESOLUTION else _accumulator / BattleState.TICK_SECONDS
	for v: FormationView in views.values():
		v.update_view(alpha, delta)
	for f in state.formations:
		var v := views[f.id] as FormationView
		var o := _current_order(f.id)
		v.has_pending = o != null and (o.type == Order.Type.MOVE or o.type == Order.Type.ENGAGE)
		if v.has_pending:
			v.pending_target = o.target_position if o.type == Order.Type.MOVE else state.get_formation(o.target_id).position
	if selected_id >= 0:
		var sf := state.get_formation(selected_id)
		var draft := wego.draft_for(selected_id)
		_hud.set_selection(sf, state.pending_order_for(selected_id), state.tick, scenario.labels.get(selected_id, ""),
			"emir planlandı (henüz verilmedi)" if draft != null else "")
		if not sf.is_active():
			_select(-1)
	if resolving:
		_hud.set_phase_info("Tur %d/%d · Çözümleme %d sn" % [wego.round_index, state.params.max_rounds,
			ceili(wego.ticks_left_in_round() * BattleState.TICK_SECONDS)], false)
	_camera.bottom_ui_px = _hud.bottom_ui_height()
	var safe := _hud.safe_rect()
	var lines: PackedStringArray = ["FPS %d · zoom %.2f · tick %d%s · seed %d" % [
		Engine.get_frames_per_second(), _camera.zoom.x, state.tick, " (durdu)" if _paused else "", state.seed_value]]
	var shown := 0
	for i in range(state.events.size() - 1, -1, -1):
		var e := state.events[i]
		if e.type == BattleEvent.ORDER_ISSUED or e.type == BattleEvent.CONTACT_ENDED:
			continue
		lines.append(_describe_event(e))
		shown += 1
		if shown >= 4:
			break
	_hud.set_debug_text("\n".join(lines))
	_commander_layer.queue_redraw()


## The order a formation is working on: this planning round's draft, else one still travelling.
func _current_order(formation_id: int) -> Order:
	var d := wego.draft_for(formation_id)
	return d if d != null else state.pending_order_for(formation_id)


func _give(order: Order) -> void:
	wego.plan_order(order)  # Ignored outside PLANNING.


func _on_commit() -> void:
	if wego.phase != WegoController.Phase.PLANNING:
		return
	_round_start_event = state.events.size()
	_round_start_strength = _strength_by_side()
	wego.commit([scenario.ai_side])
	_hud.hide_context()


func _on_next_round() -> void:
	wego.next_round()


func _on_phase_changed(phase: int) -> void:
	match phase:
		WegoController.Phase.PLANNING:
			_hud.show_overlay("", &"")
			_hud.set_phase_info("Tur %d/%d · Planlama" % [wego.round_index, state.params.max_rounds], true)
		WegoController.Phase.RESOLUTION:
			_hud.show_overlay("", &"")
		WegoController.Phase.ROUND_REVIEW:
			_hud.set_phase_info("Tur %d/%d · Özet" % [wego.round_index, state.params.max_rounds], false)
			_hud.show_overlay(_round_summary(), &"next")
		WegoController.Phase.BATTLE_END:
			_hud.set_phase_info("Savaş bitti", false)
			_hud.show_overlay(_round_summary() + "\n\n" + _result_text(), &"retry")


func _strength_by_side() -> Dictionary:
	var out := {Formation.Side.ROME: 0.0, Formation.Side.CARTHAGE: 0.0}
	for f in state.formations:
		if f.is_fighting():
			out[f.side] += f.strength
	return out


func _side_name(side: int) -> String:
	return "Roma" if side == Formation.Side.ROME else "Kartaca"


func _round_summary() -> String:
	var now := _strength_by_side()
	var broken := {Formation.Side.ROME: 0, Formation.Side.CARTHAGE: 0}
	var alive := {Formation.Side.ROME: 0, Formation.Side.CARTHAGE: 0}
	for f in state.formations:
		if f.condition == Formation.Condition.ROUTED or f.condition == Formation.Condition.DISPERSED:
			broken[f.side] += 1
		else:
			alive[f.side] += 1
	var lines: PackedStringArray = ["Tur %d sonu" % wego.round_index]
	for side in [Formation.Side.CARTHAGE, Formation.Side.ROME]:
		lines.append("%s: %d birlik ayakta, %d bozgun/dağılmış · savaş gücü %.1f (tur başı %.1f)" % [
			_side_name(side), alive[side], broken[side], now[side], _round_start_strength.get(side, now[side])])
	var notable: PackedStringArray = []
	for i in range(_round_start_event, state.events.size()):
		var e := state.events[i]
		if e.type == BattleEvent.ROUT_STARTED or e.type == BattleEvent.ENCIRCLEMENT_CHANGED and e.data["encircled"]:
			notable.append("• " + scenario.labels.get(e.a, "#%d" % e.a) + (" bozguna uğradı" if e.type == BattleEvent.ROUT_STARTED else " kuşatıldı"))
	if notable.size() > 0:
		lines.append("")
		lines.append("\n".join(notable.slice(0, 6)))
	return "\n".join(lines)


func _result_text() -> String:
	var o := wego.outcome
	var who := ""
	if o.result == VictoryRules.Result.WINNER:
		who = "%s kazandı" % _side_name(o.winner)
	else:
		who = "Berabere"
	var why := ""
	match o.reason:
		VictoryRules.REASON_COLLAPSE:
			why = "Karşı ordunun çoğu birliği bozguna uğradı veya dağıldı."
		VictoryRules.REASON_DOUBLE_COLLAPSE:
			why = "İki ordu da çöktü."
		VictoryRules.REASON_STRENGTH:
			why = "Tur sınırında belirgin güç üstünlüğü."
		VictoryRules.REASON_STALEMATE:
			why = "Tur sınırında kesin üstünlük yok."
	return "SONUÇ: %s\n%s\n(Savaş sonrası karşılaştırma M5'te gelecek.)" % [who, why]


## Short Turkish line for the on-screen event list (debug view).
func _describe_event(e: BattleEvent) -> String:
	var t := "%.1fs" % (e.tick * BattleState.TICK_SECONDS)
	match e.type:
		BattleEvent.ORDER_RECEIVED:
			return "%s  #%d emri aldı (%s)%s" % [t, e.a, e.data["type"], "" if e.data["obeyed"] else " — uymadı"]
		BattleEvent.CONTACT_STARTED:
			return "%s  temas #%d (%s) – #%d (%s)" % [t, e.a, e.data["side_a"], e.b, e.data["side_b"]]
		BattleEvent.ENCIRCLEMENT_CHANGED:
			return "%s  #%d %s (%d kaçış yönü)" % [t, e.a, "KUŞATILDI" if e.data["encircled"] else "kuşatmadan çıktı", e.data["free_sectors"]]
		BattleEvent.CONDITION_CHANGED:
			return "%s  #%d %s → %s" % [t, e.a, e.data["from"], e.data["to"]]
		BattleEvent.ROUT_STARTED:
			return "%s  #%d BOZGUN" % [t, e.a]
		BattleEvent.RALLIED:
			return "%s  #%d toparlandı" % [t, e.a]
		BattleEvent.PURSUIT_STARTED:
			return "%s  #%d #%d'yi takip ediyor" % [t, e.a, e.b]
		BattleEvent.DISPERSED:
			return "%s  #%d dağıldı (%s)" % [t, e.a, e.data["reason"]]
	return "%s  %s" % [t, e.type]


func _draw_commanders() -> void:
	for c in state.commanders:
		var col := FormationView.SIDE_COLORS[c.side]
		_commander_layer.draw_circle(c.position, 14.0, Color(0, 0, 0, 0.6))
		_commander_layer.draw_circle(c.position, 11.0, col)
		_commander_layer.draw_arc(c.position, state.params.commander_radius, 0.0, TAU, 64, Color(col, 0.25), 2.0, true)
		_commander_layer.draw_string(ThemeDB.fallback_font, c.position + Vector2(-5, 6), "K", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.BLACK)


# --- Input interpretation -------------------------------------------------

func _formation_at(world_pos: Vector2) -> int:
	var margin := MIN_TOUCH_TARGET_PX * 0.5 / _camera.zoom.x
	var best := -1
	var best_dist := INF
	for v: FormationView in views.values():
		if v.contains_point(world_pos, margin):
			var d := world_pos.distance_to(v.position)
			if d < best_dist:
				best_dist = d
				best = v.formation_id
	return best


func _select(formation_id: int) -> void:
	if formation_id >= 0 and state.get_formation(formation_id).side != scenario.player_side:
		return  # Enemy formations cannot be commanded.
	if selected_id >= 0 and views.has(selected_id):
		(views[selected_id] as FormationView).selected = false
	selected_id = formation_id
	if selected_id >= 0:
		(views[selected_id] as FormationView).selected = true
	_hud.set_selection(state.get_formation(selected_id) if selected_id >= 0 else null)


func _on_tap(screen_pos: Vector2) -> void:
	_hud.hide_context()
	var world := _camera.screen_to_world(screen_pos)
	var hit := _formation_at(world)
	var sel := state.get_formation(selected_id) if selected_id >= 0 else null
	if hit >= 0 and sel != null and state.get_formation(hit).side != sel.side:
		_give(Order.engage(selected_id, hit))  # Tap an enemy: attack it.
	elif hit >= 0:
		_select(hit if hit != selected_id else -1)
	elif sel != null:
		_give(Order.move(selected_id, _clamp_to_map(world)))


func _on_long_press(screen_pos: Vector2) -> void:
	var hit := _formation_at(_camera.screen_to_world(screen_pos))
	if hit >= 0 and state.get_formation(hit).side == scenario.player_side:
		_select(hit)
		_hud.show_context(screen_pos)


func _on_drag_started(screen_pos: Vector2) -> void:
	_hud.hide_context()
	var world := _camera.screen_to_world(screen_pos)
	var hit := _formation_at(world)
	if hit >= 0 and state.get_formation(hit).side == scenario.player_side:
		# Drag from a formation: set its facing (turn in place).
		_select(hit)
		_facing_drag_id = hit
		_panning = false
	elif selected_id >= 0 and _near_destination(world):
		# Drag from the selected formation's destination marker: set final facing there.
		_facing_drag_id = selected_id
		_panning = false
	else:
		_panning = true
		_pan_drag_last = screen_pos


func _on_drag_moved(screen_pos: Vector2, start_pos: Vector2) -> void:
	if _facing_drag_id >= 0:
		var v := views[_facing_drag_id] as FormationView
		v.facing_preview_active = true
		v.facing_preview_from = _camera.screen_to_world(start_pos)
		v.facing_preview_to = _camera.screen_to_world(screen_pos)
	elif _panning:
		_camera.pan_by_screen(screen_pos - _pan_drag_last)
		_pan_drag_last = screen_pos


func _on_drag_ended(screen_pos: Vector2, start_pos: Vector2) -> void:
	if _facing_drag_id >= 0 and screen_pos.distance_to(start_pos) > 1.0:
		var f := state.get_formation(_facing_drag_id)
		var start_world := _camera.screen_to_world(start_pos)
		var angle := (_camera.screen_to_world(screen_pos) - start_world).angle()
		var pending := _current_order(f.id)
		if pending != null and pending.type == Order.Type.MOVE:
			_give(Order.move(f.id, pending.target_position, angle))
		elif f.has_destination and f.engage_target < 0:
			_give(Order.move(f.id, f.destination, angle))
		else:
			_give(Order.face(f.id, angle))
	if _facing_drag_id >= 0:
		(views[_facing_drag_id] as FormationView).facing_preview_active = false
	_facing_drag_id = -1
	_panning = false


func _near_destination(world: Vector2) -> bool:
	var f := state.get_formation(selected_id)
	if f == null:
		return false
	var reach := MIN_TOUCH_TARGET_PX / _camera.zoom.x
	var pending := _current_order(f.id)
	if pending != null and pending.type == Order.Type.MOVE and world.distance_to(pending.target_position) <= reach:
		return true
	return f.has_destination and world.distance_to(f.destination) <= reach


func _on_command(command: StringName) -> void:
	match command:
		&"pause":
			_paused = not _paused
			return
		&"speed":
			_speed = 2.0 if _speed == 1.0 else (4.0 if _speed == 2.0 else 1.0)
			_hud.set_speed_label(_speed)
			return
	if selected_id < 0:
		return
	match command:
		&"hold":
			_give(Order.hold(selected_id))
		&"retreat":
			_give(Order.retreat(selected_id, RETREAT_DISTANCE))


func _clamp_to_map(p: Vector2) -> Vector2:
	return p.clamp(Vector2(40, 200), map_size - Vector2(40, 40))
