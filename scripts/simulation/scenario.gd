class_name Scenario
extends RefCounted
## A battle scenario loaded from data/battles/*.json (ARCHITECTURE.md §11).
## Holds the ready-to-run BattleState plus presentation metadata (labels, side names).
## The simulation never reads this file format itself.

var id: String
var title: String
var status: String
var notes: PackedStringArray = []
var player_side: int
var ai_side: int
var state: BattleState
var labels: Dictionary = {}  ## formation id -> display label
var commander_names: Dictionary = {}  ## commander id -> name
var load_errors: PackedStringArray = []


static func load_file(path: String) -> Scenario:
	var s := Scenario.new()
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		s.load_errors.append("cannot read %s" % path)
		return s
	var data: Variant = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY:
		s.load_errors.append("%s is not a JSON object" % path)
		return s
	s._build(data)
	return s


func is_valid() -> bool:
	return load_errors.is_empty() and state != null


func _build(data: Dictionary) -> void:
	for key in ["id", "seed", "player_side", "ai_side", "bounds", "commanders", "formations"]:
		if not data.has(key):
			load_errors.append("missing key '%s'" % key)
	if not load_errors.is_empty():
		return
	id = data["id"]
	title = data.get("title", id)
	status = data.get("status", "")
	for n in data.get("notes", []):
		notes.append(str(n))
	player_side = _side(data["player_side"])
	ai_side = _side(data["ai_side"])
	state = BattleState.new(int(data["seed"]))
	var b: Array = data["bounds"]
	state.bounds = Rect2(b[0], b[1], b[2], b[3])
	var commander_ids := {}
	for c: Dictionary in data["commanders"]:
		state.add_commander(Commander.new(int(c["id"]), _side(c["side"]), _vec(c["position"])))
		commander_names[int(c["id"])] = c.get("name", "")
		commander_ids[int(c["id"])] = true
	var seen := {}
	for d: Dictionary in data["formations"]:
		var fid := int(d["id"])
		if seen.has(fid):
			load_errors.append("duplicate formation id %d" % fid)
			continue
		seen[fid] = true
		var category := _category(d["category"])
		var f := Formation.create(fid, _side(d["side"]), StringName(d["unit_type"]), category,
			_vec(d["position"]), deg_to_rad(float(d["facing_deg"])), state.params)
		if d.has("footprint"):
			f.footprint = _vec(d["footprint"])
		if d.has("power"):
			f.power = float(d["power"])
		if d.has("commander"):
			f.commander_id = int(d["commander"])
			if not commander_ids.has(f.commander_id):
				load_errors.append("formation %d: unknown commander %d" % [fid, f.commander_id])
		if not state.bounds.has_point(f.position):
			load_errors.append("formation %d starts outside the field" % fid)
		state.add_formation(f)
		labels[fid] = d.get("label", "#%d" % fid)


func _side(name: String) -> int:
	match name:
		"ROME":
			return Formation.Side.ROME
		"CARTHAGE":
			return Formation.Side.CARTHAGE
	load_errors.append("unknown side '%s'" % name)
	return Formation.Side.ROME


func _category(name: String) -> int:
	match name:
		"INFANTRY":
			return SimParams.Category.INFANTRY
		"CAVALRY":
			return SimParams.Category.CAVALRY
	load_errors.append("unknown category '%s'" % name)
	return SimParams.Category.INFANTRY


static func _vec(a: Array) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))
