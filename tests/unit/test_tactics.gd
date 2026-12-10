extends TestCase
## M2 scenario tests: contact geometry, flank/rear, encirclement, morale, rout,
## pursuit, dispersal, command delay and determinism (SIM_MODEL.md).
## Qualitative expectations of the game rules, not historical laws.

const INF_CAT := SimParams.Category.INFANTRY
const ROME := Formation.Side.ROME
const CARTHAGE := Formation.Side.CARTHAGE


func _state(seed_value: int = 7) -> BattleState:
	var s := BattleState.new(seed_value)
	s.bounds = Rect2(-3000, -3000, 6000, 6000)
	return s


func _inf(s: BattleState, id: int, side: int, pos: Vector2, facing: float) -> Formation:
	var f := Formation.create(id, side, &"test", INF_CAT, pos, facing, s.params)
	s.add_formation(f)
	return f


func _run(s: BattleState, ticks: int) -> void:
	for i in ticks:
		s.step()


func _count(s: BattleState, type: StringName, a: int = -2) -> int:
	var n := 0
	for e in s.events:
		if e.type == type and (a == -2 or e.a == a):
			n += 1
	return n


## Defender at origin facing east; attacker touching the given side and facing it.
func _duel(side: int, seed_value: int = 7) -> BattleState:
	var s := _state(seed_value)
	_inf(s, 1, ROME, Vector2.ZERO, 0.0)
	match side:
		Formation.ContactSide.FRONT:
			_inf(s, 2, CARTHAGE, Vector2(43, 0), PI)
		Formation.ContactSide.FLANK:
			_inf(s, 2, CARTHAGE, Vector2(0, 71), -PI / 2.0)
		Formation.ContactSide.REAR:
			_inf(s, 2, CARTHAGE, Vector2(-43, 0), 0.0)
	return s


func test_contact_side_from_geometry() -> void:
	for side: int in [Formation.ContactSide.FRONT, Formation.ContactSide.FLANK, Formation.ContactSide.REAR]:
		var s := _duel(side)
		s.step()
		var d := s.get_formation(1)
		var a := s.get_formation(2)
		check(d.contacts.get(2, -1) == side, "defender touched on %s, got %s" % [side, d.contacts.get(2, -1)])
		check(a.contacts.get(1, -1) == Formation.ContactSide.FRONT, "attacker faces the defender with its front")
		check(_count(s, BattleEvent.CONTACT_STARTED) == 1, "one CONTACT_STARTED event")


func test_no_contact_when_apart() -> void:
	var s := _state()
	_inf(s, 1, ROME, Vector2.ZERO, 0.0)
	_inf(s, 2, CARTHAGE, Vector2(60, 0), PI)  # 20 units gap > margin
	s.step()
	check(s.get_formation(1).contacts.is_empty(), "no contact beyond the margin")


func test_rear_worse_than_flank_worse_than_front() -> void:
	var morale: Array[float] = []
	var strength: Array[float] = []
	for side: int in [Formation.ContactSide.FRONT, Formation.ContactSide.FLANK, Formation.ContactSide.REAR]:
		var s := _duel(side)
		_run(s, 60)
		morale.append(s.get_formation(1).morale)
		strength.append(s.get_formation(1).strength)
	check(morale[2] < morale[1] and morale[1] < morale[0], "morale front > flank > rear: %s" % [morale])
	check(strength[2] < strength[1] and strength[1] < strength[0], "strength front > flank > rear: %s" % [strength])


func test_attacker_only_strikes_with_its_front() -> void:
	var s := _duel(Formation.ContactSide.REAR)
	_run(s, 5)
	check(s.get_formation(1).attacking == -1, "defender hit in the rear cannot strike back")
	check(s.get_formation(2).attacking == 1, "attacker strikes the defender")
	check(s.get_formation(2).strength == 1.0, "attacker takes no losses")


func test_encirclement_increases_morale_loss() -> void:
	var open := _duel(Formation.ContactSide.FRONT)
	var closed := _duel(Formation.ContactSide.FRONT)
	# Three more enemies around the defender, close but not touching it.
	_inf(closed, 3, CARTHAGE, Vector2(0, 130), -PI / 2.0)
	_inf(closed, 4, CARTHAGE, Vector2(0, -130), PI / 2.0)
	_inf(closed, 5, CARTHAGE, Vector2(-110, 0), 0.0)
	_run(open, 40)
	_run(closed, 40)
	var d_open := open.get_formation(1)
	var d_closed := closed.get_formation(1)
	check(d_closed.free_escape_sectors < d_open.free_escape_sectors, "fewer escape routes when surrounded")
	check(d_closed.encircled, "defender counts as encircled")
	check(not d_open.encircled, "a single frontal attacker does not encircle")
	check(d_closed.morale < d_open.morale, "encircled loses more morale (%.2f vs %.2f)" % [d_closed.morale, d_open.morale])
	check(_count(closed, BattleEvent.ENCIRCLEMENT_CHANGED, 1) >= 1, "ENCIRCLEMENT_CHANGED emitted")


func test_nearby_enemies_without_contact_do_not_drain_morale() -> void:
	var s := _state()
	_inf(s, 1, ROME, Vector2.ZERO, 0.0)
	_inf(s, 3, CARTHAGE, Vector2(0, 110), -PI / 2.0)
	_inf(s, 4, CARTHAGE, Vector2(0, -110), PI / 2.0)
	_inf(s, 5, CARTHAGE, Vector2(-90, 0), 0.0)
	_inf(s, 6, CARTHAGE, Vector2(90, 0), PI)
	_run(s, 30)
	check(s.get_formation(1).encircled, "surrounded (free %d)" % s.get_formation(1).free_escape_sectors)
	check_near(s.get_formation(1).morale, 100.0, 0.001, "proximity alone is not combat")


func test_low_morale_routs_and_routed_stops_attacking() -> void:
	var s := _duel(Formation.ContactSide.REAR)
	var d := s.get_formation(1)
	d.morale = 30.0
	_run(s, 80)
	check(d.condition == Formation.Condition.ROUTED or d.condition == Formation.Condition.DISPERSED, "defender routs")
	check(_count(s, BattleEvent.ROUT_STARTED, 1) == 1, "ROUT_STARTED once")
	check(d.attacking == -1, "routed formation makes no organised attack")


func test_disordered_between_waver_and_rout() -> void:
	var s := _state()
	var f := _inf(s, 1, ROME, Vector2.ZERO, 0.0)
	f.morale = s.params.morale_waver - 1.0
	s.step()
	check(f.condition == Formation.Condition.DISORDERED, "wavering formation is disordered, not routed")


func test_retreat_is_not_rout() -> void:
	var s := _duel(Formation.ContactSide.FRONT)
	s.order_retreat(1, 100.0)
	_run(s, 3)
	var d := s.get_formation(1)
	check(d.condition == Formation.Condition.RETREATING, "controlled withdrawal")
	check_near(d.facing, 0.0, 0.0001, "keeps facing the enemy")
	check(d.position.x < 0.0, "moves back out of contact")


func test_routed_formation_ignores_orders() -> void:
	var s := _state()
	var f := _inf(s, 1, ROME, Vector2.ZERO, 0.0)
	s.add_commander(Commander.new(1, ROME, Vector2.ZERO))
	f.morale = 5.0
	s.step()
	check(f.condition == Formation.Condition.ROUTED, "routed")
	s.issue_order(Order.move(1, Vector2(500, 0)))
	_run(s, 10)
	var received := false
	for e in s.events:
		if e.type == BattleEvent.ORDER_RECEIVED:
			received = true
			check(e.data["obeyed"] == false, "routed formation does not obey")
	check(received, "order was delivered")


func test_pursuit_costs_cohesion_and_hurts_routed() -> void:
	var s := _duel(Formation.ContactSide.FRONT)
	var d := s.get_formation(1)
	var a := s.get_formation(2)
	d.morale = 5.0
	s.order_engage(2, 1)
	_run(s, 40)
	check(_count(s, BattleEvent.PURSUIT_STARTED, 2) == 1, "PURSUIT_STARTED for the pursuer")
	check(a.cohesion < 1.0, "pursuit costs cohesion (%.3f)" % a.cohesion)
	check(d.strength < 1.0, "routed target takes losses")


func test_routed_leaving_field_disperses() -> void:
	var s := _state()
	s.bounds = Rect2(-200, -200, 400, 400)
	var f := _inf(s, 1, ROME, Vector2.ZERO, 0.0)
	_inf(s, 2, CARTHAGE, Vector2(-150, 0), 0.0)  # Enemy to the west: flee east.
	f.morale = 5.0
	_run(s, 100)
	check(f.condition == Formation.Condition.DISPERSED, "left the field")
	check(_count(s, BattleEvent.DISPERSED, 1) == 1, "DISPERSED event")


func test_rout_contagion_hits_nearby_friends() -> void:
	var s := _state()
	var f := _inf(s, 1, ROME, Vector2.ZERO, 0.0)
	var friend := _inf(s, 2, ROME, Vector2(0, 120), 0.0)
	var far := _inf(s, 3, ROME, Vector2(0, 1200), 0.0)
	f.morale = 5.0
	s.step()
	check(friend.morale < far.morale, "nearby friend shaken by the rout")


func test_order_not_applied_before_delivery() -> void:
	var s := _state()
	var f := _inf(s, 1, ROME, Vector2(600, 0), 0.0)
	s.add_commander(Commander.new(1, ROME, Vector2.ZERO))
	var o := s.issue_order(Order.move(1, Vector2(900, 0)))
	check(o.delivery_tick > s.params.order_base_delay_ticks, "distance adds delay (%d)" % o.delivery_tick)
	while s.tick < o.delivery_tick:
		s.step()
		check(f.position.is_equal_approx(Vector2(600, 0)), "no movement before delivery (tick %d)" % s.tick)
	s.step()
	check(f.position.x > 600.0, "moves once delivered")


func test_delay_grows_with_distance_from_commander() -> void:
	var s := _state()
	var near := _inf(s, 1, ROME, Vector2(50, 0), 0.0)
	var far := _inf(s, 2, ROME, Vector2(1500, 0), 0.0)
	s.add_commander(Commander.new(1, ROME, Vector2.ZERO))
	check(s.order_delay_ticks(near) < s.order_delay_ticks(far), "far formation waits longer")


func test_engage_closes_and_makes_contact() -> void:
	var s := _state()
	_inf(s, 1, CARTHAGE, Vector2.ZERO, 0.0)
	_inf(s, 2, ROME, Vector2(300, 0), PI)
	s.order_engage(1, 2)
	_run(s, 150)
	check(s.get_formation(1).contacts.has(2), "engaging formation reaches contact")
	check(s.get_formation(1).attacking == 2, "and attacks its target")


## A small battle with flank attack, rout and pursuit; replayed twice.
func _battle(seed_value: int) -> BattleState:
	var s := _state(seed_value)
	s.add_commander(Commander.new(1, ROME, Vector2(0, -300)))
	s.add_commander(Commander.new(2, CARTHAGE, Vector2(0, 300)))
	_inf(s, 1, ROME, Vector2(-60, -100), PI / 2.0)
	_inf(s, 2, ROME, Vector2(60, -100), PI / 2.0)
	_inf(s, 3, CARTHAGE, Vector2(-60, 100), -PI / 2.0)
	_inf(s, 4, CARTHAGE, Vector2(60, 100), -PI / 2.0)
	var cav := Formation.create(5, CARTHAGE, &"test", SimParams.Category.CAVALRY, Vector2(400, -100), PI, s.params)
	s.add_formation(cav)
	s.issue_order(Order.engage(1, 3))
	s.issue_order(Order.engage(2, 4))
	s.issue_order(Order.engage(5, 2))
	_run(s, 600)
	return s


func test_full_battle_is_deterministic() -> void:
	var a := _battle(42)
	var b := _battle(42)
	check(a.snapshot_text() == b.snapshot_text(), "same seed and orders give the same final state")
	check(a.event_log_text() == b.event_log_text(), "same seed and orders give the same event log")
	check(a.events.size() > 10, "battle produced events (%d)" % a.events.size())
	var c := _battle(43)
	check(a.snapshot_text() != c.snapshot_text(), "a different seed changes the result (variance is seeded)")
