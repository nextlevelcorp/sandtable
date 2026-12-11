class_name WegoController
extends RefCounted
## WEGO round flow on top of BattleState (GDD.md §4, ARCHITECTURE.md §6):
## PLANNING (no time passes; both sides draft orders) -> commit (all drafts are issued on
## the same tick) -> RESOLUTION (fixed ticks, both sides act simultaneously) ->
## ROUND_REVIEW -> next PLANNING, or BATTLE_END.
## Orders still travelling when a round ends keep travelling during the next resolution.
## Pure logic: no nodes, no rendering, no wall-clock time.

enum Phase { PLANNING, RESOLUTION, ROUND_REVIEW, BATTLE_END }

signal phase_changed(phase: int)

var state: BattleState
var phase: int = Phase.PLANNING
var round_index: int = 1
var outcome: VictoryRules = VictoryRules.new()

var _drafts: Dictionary = {}          # formation id -> Order (latest draft wins)
var _initial_counts: Dictionary = {}  # side -> formations at start
var _round_end_tick: int = 0
var committed_orders: Array[Order] = []  ## orders issued at the last commit (for round review / AAR)


func _init(p_state: BattleState) -> void:
	state = p_state
	for f in state.formations:
		_initial_counts[f.side] = int(_initial_counts.get(f.side, 0)) + 1


# --- Planning -----------------------------------------------------------------

## Draft an order for a formation; replaces the previous draft of that formation.
## Returns false outside PLANNING or for an unknown / unavailable formation.
func plan_order(order: Order) -> bool:
	if phase != Phase.PLANNING:
		return false
	var f := state.get_formation(order.formation_id)
	if f == null or not f.is_active():
		return false
	_drafts[order.formation_id] = order
	return true


func clear_draft(formation_id: int) -> void:
	_drafts.erase(formation_id)


func draft_for(formation_id: int) -> Order:
	return _drafts.get(formation_id, null)


func draft_count() -> int:
	return _drafts.size()


## Lock in the plan. AI sides plan from the same state the player sees (planning is
## simultaneous: nothing has moved since the round began), then every draft is issued
## in a fixed order (formation id), so the result does not depend on who planned first.
func commit(ai_sides: Array = []) -> bool:
	if phase != Phase.PLANNING:
		return false
	for side: int in ai_sides:
		for o in SimpleAI.plan(state, side):
			if not _drafts.has(o.formation_id):
				_drafts[o.formation_id] = o
	committed_orders = []
	var ids: Array = _drafts.keys()
	ids.sort()
	for id: int in ids:
		var issued := state.issue_order(_drafts[id])
		if issued != null:
			committed_orders.append(issued)
	_drafts.clear()
	_round_end_tick = state.tick + state.params.round_ticks
	_set_phase(Phase.RESOLUTION)
	return true


# --- Resolution -----------------------------------------------------------------

## Advance one simulation tick during RESOLUTION. Returns true while the round continues.
func step() -> bool:
	if phase != Phase.RESOLUTION:
		return false
	state.step()
	var round_over := state.tick >= _round_end_tick
	var limit := round_over and round_index >= state.params.max_rounds
	outcome = VictoryRules.evaluate(state, _initial_counts, limit)
	if outcome.is_over():
		_set_phase(Phase.BATTLE_END)
		return false
	if round_over:
		_set_phase(Phase.ROUND_REVIEW)
		return false
	return true


## Run the whole resolution window at once (tests, headless simulation).
func resolve_round() -> void:
	while step():
		pass


# --- Review -------------------------------------------------------------------------

func next_round() -> bool:
	if phase != Phase.ROUND_REVIEW:
		return false
	round_index += 1
	_set_phase(Phase.PLANNING)
	return true


func ticks_left_in_round() -> int:
	return maxi(0, _round_end_tick - state.tick) if phase == Phase.RESOLUTION else 0


func _set_phase(p: int) -> void:
	phase = p
	phase_changed.emit(p)
