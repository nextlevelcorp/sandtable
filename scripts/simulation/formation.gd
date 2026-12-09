class_name Formation
extends RefCounted
## Authoritative state of one formation (a block of soldiers, not a sprite).
## M1 scope: position, facing and a move/face order only. Morale, combat and
## command delay arrive in M2 (SIM_MODEL.md).

enum Side { ROME, CARTHAGE }
enum Condition { ORGANISED, RETREATING }

var id: int
var side: Side
var unit_type: StringName
var position: Vector2
var facing: float  ## Radians, 0 = +X (east), clockwise positive (screen space).
var footprint: Vector2  ## Frontage (width) x depth in world units.
var speed: float  ## World units per second when organised.
var turn_rate: float  ## Radians per second.
var condition: Condition = Condition.ORGANISED

var destination: Vector2
var has_destination: bool = false
var target_facing: float
var has_target_facing: bool = false


func _init(p_id: int, p_side: int, p_unit_type: StringName, p_position: Vector2, p_facing: float,
		p_footprint: Vector2 = Vector2(96.0, 40.0), p_speed: float = 40.0, p_turn_rate: float = 1.2) -> void:
	id = p_id
	side = p_side as Side
	unit_type = p_unit_type
	position = p_position
	facing = p_facing
	footprint = p_footprint
	speed = p_speed
	turn_rate = p_turn_rate
	destination = p_position
	target_facing = p_facing


func is_moving() -> bool:
	return has_destination


func copy() -> Formation:
	var f := Formation.new(id, side, unit_type, position, facing, footprint, speed, turn_rate)
	f.condition = condition
	f.destination = destination
	f.has_destination = has_destination
	f.target_facing = target_facing
	f.has_target_facing = has_target_facing
	return f
