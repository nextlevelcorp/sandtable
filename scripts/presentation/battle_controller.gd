class_name BattleController
extends Node2D
## Prototype battle scene (M1 input + M2 simulation): wires simulation, presentation, input and HUD.
## Orders go through BattleState.issue_order, so they arrive after the messenger delay.
## Sandbox: either side can be commanded (no AI and no WEGO phases until M3).
## The simulation advances in fixed ticks; rendering only interpolates (ARCHITECTURE.md §6).

const MAP_SIZE := Vector2(2048, 1280)
const TERRAIN_TEXTURE := "res://assets/_placeholder/terrain/terrain_field_placeholder.png"
const MIN_TOUCH_TARGET_PX := 44.0  ## Selection hit area grows to at least this on screen.
const RETREAT_DISTANCE := 120.0
const MAX_TICKS_PER_FRAME := 5

const SCENARIO_SEED := 216

var state := BattleState.new(SCENARIO_SEED)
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


func _ready() -> void:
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
	_camera.map_rect = Rect2(Vector2.ZERO, MAP_SIZE)
	_camera.position = Vector2(1024, 720)
	_camera.zoom = Vector2(1.0, 1.0)
	add_child(_camera)
	_camera.make_current()

	_hud = BattleHud.new()
	add_child(_hud)
	_hud.command_pressed.connect(_on_command)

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

	_spawn_demo_formations()


func _spawn_demo_formations() -> void:
	# Prototype layout only; not the Cannae deployment (BATTLE_SPEC.md, O-006).
	var face_north := -PI / 2.0
	var face_south := PI / 2.0
	var inf := SimParams.Category.INFANTRY
	var car := Formation.Side.CARTHAGE
	var rome := Formation.Side.ROME
	_add(Formation.create(1, car, &"car_inf_iberian", inf, Vector2(860, 860), face_north, state.params))
	_add(Formation.create(2, car, &"car_inf_iberian", inf, Vector2(1040, 880), face_north, state.params))
	_add(Formation.create(5, car, &"car_inf_iberian", inf, Vector2(1400, 760), face_north, state.params))
	_add(Formation.create(3, rome, &"rom_inf_hastatus", inf, Vector2(900, 520), face_south, state.params))
	_add(Formation.create(4, rome, &"rom_inf_hastatus", inf, Vector2(1080, 520), face_south, state.params))
	state.add_commander(Commander.new(1, car, Vector2(960, 1060)))
	state.add_commander(Commander.new(2, rome, Vector2(990, 330)))
	_commander_layer = Node2D.new()
	_commander_layer.z_index = 5
	_commander_layer.draw.connect(_draw_commanders)
	add_child(_commander_layer)


func _add(formation: Formation) -> void:
	state.add_formation(formation)
	var view := FormationView.new()
	_marker_layer.add_child(view)
	view.setup(formation, _soldier_layer)
	views[formation.id] = view


func _process(delta: float) -> void:
	if not _paused:
		_accumulator += delta * _speed
	var ticks := 0
	while _accumulator >= BattleState.TICK_SECONDS and ticks < MAX_TICKS_PER_FRAME:
		state.step()
		for f in state.formations:
			(views[f.id] as FormationView).push_snapshot(f)
		_accumulator -= BattleState.TICK_SECONDS
		ticks += 1
	if ticks == MAX_TICKS_PER_FRAME:
		_accumulator = 0.0  # Drop backlog after a long stall instead of spiralling.
	var alpha := _accumulator / BattleState.TICK_SECONDS
	for v: FormationView in views.values():
		v.update_view(alpha, delta)
	for f in state.formations:
		var v := views[f.id] as FormationView
		var o := state.pending_order_for(f.id)
		v.has_pending = o != null and (o.type == Order.Type.MOVE or o.type == Order.Type.ENGAGE)
		if v.has_pending:
			v.pending_target = o.target_position if o.type == Order.Type.MOVE else state.get_formation(o.target_id).position
	if selected_id >= 0:
		_hud.set_selection(state.get_formation(selected_id), state.pending_order_for(selected_id), state.tick)
		if not state.get_formation(selected_id).is_active():
			_select(-1)
	_camera.bottom_ui_px = _hud.bottom_ui_height()
	var safe := _hud.safe_rect()
	var lines: PackedStringArray = ["FPS %d · zoom %.2f · tick %d%s · seed %d · safe %d,%d %dx%d" % [
		Engine.get_frames_per_second(), _camera.zoom.x, state.tick, " (durdu)" if _paused else "",
		state.seed_value, safe.position.x, safe.position.y, safe.size.x, safe.size.y]]
	var shown := 0
	for i in range(state.events.size() - 1, -1, -1):
		var e := state.events[i]
		if e.type == BattleEvent.ORDER_ISSUED or e.type == BattleEvent.CONTACT_ENDED:
			continue
		lines.append(_describe_event(e))
		shown += 1
		if shown >= 5:
			break
	_hud.set_debug_text("\n".join(lines))
	_commander_layer.queue_redraw()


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
		state.issue_order(Order.engage(selected_id, hit))  # Tap an enemy: attack it.
	elif hit >= 0:
		_select(hit if hit != selected_id else -1)
	elif sel != null:
		state.issue_order(Order.move(selected_id, _clamp_to_map(world)))


func _on_long_press(screen_pos: Vector2) -> void:
	var hit := _formation_at(_camera.screen_to_world(screen_pos))
	if hit >= 0:
		_select(hit)
		_hud.show_context(screen_pos)


func _on_drag_started(screen_pos: Vector2) -> void:
	_hud.hide_context()
	var world := _camera.screen_to_world(screen_pos)
	var hit := _formation_at(world)
	if hit >= 0:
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
		var pending := state.pending_order_for(f.id)
		if pending != null and pending.type == Order.Type.MOVE:
			state.issue_order(Order.move(f.id, pending.target_position, angle))
		elif f.has_destination and f.engage_target < 0:
			state.issue_order(Order.move(f.id, f.destination, angle))
		else:
			state.issue_order(Order.face(f.id, angle))
	if _facing_drag_id >= 0:
		(views[_facing_drag_id] as FormationView).facing_preview_active = false
	_facing_drag_id = -1
	_panning = false


func _near_destination(world: Vector2) -> bool:
	var f := state.get_formation(selected_id)
	if f == null:
		return false
	var reach := MIN_TOUCH_TARGET_PX / _camera.zoom.x
	var pending := state.pending_order_for(f.id)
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
			state.issue_order(Order.hold(selected_id))
		&"retreat":
			state.issue_order(Order.retreat(selected_id, RETREAT_DISTANCE))


func _clamp_to_map(p: Vector2) -> Vector2:
	return p.clamp(Vector2(40, 200), MAP_SIZE - Vector2(40, 40))
