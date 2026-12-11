class_name SimpleAI
extends RefCounted
## Basic opponent (BATTLE_SPEC.md "AI"). Produces ordinary Orders from the same state the
## player sees; the orders then pass through the same delay and obedience rules.
## No hidden bonuses, no randomness: the same state always gives the same plan.
## Priorities (each order carries a human-readable `reason` for the AAR):
##  1. A badly hurt formation in contact withdraws.
##  2. Cavalry first rides to a point behind the nearest enemy, then attacks from there.
##  3. Every other formation attacks the nearest enemy that is still fighting.

const RETREAT_STRENGTH := 0.3
const RETREAT_DISTANCE := 160.0
const REAR_MARGIN := 70.0
const REAR_ARRIVED_DISTANCE := 100.0


static func plan(state: BattleState, side: int) -> Array[Order]:
	var orders: Array[Order] = []
	for f in state.formations:  # id order
		if f.side != side or not f.is_fighting():
			continue
		if state.pending_order_for(f.id) != null:
			continue  # An order is still on its way; do not pile up commands.
		var o := _plan_formation(state, f)
		if o != null:
			orders.append(o)
	return orders


static func _plan_formation(state: BattleState, f: Formation) -> Order:
	if f.strength < RETREAT_STRENGTH and not f.contacts.is_empty():
		var r := Order.retreat(f.id, RETREAT_DISTANCE)
		r.reason = "heavily damaged: withdraw"
		return r
	var target := _nearest_enemy(state, f)
	if target == null:
		return null
	if f.category == SimParams.Category.CAVALRY:
		var rear := _rear_point(f, target)
		if f.position.distance_to(rear) > REAR_ARRIVED_DISTANCE and f.contacts.is_empty():
			if f.has_destination and f.destination.distance_to(rear) < 60.0:
				return null  # Already riding there.
			var m := Order.move(f.id, rear, (target.position - rear).angle())
			m.reason = "flank manoeuvre: ride behind nearest enemy #%d" % target.id
			return m
	if f.engage_target == target.id:
		return null  # Already attacking it.
	var e := Order.engage(f.id, target.id)
	e.target_position = target.position
	e.reason = "attack nearest enemy #%d" % target.id
	return e


static func _nearest_enemy(state: BattleState, f: Formation) -> Formation:
	var best: Formation = null
	var best_d := INF
	for e in state.formations:
		if e.side == f.side or not e.is_fighting():
			continue
		var d := f.position.distance_to(e.position)
		if d < best_d:
			best_d = d
			best = e
	return best


static func _rear_point(f: Formation, target: Formation) -> Vector2:
	return target.position - target.forward() * (target.footprint.y * 0.5 + f.footprint.y * 0.5 + REAR_MARGIN)
