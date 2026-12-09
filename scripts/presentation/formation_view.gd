class_name FormationView
extends Node2D
## Presents one simulation Formation: footprint, faction marker, facing,
## selection, destination and a block of animated soldiers.
## Reads simulation snapshots only; never writes to the simulation (ARCHITECTURE.md §3).

const SOLDIER_SCALE: float = 0.24  ## 200 px painted character -> ~48 px at zoom 1.
const SIDE_COLORS: Array[Color] = [Color(0.75, 0.18, 0.14), Color(0.92, 0.85, 0.62)]
const SIDE_OUTLINES: Array[Color] = [Color(0.35, 0.05, 0.03), Color(0.25, 0.2, 0.1)]

var formation_id: int
var side: int  ## Formation.Side
var footprint: Vector2
var files: int = 6
var ranks: int = 4

var selected: bool = false:
	set(value):
		selected = value
		queue_redraw()
		if _overlay:
			_overlay.queue_redraw()

var _prev: Formation
var _curr: Formation
var _facing: float
var _soldiers: Array[AnimatedSprite2D] = []
var _soldier_layer: Node2D
var _action: StringName = &""
var _time: float = 0.0
## While the player drags to set facing: world start/end of the drag (presentation only).
var facing_preview_active: bool = false
var facing_preview_from: Vector2
var facing_preview_to: Vector2
var _overlay: Node2D  ## Drawn above soldiers: facing arrow, standard, selection.


func setup(formation: Formation, soldier_layer: Node2D, soldier_count_files: int = 6, soldier_count_ranks: int = 4) -> void:
	formation_id = formation.id
	side = formation.side
	footprint = formation.footprint
	files = soldier_count_files
	ranks = soldier_count_ranks
	_prev = formation.copy()
	_curr = formation.copy()
	_soldier_layer = soldier_layer
	var frames := UnitArt.sprite_frames(formation.unit_type)
	for i in files * ranks:
		var s := AnimatedSprite2D.new()
		s.sprite_frames = frames
		s.centered = false
		s.offset = -UnitArt.FEET
		s.scale = Vector2.ONE * SOLDIER_SCALE
		s.animation_finished.connect(_on_soldier_animation_finished.bind(s))
		_soldier_layer.add_child(s)
		s.play(&"idle")
		# Presentation-only phase offset so the block does not move in lockstep.
		s.frame = (i * 3) % 8
		_soldiers.append(s)
	z_index = -1  # Footprint and destination under soldiers.
	_overlay = Node2D.new()
	_overlay.z_as_relative = false
	_overlay.z_index = 10
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)
	_apply(1.0)


## Called after every simulation tick with the new authoritative copy.
func push_snapshot(formation: Formation) -> void:
	_prev = _curr
	_curr = formation.copy()


## alpha in [0, 1]: interpolation between the last two ticks.
func update_view(alpha: float, delta: float) -> void:
	_time += delta
	_apply(alpha)


## Presentation-only action (attack / hit / victory) for the M1 animation test.
func play_action(action: StringName) -> void:
	_action = action
	for s in _soldiers:
		s.play(action)


func contains_point(world_point: Vector2, margin: float) -> bool:
	var local := (world_point - position).rotated(-_facing)
	var half := footprint * 0.5 + Vector2(margin, margin)
	# Facing is +X in local space: x = depth axis, y = frontage axis.
	return absf(local.x) <= half.y and absf(local.y) <= half.x


func current_formation() -> Formation:
	return _curr


func _apply(alpha: float) -> void:
	position = _prev.position.lerp(_curr.position, alpha)
	_facing = lerp_angle(_prev.facing, _curr.facing, alpha)
	var moving := _curr.is_moving()
	var retreating := _curr.condition == Formation.Condition.RETREATING
	var forward := Vector2.from_angle(_facing)
	var right := forward.orthogonal()  # Frontage axis.
	# Soldiers look toward facing; when retreating they turn their backs and walk away.
	var look_x := forward.x * (-1.0 if retreating else 1.0)
	var spacing := Vector2(footprint.x / files, footprint.y / ranks)
	var idx := 0
	for r in ranks:
		for c in files:
			var s := _soldiers[idx]
			var along := (c - (files - 1) * 0.5) * spacing.x
			var depth := ((ranks - 1) * 0.5 - r) * spacing.y
			var jitter := Vector2(sin(idx * 12.9898) * 2.0, cos(idx * 78.233) * 2.0)
			s.position = position + right * along + forward * depth + jitter
			s.flip_h = look_x < -0.05
			if _action == &"" or moving:
				var want: StringName = &"walk" if moving else &"idle"
				if s.animation != want:
					s.play(want)
					s.frame = (idx * 3) % 8
			idx += 1
	if moving:
		_action = &""
	queue_redraw()
	_overlay.queue_redraw()


func _on_soldier_animation_finished(_s: AnimatedSprite2D) -> void:
	if _action == &"victory":
		return  # Hold the last frame.
	_action = &""


func _draw() -> void:
	var forward := Vector2.from_angle(_facing)
	var right := forward.orthogonal()
	var half_front := right * footprint.x * 0.5
	var half_depth := forward * footprint.y * 0.5
	var corners := PackedVector2Array([
		half_depth + half_front, half_depth - half_front, -half_depth - half_front, -half_depth + half_front])
	var base := SIDE_COLORS[side]
	var fill := Color(base, 0.22)
	draw_colored_polygon(corners, fill)
	var outline := corners.duplicate()
	outline.append(corners[0])
	draw_polyline(outline, Color(SIDE_OUTLINES[side], 0.8), 2.0, true)
	# Destination marker.
	if _curr.has_destination:
		var dest_local := _curr.destination - position
		draw_dashed_line(Vector2.ZERO, dest_local, Color(1, 1, 1, 0.7), 2.0, 10.0)
		draw_circle(dest_local, 7.0, Color(1, 1, 1, 0.8))
		if _curr.has_target_facing:
			var tf := Vector2.from_angle(_curr.target_facing)
			draw_line(dest_local, dest_local + tf * 30.0, Color(1, 1, 1, 0.9), 3.0, true)


func _draw_overlay() -> void:
	var forward := Vector2.from_angle(_facing)
	var right := forward.orthogonal()
	var half_front := right * footprint.x * 0.5
	var half_depth := forward * footprint.y * 0.5
	var corners := PackedVector2Array([
		half_depth + half_front, half_depth - half_front, -half_depth - half_front, -half_depth + half_front])
	var base := SIDE_COLORS[side]
	if selected:
		var pulse := 0.6 + 0.4 * sin(_time * 5.0)
		var sel := PackedVector2Array()
		for p in corners:
			sel.append(p * 1.18)
		sel.append(sel[0])
		_overlay.draw_polyline(sel, Color(1.0, 0.95, 0.55, pulse), 4.0, true)
	# Facing arrow in front of the formation (shape, not only colour).
	# Push the arrow past soldier heads when facing up the screen.
	var lift := forward * (maxf(0.0, -forward.y) * 44.0)
	var tip := half_depth + lift + forward * 26.0
	var back := half_depth + lift + forward * 8.0
	var arrow := PackedVector2Array([tip, back + right * 12.0, back - right * 12.0])
	_overlay.draw_colored_polygon(arrow, Color(1, 1, 1, 0.85))
	_overlay.draw_polyline(PackedVector2Array([arrow[0], arrow[1], arrow[2], arrow[0]]), Color(0, 0, 0, 0.6), 1.5, true)
	# Faction marker behind the block: Rome = square standard, Carthage = triangular pennant.
	var pole_base := -half_depth - forward * 10.0 + half_front * 0.8
	var pole_top := pole_base + Vector2(0, -46)
	_overlay.draw_line(pole_base, pole_top, Color(0.2, 0.13, 0.07), 3.0, true)
	if side == Formation.Side.ROME:
		_overlay.draw_rect(Rect2(pole_top + Vector2(2, 0), Vector2(18, 18)), base)
		_overlay.draw_rect(Rect2(pole_top + Vector2(2, 0), Vector2(18, 18)), SIDE_OUTLINES[side], false, 1.5)
	else:
		var pennant := PackedVector2Array([pole_top, pole_top + Vector2(24, 9), pole_top + Vector2(0, 18)])
		_overlay.draw_colored_polygon(pennant, base)
		_overlay.draw_polyline(PackedVector2Array([pennant[0], pennant[1], pennant[2]]), SIDE_OUTLINES[side], 1.5, true)
	if facing_preview_active:
		var a := facing_preview_from - position
		var b := facing_preview_to - position
		var dir := (b - a).normalized()
		_overlay.draw_line(a, b, Color(1, 0.95, 0.55, 0.95), 5.0, true)
		var side_v := dir.orthogonal() * 14.0
		_overlay.draw_colored_polygon(PackedVector2Array([b + dir * 18.0, b + side_v, b - side_v]), Color(1, 0.95, 0.55, 0.95))
