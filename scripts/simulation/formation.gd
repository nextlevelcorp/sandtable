class_name Formation
extends RefCounted
## Authoritative state of one formation (a block of soldiers, not a sprite).
## Rules that change it live in BattleState (SIM_MODEL.md).

enum Side { ROME, CARTHAGE }
## RETREATING = ordered, controlled withdrawal. ROUTED = loss of organised resistance.
enum Condition { ORGANISED, DISORDERED, RETREATING, ROUTED, DISPERSED }
enum ContactSide { FRONT, FLANK, REAR }

var id: int
var side: int  ## Side
var unit_type: StringName
var category: int  ## SimParams.Category
var position: Vector2
var facing: float  ## Radians, 0 = +X (east), clockwise positive (screen space).
var footprint: Vector2  ## Frontage (width) x depth in world units.
var speed: float  ## World units per second when organised.
var turn_rate: float  ## Radians per second.
var power: float = 1.0
var condition: int = Condition.ORGANISED

var strength: float = 1.0  ## Fraction of starting effective strength (abstraction, not head count).
var cohesion: float = 1.0  ## Formation integrity 0..1.
var morale: float = 100.0  ## Willingness to fight 0..100.
var commander_id: int = -1

# Current order state (after delivery).
var destination: Vector2
var has_destination: bool = false
var target_facing: float
var has_target_facing: bool = false
var engage_target: int = -1
var pursuing: bool = false

# Derived each tick (read-only for presentation/AAR).
var contacts: Dictionary = {}  ## enemy id -> ContactSide (side of THIS formation that is touched)
var attacking: int = -1        ## enemy id this formation strikes this tick
var free_escape_sectors: int = 8
var encircled: bool = false


func _init(p_id: int, p_side: int, p_unit_type: StringName, p_position: Vector2, p_facing: float,
		p_footprint: Vector2 = Vector2(96.0, 40.0), p_speed: float = 40.0, p_turn_rate: float = 1.2,
		p_category: int = 0) -> void:
	id = p_id
	side = p_side
	unit_type = p_unit_type
	position = p_position
	facing = p_facing
	footprint = p_footprint
	speed = p_speed
	turn_rate = p_turn_rate
	category = p_category
	destination = p_position
	target_facing = p_facing


## Build a formation from category defaults in SimParams.
static func create(p_id: int, p_side: int, p_unit_type: StringName, p_category: int,
		p_position: Vector2, p_facing: float, params: SimParams) -> Formation:
	var f := Formation.new(p_id, p_side, p_unit_type, p_position, p_facing,
		params.stat(p_category, "footprint"), params.stat(p_category, "speed"),
		params.stat(p_category, "turn_rate"), p_category)
	f.power = params.stat(p_category, "power")
	f.morale = params.morale_max
	return f


func is_moving() -> bool:
	return has_destination


func is_active() -> bool:
	return condition != Condition.DISPERSED


## Can deliver organised attacks and block escape routes.
func is_fighting() -> bool:
	return condition == Condition.ORGANISED or condition == Condition.DISORDERED


func forward() -> Vector2:
	return Vector2.from_angle(facing)


func copy() -> Formation:
	var f := Formation.new(id, side, unit_type, position, facing, footprint, speed, turn_rate, category)
	f.power = power
	f.condition = condition
	f.strength = strength
	f.cohesion = cohesion
	f.morale = morale
	f.commander_id = commander_id
	f.destination = destination
	f.has_destination = has_destination
	f.target_facing = target_facing
	f.has_target_facing = has_target_facing
	f.engage_target = engage_target
	f.pursuing = pursuing
	f.contacts = contacts.duplicate()
	f.attacking = attacking
	f.free_escape_sectors = free_escape_sectors
	f.encircled = encircled
	return f
