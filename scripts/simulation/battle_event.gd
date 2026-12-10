class_name BattleEvent
extends RefCounted
## Structured simulation event (ARCHITECTURE.md §5). Presentation and AAR read these.

const ORDER_ISSUED := &"ORDER_ISSUED"
const ORDER_RECEIVED := &"ORDER_RECEIVED"
const CONTACT_STARTED := &"CONTACT_STARTED"
const CONTACT_ENDED := &"CONTACT_ENDED"
const ENCIRCLEMENT_CHANGED := &"ENCIRCLEMENT_CHANGED"
const CONDITION_CHANGED := &"CONDITION_CHANGED"
const ROUT_STARTED := &"ROUT_STARTED"
const RALLIED := &"RALLIED"
const PURSUIT_STARTED := &"PURSUIT_STARTED"
const DISPERSED := &"DISPERSED"

var tick: int
var type: StringName
var a: int  ## main formation id (or -1)
var b: int  ## other formation id (or -1)
var data: Dictionary


func _init(p_tick: int, p_type: StringName, p_a: int = -1, p_b: int = -1, p_data: Dictionary = {}) -> void:
	tick = p_tick
	type = p_type
	a = p_a
	b = p_b
	data = p_data


func _to_string() -> String:
	return "%d %s %d %d %s" % [tick, type, a, b, JSON.stringify(data, "", true)]
