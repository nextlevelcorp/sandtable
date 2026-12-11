extends TestCase
## The Cannae scenario file loads, is consistent, and plays out under the AI.

const PATH := "res://data/battles/cannae.json"


func test_cannae_loads_without_errors() -> void:
	var sc := Scenario.load_file(PATH)
	check(sc.load_errors.is_empty(), "load errors: %s" % [sc.load_errors])
	check(sc.is_valid(), "valid")
	check(sc.player_side == Formation.Side.CARTHAGE and sc.ai_side == Formation.Side.ROME, "player commands Carthage (D-018)")


func test_cannae_forces_and_orientation() -> void:
	var sc := Scenario.load_file(PATH)
	var count := {}
	var cav := {}
	for f in sc.state.formations:
		count[f.side] = int(count.get(f.side, 0)) + 1
		if f.category == SimParams.Category.CAVALRY:
			cav[f.side] = int(cav.get(f.side, 0)) + 1
	check(count[Formation.Side.ROME] == 8 and count[Formation.Side.CARTHAGE] == 7, "8 Roman and 7 Carthaginian formations: %s" % [count])
	check(cav[Formation.Side.ROME] == 2 and cav[Formation.Side.CARTHAGE] == 2, "two cavalry formations per side")
	for f in sc.state.formations:
		var expected := PI / 2.0 if f.side == Formation.Side.ROME else -PI / 2.0
		check_near(f.facing, expected, 0.0001, "formation %d faces its enemy (Polybius 3.114: Romans face south)" % f.id)
		check(sc.labels.has(f.id), "label for %d" % f.id)
		check(sc.state.commander_for(f) != null, "formation %d has a commander" % f.id)


func test_cannae_starts_without_contact_and_without_overlap() -> void:
	var sc := Scenario.load_file(PATH)
	var s := sc.state
	s.step()
	for f in s.formations:
		check(f.contacts.is_empty(), "no contact at the start (formation %d)" % f.id)
	for i in s.formations.size():
		for j in range(i + 1, s.formations.size()):
			check(not TacticalGeometry.footprints_touch(s.formations[i], s.formations[j], 0.0),
				"footprints %d and %d overlap" % [s.formations[i].id, s.formations[j].id])


func test_cannae_roman_right_is_the_river_side() -> void:
	var sc := Scenario.load_file(PATH)
	# Facing south, the right hand is west (smaller x). Polybius 3.113: Roman horse on the right, by the river.
	var roman_cav := sc.state.get_formation(1)
	for f in sc.state.formations:
		if f.side == Formation.Side.ROME and f.id != 1:
			check(roman_cav.position.x < f.position.x, "river-side Roman cavalry is the westernmost Roman formation")


func test_cannae_ai_vs_ai_is_deterministic_and_finishes() -> void:
	var results: Array[String] = []
	for i in 2:
		var sc := Scenario.load_file(PATH)
		var w := WegoController.new(sc.state)
		var guard := 0
		while w.phase != WegoController.Phase.BATTLE_END and guard < 40:
			match w.phase:
				WegoController.Phase.PLANNING:
					w.commit([Formation.Side.ROME, Formation.Side.CARTHAGE])
				WegoController.Phase.RESOLUTION:
					w.resolve_round()
				WegoController.Phase.ROUND_REVIEW:
					w.next_round()
			guard += 1
		check(w.phase == WegoController.Phase.BATTLE_END, "battle ends")
		results.append("%s|%s|%d|%s" % [sc.state.snapshot_text(), w.outcome.reason, w.outcome.winner, sc.state.event_log_text().sha256_text()])
	check(results[0] == results[1], "identical runs give identical results")


## Balance guard (not a historical claim): the scripted pincer plan must be able to win,
## while doing nothing or only a frontal advance must not. Values are still untuned (M3).
func _play(plans: Dictionary) -> WegoController:
	var sc := Scenario.load_file(PATH)
	var w := WegoController.new(sc.state)
	while w.phase != WegoController.Phase.BATTLE_END:
		if w.phase == WegoController.Phase.PLANNING:
			for o: Order in plans.get(w.round_index, []):
				w.plan_order(o)
			w.commit([sc.ai_side])
		w.resolve_round()
		if w.phase == WegoController.Phase.ROUND_REVIEW:
			w.next_round()
	return w


func test_passive_carthage_loses() -> void:
	var w := _play({})
	check(w.outcome.result == VictoryRules.Result.WINNER and w.outcome.winner == Formation.Side.ROME, "passive Carthage loses")


func test_scripted_envelopment_wins_for_carthage() -> void:
	var centre_forward: Array = [Order.engage(11, 1), Order.engage(12, 8),
		Order.move(13, Vector2(710, 640)), Order.move(14, Vector2(830, 630)), Order.move(15, Vector2(950, 640))]
	var w := _play({
		1: centre_forward,
		2: [Order.retreat(13, 140), Order.retreat(14, 140), Order.retreat(15, 140),
			Order.move(16, Vector2(430, 600), -PI / 2.0), Order.move(17, Vector2(1190, 600), -PI / 2.0)],
		3: [Order.engage(16, 2), Order.engage(17, 7), Order.engage(11, 2), Order.engage(12, 7)],
	})
	check(w.outcome.result == VictoryRules.Result.WINNER and w.outcome.winner == Formation.Side.CARTHAGE, "pincer plan wins: %s" % [w.outcome.broken_share])
	var frontal := _play({1: centre_forward})
	check(frontal.outcome.winner != Formation.Side.CARTHAGE, "frontal advance alone does not win")
