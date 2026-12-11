class_name Commander
extends RefCounted
## A commander: source of orders and of morale support nearby (SIM_MODEL.md).

var id: int
var side: int  ## Formation.Side
var position: Vector2


func _init(p_id: int, p_side: int, p_position: Vector2) -> void:
	id = p_id
	side = p_side
	position = p_position
