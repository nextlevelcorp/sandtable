class_name Order
extends RefCounted
## A command travelling from a commander to a formation (SIM_MODEL.md "Command delay").

enum Type { MOVE, FACE, HOLD, RETREAT, ENGAGE }
enum Status { PENDING, DELIVERED }

var id: int
var formation_id: int
var type: int  ## Type
var target_position: Vector2
var facing: float = NAN       ## MOVE: optional final facing; FACE: new facing
var target_id: int = -1       ## ENGAGE target
var distance: float = 0.0     ## RETREAT distance
var issue_tick: int
var delivery_tick: int
var status: int = Status.PENDING
var reason: String = ""       ## Why the issuer gave it (AI explanation, shown in the AAR).


static func move(formation_id: int, target: Vector2, final_facing: float = NAN) -> Order:
	var o := Order.new()
	o.formation_id = formation_id
	o.type = Type.MOVE
	o.target_position = target
	o.facing = final_facing
	return o


static func face(formation_id: int, new_facing: float) -> Order:
	var o := Order.new()
	o.formation_id = formation_id
	o.type = Type.FACE
	o.facing = new_facing
	return o


static func hold(formation_id: int) -> Order:
	var o := Order.new()
	o.formation_id = formation_id
	o.type = Type.HOLD
	return o


static func retreat(formation_id: int, p_distance: float) -> Order:
	var o := Order.new()
	o.formation_id = formation_id
	o.type = Type.RETREAT
	o.distance = p_distance
	return o


static func engage(formation_id: int, target_formation_id: int) -> Order:
	var o := Order.new()
	o.formation_id = formation_id
	o.type = Type.ENGAGE
	o.target_id = target_formation_id
	return o


func type_name() -> String:
	return Type.keys()[type]
