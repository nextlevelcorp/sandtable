extends TestCase
## Simulation rules covered in M1: movement, facing, hold, retreat, determinism.


func _make_state() -> BattleState:
	var s := BattleState.new()
	s.bounds = Rect2(-2000, -2000, 4000, 4000)
	s.add_formation(Formation.new(2, Formation.Side.ROME, &"rom_inf_hastatus", Vector2(0, 0), PI / 2.0))
	s.add_formation(Formation.new(1, Formation.Side.CARTHAGE, &"car_inf_iberian", Vector2(1000, 0), -PI / 2.0))
	return s


func _run(s: BattleState, ticks: int) -> void:
	for i in ticks:
		s.step()


func test_formations_sorted_by_id() -> void:
	var s := _make_state()
	check(s.formations[0].id == 1 and s.formations[1].id == 2, "formations must iterate in id order")


func test_move_reaches_destination_and_stops() -> void:
	var s := _make_state()
	s.order_move(2, Vector2(0, 100))  # Already facing +Y (south).
	_run(s, 200)
	var f := s.get_formation(2)
	check(f.position.is_equal_approx(Vector2(0, 100)), "formation should arrive exactly at destination, got %s" % f.position)
	check(not f.is_moving(), "formation should stop after arriving")


func test_move_speed_matches_ticks() -> void:
	var s := _make_state()
	var f := s.get_formation(2)
	s.order_move(2, Vector2(0, 1000))
	_run(s, 10)  # 1 s of simulated time.
	check_near(f.position.y, f.speed * 1.0, 0.001, "distance after 10 ticks")


func test_turns_before_advancing() -> void:
	var s := _make_state()
	var f := s.get_formation(2)  # Facing south, ordered north.
	s.order_move(2, Vector2(0, -500))
	s.step()
	check(f.position.is_equal_approx(Vector2.ZERO), "should not advance while facing away from target")
	_run(s, 60)
	check(f.position.y < 0.0, "should advance after turning")
	check_near(absf(angle_difference(f.facing, -PI / 2.0)), 0.0, 0.001, "faces direction of travel")


func test_face_order_turns_at_turn_rate() -> void:
	var s := _make_state()
	var f := s.get_formation(1)  # Facing north.
	s.order_face(1, 0.0)  # Turn to east: PI/2 away.
	s.step()
	check_near(absf(angle_difference(f.facing, -PI / 2.0)), f.turn_rate * BattleState.TICK_SECONDS, 0.0001, "one tick of turning")
	_run(s, 50)
	check_near(f.facing, 0.0, 0.0001, "reaches requested facing")
	check(f.position.is_equal_approx(Vector2(1000, 0)), "turning in place does not move")


func test_final_facing_after_move() -> void:
	var s := _make_state()
	s.order_move(2, Vector2(0, 50), PI)
	_run(s, 200)
	var f := s.get_formation(2)
	check_near(absf(angle_difference(f.facing, PI)), 0.0, 0.0001, "turns to final facing at destination")


func test_hold_stops_movement() -> void:
	var s := _make_state()
	s.order_move(2, Vector2(0, 500))
	_run(s, 5)
	s.order_hold(2)
	var before := s.get_formation(2).position
	_run(s, 20)
	check(s.get_formation(2).position.is_equal_approx(before), "hold keeps position")


func test_retreat_keeps_facing_and_backs_away() -> void:
	var s := _make_state()
	var f := s.get_formation(2)  # Facing south (+Y).
	s.order_retreat(2, 50.0)
	check(f.condition == Formation.Condition.RETREATING, "condition is retreating")
	_run(s, 100)
	check(f.position.is_equal_approx(Vector2(0, -50)), "moved 50 units backwards, got %s" % f.position)
	check_near(f.facing, PI / 2.0, 0.0001, "facing unchanged while retreating")
	check(f.condition == Formation.Condition.ORGANISED, "organised again after retreat ends")


func test_same_orders_same_result() -> void:
	var a := _make_state()
	var b := _make_state()
	for s: BattleState in [a, b]:
		s.order_move(1, Vector2(-300, 250), 0.3)
		s.order_move(2, Vector2(240, -80))
	for i in 150:
		a.step()
		b.step()
		if i == 40:
			a.order_retreat(2, 30.0)
			b.order_retreat(2, 30.0)
	check(a.snapshot_text() == b.snapshot_text(), "identical inputs must give identical state")
	check(a.tick == 150, "tick counter advances once per step")
