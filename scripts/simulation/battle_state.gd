class_name BattleState
extends RefCounted
## Authoritative battle state, advanced in fixed ticks by step().
## Never reads input, nodes, rendering or wall-clock time (ARCHITECTURE.md §3, §7).
## M1: orders apply immediately; WEGO phases and command delay come in M2/M3.

const TICK_SECONDS: float = 0.1
const ARRIVE_DISTANCE: float = 0.5
const RETREAT_SPEED_FACTOR: float = 0.75

var tick: int = 0
var formations: Array[Formation] = []


func add_formation(formation: Formation) -> void:
	formations.append(formation)
	formations.sort_custom(func(a: Formation, b: Formation) -> bool: return a.id < b.id)


func get_formation(formation_id: int) -> Formation:
	for f in formations:
		if f.id == formation_id:
			return f
	return null


## Move to a point; the formation faces its direction of travel, then turns to
## final_facing on arrival if given (pass NAN for "keep facing of travel").
func order_move(formation_id: int, target: Vector2, final_facing: float = NAN) -> void:
	var f := get_formation(formation_id)
	if f == null:
		return
	f.condition = Formation.Condition.ORGANISED
	f.destination = target
	f.has_destination = f.position.distance_to(target) > ARRIVE_DISTANCE
	f.has_target_facing = not is_nan(final_facing)
	if f.has_target_facing:
		f.target_facing = final_facing


## Turn in place.
func order_face(formation_id: int, new_facing: float) -> void:
	var f := get_formation(formation_id)
	if f == null:
		return
	f.has_destination = false
	f.target_facing = new_facing
	f.has_target_facing = true


func order_hold(formation_id: int) -> void:
	var f := get_formation(formation_id)
	if f == null:
		return
	f.has_destination = false
	f.has_target_facing = false
	f.condition = Formation.Condition.ORGANISED


## Controlled withdrawal: move backwards while keeping the facing toward the enemy.
func order_retreat(formation_id: int, distance: float) -> void:
	var f := get_formation(formation_id)
	if f == null:
		return
	f.destination = f.position - Vector2.from_angle(f.facing) * distance
	f.has_destination = true
	f.target_facing = f.facing
	f.has_target_facing = true
	f.condition = Formation.Condition.RETREATING


func step() -> void:
	for f in formations:
		_step_formation(f)
	tick += 1


func _step_formation(f: Formation) -> void:
	var max_turn := f.turn_rate * TICK_SECONDS
	if f.has_destination:
		var to_target := f.destination - f.position
		var dist := to_target.length()
		var retreating := f.condition == Formation.Condition.RETREATING
		if not retreating:
			var travel_facing := to_target.angle()
			f.facing = _turn_toward(f.facing, travel_facing, max_turn)
			# Only advance once roughly facing the direction of travel.
			if absf(angle_difference(f.facing, travel_facing)) > PI / 4.0:
				return
		var move_speed := f.speed * (RETREAT_SPEED_FACTOR if retreating else 1.0)
		var step_len := move_speed * TICK_SECONDS
		if dist <= step_len:
			f.position = f.destination
			f.has_destination = false
			if retreating:
				f.condition = Formation.Condition.ORGANISED
		else:
			f.position += to_target / dist * step_len
	elif f.has_target_facing:
		f.facing = _turn_toward(f.facing, f.target_facing, max_turn)
		if is_equal_approx(angle_difference(f.facing, f.target_facing), 0.0):
			f.has_target_facing = false


static func _turn_toward(current: float, target: float, max_delta: float) -> float:
	var diff := angle_difference(current, target)
	if absf(diff) <= max_delta:
		return wrapf(target, -PI, PI)
	return wrapf(current + signf(diff) * max_delta, -PI, PI)


## Deterministic text summary used by tests and diagnostics.
func snapshot_text() -> String:
	var parts: PackedStringArray = ["tick=%d" % tick]
	for f in formations:
		parts.append("%d:%.4f,%.4f,%.4f,%d" % [f.id, f.position.x, f.position.y, f.facing, f.condition])
	return ";".join(parts)


func copy_formations() -> Array[Formation]:
	var out: Array[Formation] = []
	for f in formations:
		out.append(f.copy())
	return out
