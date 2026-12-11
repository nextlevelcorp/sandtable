class_name BattleState
extends RefCounted
## Authoritative battle state, advanced in fixed ticks by step().
## Never reads input, nodes, rendering or wall-clock time (ARCHITECTURE.md §3, §7).
## Tick pipeline (fixed order): deliver orders -> move -> contacts -> combat ->
## encirclement -> morale -> conditions. Rules: SIM_MODEL.md.

const TICK_SECONDS: float = SimParams.TICK_SECONDS
const ARRIVE_DISTANCE: float = 0.5
const ROUT_FLEE_RADIUS: float = 500.0

var params: SimParams
var tick: int = 0
var seed_value: int
var rng := RandomNumberGenerator.new()
var bounds := Rect2(0, 0, 2048, 1280)
var formations: Array[Formation] = []
var commanders: Array[Commander] = []
var pending_orders: Array[Order] = []
var events: Array[BattleEvent] = []

var _next_order_id: int = 1


func _init(p_seed: int = 1, p_params: SimParams = null) -> void:
	params = p_params if p_params != null else SimParams.new()
	seed_value = p_seed
	rng.seed = p_seed


# --- Setup -------------------------------------------------------------------

func add_formation(formation: Formation) -> void:
	formations.append(formation)
	formations.sort_custom(func(a: Formation, b: Formation) -> bool: return a.id < b.id)


func add_commander(commander: Commander) -> void:
	commanders.append(commander)
	commanders.sort_custom(func(a: Commander, b: Commander) -> bool: return a.id < b.id)


func get_formation(formation_id: int) -> Formation:
	for f in formations:
		if f.id == formation_id:
			return f
	return null


func commander_for(f: Formation) -> Commander:
	for c in commanders:
		if c.id == f.commander_id:
			return c
	for c in commanders:
		if c.side == f.side:
			return c
	return null


# --- Orders with command delay -------------------------------------------------

## Queue an order; it takes effect at its delivery tick (never earlier).
func issue_order(order: Order) -> Order:
	var f := get_formation(order.formation_id)
	if f == null or not f.is_active():
		return null
	order.id = _next_order_id
	_next_order_id += 1
	order.issue_tick = tick
	order.delivery_tick = tick + order_delay_ticks(f)
	pending_orders.append(order)
	_emit(BattleEvent.ORDER_ISSUED, f.id, order.target_id,
		{"order": order.id, "type": order.type_name(), "delivery_tick": order.delivery_tick})
	return order


func order_delay_ticks(f: Formation) -> int:
	var c := commander_for(f)
	if c == null:
		return params.no_commander_delay_ticks
	var travel_s := c.position.distance_to(f.position) / params.messenger_speed
	return params.order_base_delay_ticks + ceili(travel_s / TICK_SECONDS)


## Latest undelivered order for a formation, or null.
func pending_order_for(formation_id: int) -> Order:
	var found: Order = null
	for o in pending_orders:
		if o.formation_id == formation_id:
			found = o
	return found


# --- Immediate order application (used on delivery and for scenario setup) ---

func order_move(formation_id: int, target: Vector2, final_facing: float = NAN) -> void:
	var f := get_formation(formation_id)
	if f == null:
		return
	_end_retreat(f)
	f.engage_target = -1
	f.pursuing = false
	f.destination = bounds.grow(-1.0).get_center() if not bounds.has_point(target) else target
	f.has_destination = f.position.distance_to(f.destination) > ARRIVE_DISTANCE
	f.has_target_facing = not is_nan(final_facing)
	if f.has_target_facing:
		f.target_facing = final_facing


func order_face(formation_id: int, new_facing: float) -> void:
	var f := get_formation(formation_id)
	if f == null:
		return
	_end_retreat(f)
	f.engage_target = -1
	f.pursuing = false
	f.has_destination = false
	f.target_facing = new_facing
	f.has_target_facing = true


func order_hold(formation_id: int) -> void:
	var f := get_formation(formation_id)
	if f == null:
		return
	_end_retreat(f)
	f.engage_target = -1
	f.pursuing = false
	f.has_destination = false
	f.has_target_facing = false


## Controlled withdrawal: move backwards while keeping the facing toward the enemy.
func order_retreat(formation_id: int, distance: float) -> void:
	var f := get_formation(formation_id)
	if f == null or not f.is_fighting():
		return
	f.engage_target = -1
	f.pursuing = false
	f.destination = f.position - f.forward() * distance
	f.has_destination = true
	f.target_facing = f.facing
	f.has_target_facing = true
	_set_condition(f, Formation.Condition.RETREATING)


func order_engage(formation_id: int, target_id: int) -> void:
	var f := get_formation(formation_id)
	var t := get_formation(target_id)
	if f == null or t == null or t.side == f.side:
		return
	_end_retreat(f)
	f.engage_target = target_id
	f.has_destination = true
	f.destination = t.position
	f.has_target_facing = false


func _end_retreat(f: Formation) -> void:
	if f.condition == Formation.Condition.RETREATING:
		_set_condition(f, Formation.Condition.ORGANISED)


func _apply_order(o: Order) -> void:
	match o.type:
		Order.Type.MOVE:
			order_move(o.formation_id, o.target_position, o.facing)
		Order.Type.FACE:
			order_face(o.formation_id, o.facing)
		Order.Type.HOLD:
			order_hold(o.formation_id)
		Order.Type.RETREAT:
			order_retreat(o.formation_id, o.distance)
		Order.Type.ENGAGE:
			order_engage(o.formation_id, o.target_id)


# --- Tick ----------------------------------------------------------------------

func step() -> void:
	_deliver_orders()
	for f in formations:
		_move(f)
	_update_contacts()
	_resolve_combat()
	_update_encirclement()
	_update_morale()
	_update_conditions()
	tick += 1


func _deliver_orders() -> void:
	var still: Array[Order] = []
	for o in pending_orders:
		if o.delivery_tick > tick:
			still.append(o)
			continue
		o.status = Order.Status.DELIVERED
		var f := get_formation(o.formation_id)
		# A routed or dispersed formation no longer obeys orders.
		var obeyed := f != null and (f.is_fighting() or f.condition == Formation.Condition.RETREATING)
		if obeyed:
			_apply_order(o)
		_emit(BattleEvent.ORDER_RECEIVED, o.formation_id, o.target_id,
			{"order": o.id, "type": o.type_name(), "obeyed": obeyed})
	pending_orders = still


# --- Movement --------------------------------------------------------------------

func _move(f: Formation) -> void:
	if not f.is_active():
		return
	if f.condition == Formation.Condition.ROUTED:
		_move_routed(f)
		return
	var retreating := f.condition == Formation.Condition.RETREATING
	if f.engage_target >= 0:
		var t := get_formation(f.engage_target)
		if t == null or not t.is_active():
			f.engage_target = -1
			f.pursuing = false
			f.has_destination = false
		else:
			var was_pursuing := f.pursuing
			f.pursuing = t.condition == Formation.Condition.ROUTED
			if f.pursuing and not was_pursuing:
				_emit(BattleEvent.PURSUIT_STARTED, f.id, t.id)
			f.destination = t.position
			f.has_destination = not f.contacts.has(t.id)
	# Pinned: a formation in contact cannot manoeuvre except by retreating.
	if not f.contacts.is_empty() and not retreating:
		return
	var max_turn := f.turn_rate * TICK_SECONDS
	if f.has_destination:
		var to_target := f.destination - f.position
		var dist := to_target.length()
		if not retreating:
			var travel_facing := to_target.angle()
			f.facing = _turn_toward(f.facing, travel_facing, max_turn)
			# Only advance once roughly facing the direction of travel.
			if absf(angle_difference(f.facing, travel_facing)) > PI / 4.0:
				return
		var move_speed := f.speed * (params.retreat_speed_mult if retreating else 1.0)
		var step_len := minf(move_speed * TICK_SECONDS, dist)
		var dir := to_target / dist if dist > 0.0 else Vector2.ZERO
		var allowed := _free_step(f, dir, step_len)
		f.position += dir * allowed
		if allowed >= dist - 0.0001 and f.engage_target < 0:
			f.position = f.destination
			f.has_destination = false
			if retreating:
				_set_condition(f, Formation.Condition.ORGANISED)
	elif f.has_target_facing:
		f.facing = _turn_toward(f.facing, f.target_facing, max_turn)
		if is_equal_approx(angle_difference(f.facing, f.target_facing), 0.0):
			f.has_target_facing = false


## Longest distance up to step_len along dir without overlapping another footprint.
func _free_step(f: Formation, dir: Vector2, step_len: float) -> float:
	if not _blocked_at(f, f.position + dir * step_len):
		return step_len
	var lo := 0.0
	var hi := step_len
	for i in 6:
		var mid := (lo + hi) * 0.5
		if _blocked_at(f, f.position + dir * mid):
			hi = mid
		else:
			lo = mid
	return lo


func _blocked_at(f: Formation, pos: Vector2) -> bool:
	for o in formations:
		if o == f or not o.is_active() or o.condition == Formation.Condition.ROUTED:
			continue
		if TacticalGeometry.footprint_overlaps_at(f, pos, o):
			# Already overlapping (e.g. spawned that way): do not lock both in place.
			if TacticalGeometry.footprint_overlaps_at(f, f.position, o):
				continue
			return true
	return false


func _move_routed(f: Formation) -> void:
	var away := Vector2.ZERO
	for e in formations:
		if e.side == f.side or not e.is_fighting():
			continue
		var d := f.position - e.position
		var dist := d.length()
		if dist < ROUT_FLEE_RADIUS and dist > 0.0:
			away += d / dist * (ROUT_FLEE_RADIUS - dist)
	if away.length_squared() > 0.0:
		f.facing = away.angle()
	f.has_destination = false
	f.position += f.forward() * f.speed * params.rout_speed_mult * TICK_SECONDS
	if not bounds.has_point(f.position):
		_disperse(f, "left_field")


static func _turn_toward(current: float, target: float, max_delta: float) -> float:
	var diff := angle_difference(current, target)
	if absf(diff) <= max_delta:
		return wrapf(target, -PI, PI)
	return wrapf(current + signf(diff) * max_delta, -PI, PI)


# --- Contacts and combat -----------------------------------------------------------

func _update_contacts() -> void:
	var previous: Dictionary = {}
	for f in formations:
		previous[f.id] = f.contacts
		f.contacts = {}
	for i in formations.size():
		var a := formations[i]
		if not a.is_active():
			continue
		for j in range(i + 1, formations.size()):
			var b := formations[j]
			if not b.is_active() or a.side == b.side:
				continue
			if TacticalGeometry.footprints_touch(a, b, params.contact_margin):
				a.contacts[b.id] = TacticalGeometry.contact_side(a, b.position)
				b.contacts[a.id] = TacticalGeometry.contact_side(b, a.position)
	for i in formations.size():
		var a := formations[i]
		for b_id: int in a.contacts:
			var b := get_formation(b_id)
			if not (previous[a.id] as Dictionary).has(b_id):
				# Shock of being struck on the flank or rear by a fighting enemy.
				if b.is_fighting():
					a.morale = maxf(0.0, a.morale - params.side_morale_shock[a.contacts[b_id]])
				if a.id < b_id:
					_emit(BattleEvent.CONTACT_STARTED, a.id, b_id, {
						"side_a": _side_name(a.contacts[b_id]), "side_b": _side_name(b.contacts[a.id])})
		for b_id: int in previous[a.id]:
			if not a.contacts.has(b_id) and a.id < b_id:
				_emit(BattleEvent.CONTACT_ENDED, a.id, b_id)


func _resolve_combat() -> void:
	var losses: Dictionary = {}
	for a in formations:
		a.attacking = -1
		if not a.is_fighting():
			continue
		var target := _pick_target(a)
		if target == null:
			continue
		a.attacking = target.id
		var side: int = target.contacts[a.id]
		var dmg := params.base_damage_per_s * TICK_SECONDS * a.strength * a.power
		dmg *= params.matchup[a.category][target.category]
		dmg *= params.side_damage_mult[side]
		dmg *= 0.5 + 0.5 * a.cohesion
		if a.condition == Formation.Condition.DISORDERED:
			dmg *= params.disordered_attack_mult
		if target.condition == Formation.Condition.ROUTED:
			dmg *= params.pursuit_damage_mult
		dmg *= 1.0 + params.damage_variance * (rng.randf() * 2.0 - 1.0)
		losses[target.id] = float(losses.get(target.id, 0.0)) + dmg
		if a.pursuing:
			a.cohesion = maxf(0.0, a.cohesion - params.pursuit_cohesion_cost_per_s * TICK_SECONDS)
	for f in formations:
		if not losses.has(f.id):
			continue
		var loss: float = losses[f.id]
		f.strength = maxf(0.0, f.strength - loss)
		f.cohesion = maxf(0.0, f.cohesion - loss * params.cohesion_per_strength)
		f.morale = maxf(0.0, f.morale - loss * params.morale_per_strength)


## An attacker strikes only an enemy touching its front; prefers its engage target.
func _pick_target(a: Formation) -> Formation:
	var best: Formation = null
	for e_id: int in a.contacts:
		if a.contacts[e_id] != Formation.ContactSide.FRONT:
			continue
		var e := get_formation(e_id)
		if e.id == a.engage_target:
			return e
		if best == null or e.id < best.id:
			best = e
	return best


# --- Encirclement and morale ---------------------------------------------------------

func _update_encirclement() -> void:
	var n := params.escape_sectors
	for f in formations:
		if not f.is_active():
			continue
		var free := 0
		for s in n:
			if not _escape_blocked(f, Vector2.from_angle(TAU * s / n)):
				free += 1
		var was := f.encircled
		f.free_escape_sectors = free
		f.encircled = free <= params.encircled_free_sectors
		if f.encircled != was:
			_emit(BattleEvent.ENCIRCLEMENT_CHANGED, f.id, -1, {"encircled": f.encircled, "free_sectors": free})


## An escape direction is blocked by the field edge or by a fighting enemy whose
## footprint, grown by a lane clearance, covers points along the escape ray.
func _escape_blocked(f: Formation, dir: Vector2) -> bool:
	for k: float in [0.5, 0.75, 1.0]:
		var p := f.position + dir * params.escape_probe_distance * k
		if not bounds.has_point(p):
			return true
		for e in formations:
			if e.side == f.side or not e.is_fighting():
				continue
			if TacticalGeometry.point_in_footprint(e, p, params.escape_lane_clearance):
				return true
	return false


func _update_morale() -> void:
	var n := float(params.escape_sectors)
	for f in formations:
		if not f.is_active():
			continue
		var delta := 0.0
		for e_id: int in f.contacts:
			if get_formation(e_id).is_fighting():
				delta -= params.side_threat_per_s[f.contacts[e_id]] * TICK_SECONDS
		if f.contacts.is_empty():
			delta += params.morale_recovery_per_s * TICK_SECONDS
			var c := commander_for(f)
			if c != null and c.position.distance_to(f.position) <= params.commander_radius:
				delta += params.commander_recovery_bonus_per_s * TICK_SECONDS
			if not f.is_moving() and f.is_fighting():
				f.cohesion = minf(1.0, f.cohesion + 0.02 * TICK_SECONDS)
		else:
			# Pressure grows once more than half the escape directions are closed.
			var blocked := 1.0 - f.free_escape_sectors / n
			var pressure := maxf(0.0, blocked - 0.5) / 0.5
			delta -= params.encirclement_morale_per_s * pressure * pressure * TICK_SECONDS
		f.morale = clampf(f.morale + delta, 0.0, params.morale_max)


func _update_conditions() -> void:
	for f in formations:
		if not f.is_active():
			continue
		if f.strength <= params.dispersed_strength:
			_disperse(f, "losses")
			continue
		match f.condition:
			Formation.Condition.ROUTED:
				if f.morale >= params.morale_rally and f.contacts.is_empty() and _nearest_enemy_distance(f) > 300.0:
					_set_condition(f, Formation.Condition.DISORDERED)
					_emit(BattleEvent.RALLIED, f.id)
			_:
				if f.morale < params.morale_rout:
					_start_rout(f)
				elif f.condition == Formation.Condition.ORGANISED and f.morale < params.morale_waver:
					_set_condition(f, Formation.Condition.DISORDERED)
				elif f.condition == Formation.Condition.DISORDERED and f.morale >= params.morale_waver + 5.0:
					_set_condition(f, Formation.Condition.ORGANISED)


func _start_rout(f: Formation) -> void:
	_set_condition(f, Formation.Condition.ROUTED)
	f.engage_target = -1
	f.pursuing = false
	f.has_destination = false
	f.has_target_facing = false
	_emit(BattleEvent.ROUT_STARTED, f.id, -1, {"morale": snappedf(f.morale, 0.01)})
	for o in formations:
		if o != f and o.side == f.side and o.is_fighting() \
				and o.position.distance_to(f.position) <= params.rout_contagion_radius:
			o.morale = maxf(0.0, o.morale - params.rout_contagion)


func _disperse(f: Formation, reason: String) -> void:
	_set_condition(f, Formation.Condition.DISPERSED)
	f.has_destination = false
	f.contacts = {}
	_emit(BattleEvent.DISPERSED, f.id, -1, {"reason": reason})


func _nearest_enemy_distance(f: Formation) -> float:
	var best := INF
	for e in formations:
		if e.side != f.side and e.is_fighting():
			best = minf(best, e.position.distance_to(f.position))
	return best


func _set_condition(f: Formation, c: int) -> void:
	if f.condition == c:
		return
	var from: int = f.condition
	f.condition = c
	_emit(BattleEvent.CONDITION_CHANGED, f.id, -1, {
		"from": Formation.Condition.keys()[from], "to": Formation.Condition.keys()[c]})


func _emit(type: StringName, a: int = -1, b: int = -1, data: Dictionary = {}) -> void:
	events.append(BattleEvent.new(tick, type, a, b, data))


static func _side_name(side: int) -> String:
	return Formation.ContactSide.keys()[side]


# --- Diagnostics -------------------------------------------------------------------------

## Deterministic text summary used by tests and diagnostics.
func snapshot_text() -> String:
	var parts: PackedStringArray = ["tick=%d" % tick]
	for f in formations:
		parts.append("%d:%.4f,%.4f,%.4f,%d,%.5f,%.5f,%.4f" % [f.id, f.position.x, f.position.y, f.facing,
			f.condition, f.strength, f.cohesion, f.morale])
	return ";".join(parts)


func event_log_text() -> String:
	var lines: PackedStringArray = []
	for e in events:
		lines.append(str(e))
	return "\n".join(lines)


func copy_formations() -> Array[Formation]:
	var out: Array[Formation] = []
	for f in formations:
		out.append(f.copy())
	return out
