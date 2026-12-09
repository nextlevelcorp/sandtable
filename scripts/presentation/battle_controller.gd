class_name BattleController
extends Node2D
## M1 prototype battle scene: wires simulation, presentation, input and HUD.
## The simulation advances in fixed ticks; rendering only interpolates (ARCHITECTURE.md §6).

const MAP_SIZE := Vector2(2048, 1280)
const TERRAIN_TEXTURE := "res://assets/_placeholder/terrain/terrain_field_placeholder.png"
const MIN_TOUCH_TARGET_PX := 44.0  ## Selection hit area grows to at least this on screen.
const RETREAT_DISTANCE := 120.0
const MAX_TICKS_PER_FRAME := 5

var state := BattleState.new()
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
	_add(Formation.new(1, Formation.Side.CARTHAGE, &"car_inf_iberian", Vector2(860, 860), face_north))
	_add(Formation.new(2, Formation.Side.CARTHAGE, &"car_inf_iberian", Vector2(1040, 880), face_north))
	_add(Formation.new(3, Formation.Side.ROME, &"rom_inf_hastatus", Vector2(900, 520), face_south))
	_add(Formation.new(4, Formation.Side.ROME, &"rom_inf_hastatus", Vector2(1080, 520), face_south))


func _add(formation: Formation) -> void:
	state.add_formation(formation)
	var view := FormationView.new()
	_marker_layer.add_child(view)
	view.setup(formation, _soldier_layer)
	views[formation.id] = view


func _process(delta: float) -> void:
	_accumulator += delta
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
	if selected_id >= 0:
		_hud.set_selection(state.get_formation(selected_id))
	_camera.bottom_ui_px = _hud.bottom_ui_height()
	var safe := _hud.safe_rect()
	_hud.set_debug_text("FPS %d · zoom %.2f · tick %d\nview %dx%d · safe %d,%d %dx%d" % [
		Engine.get_frames_per_second(), _camera.zoom.x, state.tick,
		get_viewport_rect().size.x, get_viewport_rect().size.y,
		safe.position.x, safe.position.y, safe.size.x, safe.size.y])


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
	if hit >= 0:
		_select(hit if hit != selected_id else -1)
	elif selected_id >= 0:
		state.order_move(selected_id, _clamp_to_map(world))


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
		if f.has_destination:
			state.order_move(f.id, f.destination, angle)
		else:
			state.order_face(f.id, angle)
	if _facing_drag_id >= 0:
		(views[_facing_drag_id] as FormationView).facing_preview_active = false
	_facing_drag_id = -1
	_panning = false


func _near_destination(world: Vector2) -> bool:
	var f := state.get_formation(selected_id)
	if f == null or not f.has_destination:
		return false
	return world.distance_to(f.destination) <= MIN_TOUCH_TARGET_PX / _camera.zoom.x


func _on_command(command: StringName) -> void:
	if selected_id < 0:
		return
	match command:
		&"hold":
			state.order_hold(selected_id)
		&"retreat":
			state.order_retreat(selected_id, RETREAT_DISTANCE)
		_:
			(views[selected_id] as FormationView).play_action(command)


func _clamp_to_map(p: Vector2) -> Vector2:
	return p.clamp(Vector2(40, 200), MAP_SIZE - Vector2(40, 40))
