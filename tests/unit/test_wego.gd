extends TestCase
## WEGO round flow, victory rules and the basic AI (GDD.md §4, BATTLE_SPEC.md).

const INF := SimParams.Category.INFANTRY
const CAV := SimParams.Category.CAVALRY
const ROME := Formation.Side.ROME
const CAR := Formation.Side.CARTHAGE


func _state(seed_value: int = 5) -> BattleState:
	var s := BattleState.new(seed_value)
	s.bounds = Rect2(-4000, -4000, 8000, 8000)
	return s


func _add(s: BattleState, id: int, side: int, cat: int, pos: Vector2, facing: float) -> Formation:
	var f := Formation.create(id, side, &"test", cat, pos, facing, s.params)
	s.add_formation(f)
	return f


## Two commanders, two infantry each, facing each other across 600 units.
func _armies() -> BattleState:
	var s := _state()
	s.add_commander(Commander.new(1, ROME, Vector2(0, -700)))
	s.add_commander(Commander.new(2, CAR, Vector2(0, 700)))
	_add(s, 1, ROME, INF, Vector2(-80, -300), PI / 2.0)
	_add(s, 2, ROME, INF, Vector2(80, -300), PI / 2.0)
	_add(s, 3, CAR, INF, Vector2(-80, 300), -PI / 2.0)
	_add(s, 4, CAR, INF, Vector2(80, 300), -PI / 2.0)
	return s


func test_orders_only_in_planning_and_time_stands_still() -> void:
	var s := _armies()
	var w := WegoController.new(s)
	check(w.plan_order(Order.move(1, Vector2(0, 0))), "draft accepted while planning")
	check(w.draft_count() == 1, "one draft")
	check(s.tick == 0 and s.pending_orders.is_empty(), "drafting changes nothing in the simulation")
	check(w.plan_order(Order.move(1, Vector2(50, 0))) and w.draft_count() == 1, "a new draft replaces the old one")
	w.commit()
	check(not w.plan_order(Order.hold(2)), "no drafting during resolution")
	check(not w.commit(), "cannot commit twice")


func test_commit_issues_both_sides_on_the_same_tick() -> void:
	var s := _armies()
	var w := WegoController.new(s)
	w.plan_order(Order.move(1, Vector2(0, -100)))
	w.commit([CAR])
	check(w.phase == WegoController.Phase.RESOLUTION, "resolution starts")
	var ticks := {}
	for o in w.committed_orders:
		ticks[o.issue_tick] = true
	check(ticks.size() == 1 and ticks.has(0), "all orders issued on tick 0")
	var sides := {}
	for o in w.committed_orders:
		sides[s.get_formation(o.formation_id).side] = true
	check(sides.has(ROME) and sides.has(CAR), "both sides have orders (player + AI)")
	for o in w.committed_orders:
		check(o.delivery_tick > o.issue_tick, "no order is instant")


func test_phase_flow_and_round_counter() -> void:
	var s := _armies()
	var w := WegoController.new(s)
	check(w.phase == WegoController.Phase.PLANNING and w.round_index == 1, "starts in planning, round 1")
	w.commit()
	w.resolve_round()
	check(w.phase == WegoController.Phase.ROUND_REVIEW, "round review after the window")
	check(s.tick == s.params.round_ticks, "exactly one window simulated (%d)" % s.tick)
	check(w.next_round() and w.phase == WegoController.Phase.PLANNING and w.round_index == 2, "round 2 planning")
	check(not w.next_round(), "next_round only from review")


func test_commit_order_does_not_depend_on_planning_order() -> void:
	var logs: Array[String] = []
	for flip in [false, true]:
		var s := _armies()
		var w := WegoController.new(s)
		var orders: Array[Order] = [Order.move(1, Vector2(0, -100)), Order.move(3, Vector2(0, 100)), Order.move(2, Vector2(60, -150))]
		if flip:
			orders.reverse()
		for o in orders:
			w.plan_order(o)
		w.commit()
		w.resolve_round()
		logs.append(s.snapshot_text() + s.event_log_text())
	check(logs[0] == logs[1], "same plan, different drafting order, same result")


func test_orders_in_transit_carry_over_to_next_round() -> void:
	var s := _state()
	s.add_commander(Commander.new(1, ROME, Vector2(0, -3500)))
	_add(s, 1, ROME, INF, Vector2(0, 0), PI / 2.0)
	_add(s, 2, CAR, INF, Vector2(3000, 3000), PI)
	var w := WegoController.new(s)
	w.plan_order(Order.move(1, Vector2(0, 400)))
	w.commit()
	var delivery := s.pending_orders[0].delivery_tick
	check(delivery > s.params.round_ticks, "messenger takes longer than one round (%d)" % delivery)
	w.resolve_round()
	check(w.phase == WegoController.Phase.ROUND_REVIEW and s.pending_orders.size() == 1, "still travelling at round end")
	check(s.get_formation(1).position.is_equal_approx(Vector2.ZERO), "not moved yet")
	w.next_round()
	w.commit()
	w.resolve_round()
	check(s.pending_orders.is_empty() and s.get_formation(1).position.y > 0.0, "delivered and executed in round 2")


# --- Victory rules ------------------------------------------------------------------

func _victory_state() -> BattleState:
	var s := _state()
	for i in 5:
		_add(s, 1 + i, ROME, INF, Vector2(i * 150, -500), PI / 2.0)
		_add(s, 11 + i, CAR, INF, Vector2(i * 150, 500), -PI / 2.0)
	return s


func _counts() -> Dictionary:
	return {ROME: 5, CAR: 5}


func test_victory_ongoing_at_start() -> void:
	var v := VictoryRules.evaluate(_victory_state(), _counts(), false)
	check(v.result == VictoryRules.Result.ONGOING and not v.is_over(), "nothing decided at the start")


func test_victory_collapse_of_one_side() -> void:
	var s := _victory_state()
	for id in [1, 2, 3]:  # 3 of 5 = 60 %
		s.get_formation(id).condition = Formation.Condition.ROUTED
	var v := VictoryRules.evaluate(s, _counts(), false)
	check(v.result == VictoryRules.Result.WINNER and v.winner == CAR and v.reason == VictoryRules.REASON_COLLAPSE, "Carthage wins by collapse")
	check_near(v.broken_share[ROME], 0.6, 0.0001, "broken share")


func test_victory_two_routed_is_not_collapse() -> void:
	var s := _victory_state()
	for id in [1, 2]:
		s.get_formation(id).condition = Formation.Condition.DISPERSED
	check(not VictoryRules.evaluate(s, _counts(), false).is_over(), "40 % broken is not enough")


func test_victory_both_collapse_is_draw() -> void:
	var s := _victory_state()
	for id in [1, 2, 3, 11, 12, 13]:
		s.get_formation(id).condition = Formation.Condition.ROUTED
	var v := VictoryRules.evaluate(s, _counts(), false)
	check(v.result == VictoryRules.Result.DRAW and v.reason == VictoryRules.REASON_DOUBLE_COLLAPSE, "mutual collapse draws")


func test_victory_at_round_limit_by_strength_or_draw() -> void:
	var s := _victory_state()
	check(VictoryRules.evaluate(s, _counts(), true).reason == VictoryRules.REASON_STALEMATE, "equal strength: stalemate draw")
	for i in 5:
		s.get_formation(11 + i).strength = 0.5
	var v := VictoryRules.evaluate(s, _counts(), true)
	check(v.result == VictoryRules.Result.WINNER and v.winner == ROME and v.reason == VictoryRules.REASON_STRENGTH, "clearly stronger side wins at the limit")
	check(not VictoryRules.evaluate(s, _counts(), false).is_over(), "but not before the limit")


func test_battle_end_phase_when_a_side_collapses() -> void:
	var s := _armies()
	var w := WegoController.new(s)
	for id in [1, 2]:
		var f := s.get_formation(id)  # 2 of 2 Rome routed (and not about to rally)
		f.condition = Formation.Condition.ROUTED
		f.morale = 0.0
	w.commit()
	w.step()
	check(w.phase == WegoController.Phase.BATTLE_END, "battle ends at once")
	check(w.outcome.winner == CAR, "Carthage wins")


# --- AI ----------------------------------------------------------------------------------

func test_ai_infantry_attacks_nearest_enemy() -> void:
	var s := _state()
	s.add_commander(Commander.new(1, CAR, Vector2(0, 900)))
	_add(s, 1, CAR, INF, Vector2(0, 400), -PI / 2.0)
	_add(s, 2, ROME, INF, Vector2(100, 0), PI / 2.0)    # nearer
	_add(s, 3, ROME, INF, Vector2(900, -500), PI / 2.0)
	var orders := SimpleAI.plan(s, CAR)
	check(orders.size() == 1 and orders[0].type == Order.Type.ENGAGE and orders[0].target_id == 2, "engages the nearest enemy")
	check(orders[0].reason != "", "gives a reason")


func test_ai_cavalry_rides_behind_before_attacking() -> void:
	var s := _state()
	s.add_commander(Commander.new(1, CAR, Vector2(0, 900)))
	var cav := _add(s, 1, CAR, CAV, Vector2(600, 300), PI)
	var target := _add(s, 2, ROME, INF, Vector2(0, 0), PI / 2.0)  # faces south
	var o := SimpleAI.plan(s, CAR)[0]
	check(o.type == Order.Type.MOVE, "first a flank move, not a frontal attack")
	check(o.target_position.y < target.position.y, "destination is behind (north of) the south-facing target")
	cav.position = o.target_position  # arrived
	var o2 := SimpleAI.plan(s, CAR)[0]
	check(o2.type == Order.Type.ENGAGE and o2.target_id == 2, "then attacks")


func test_ai_skips_routed_and_formations_with_pending_orders() -> void:
	var s := _state()
	s.add_commander(Commander.new(1, CAR, Vector2(0, 900)))
	_add(s, 1, CAR, INF, Vector2(0, 400), -PI / 2.0).condition = Formation.Condition.ROUTED
	_add(s, 2, CAR, INF, Vector2(200, 400), -PI / 2.0)
	_add(s, 3, ROME, INF, Vector2(0, 0), PI / 2.0)
	s.issue_order(Order.hold(2))
	check(SimpleAI.plan(s, CAR).is_empty(), "no order for a routed formation or one with an order on its way")


func test_ai_withdraws_badly_hurt_formation_in_contact() -> void:
	var s := _state()
	s.add_commander(Commander.new(1, CAR, Vector2(0, 900)))
	var f := _add(s, 1, CAR, INF, Vector2(0, 40), -PI / 2.0)
	_add(s, 2, ROME, INF, Vector2(0, 0), PI / 2.0)
	f.strength = 0.2
	s.step()
	var o := SimpleAI.plan(s, CAR)[0]
	check(o.type == Order.Type.RETREAT, "retreats")


func test_ai_is_deterministic() -> void:
	var a := _armies()
	var b := _armies()
	var oa := SimpleAI.plan(a, CAR)
	var ob := SimpleAI.plan(b, CAR)
	check(oa.size() == ob.size() and oa.size() == 2, "two orders")
	for i in oa.size():
		check(oa[i].type == ob[i].type and oa[i].target_id == ob[i].target_id and oa[i].formation_id == ob[i].formation_id, "same plan")


func _ai_battle(seed_value: int) -> WegoController:
	var s := _armies()
	s.rng.seed = seed_value
	var w := WegoController.new(s)
	var guard := 0
	while w.phase != WegoController.Phase.BATTLE_END and guard < 20:
		if w.phase == WegoController.Phase.PLANNING:
			w.commit([ROME, CAR])
		elif w.phase == WegoController.Phase.RESOLUTION:
			w.resolve_round()
		elif w.phase == WegoController.Phase.ROUND_REVIEW:
			w.next_round()
		guard += 1
	return w


func test_ai_vs_ai_battle_ends_and_is_deterministic() -> void:
	var a := _ai_battle(11)
	var b := _ai_battle(11)
	check(a.phase == WegoController.Phase.BATTLE_END, "battle reaches its end")
	check(a.outcome.is_over(), "with an outcome (%s)" % a.outcome.reason)
	check(a.round_index <= a.state.params.max_rounds, "within the round limit")
	check(a.state.snapshot_text() == b.state.snapshot_text(), "same final state")
	check(a.state.event_log_text() == b.state.event_log_text(), "same event log")
