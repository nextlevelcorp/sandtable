class_name VictoryRules
extends RefCounted
## Scenario-independent win/lose evaluation (BATTLE_SPEC.md "Victory", proposal O-007).
## A side collapses when too large a share of its starting formations is routed or
## dispersed. At the round limit, clearly greater fighting strength wins, else a draw.

enum Result { ONGOING, WINNER, DRAW }

const REASON_COLLAPSE := "collapse"
const REASON_DOUBLE_COLLAPSE := "double_collapse"
const REASON_STRENGTH := "strength"
const REASON_STALEMATE := "stalemate"

var result: int = Result.ONGOING
var winner: int = -1  ## Formation.Side, or -1
var reason: String = ""
var broken_share: Dictionary = {}  ## side -> share of starting formations routed/dispersed
var strength: Dictionary = {}      ## side -> summed strength of fighting formations


## initial_counts: side -> number of formations at the start of the battle.
static func evaluate(state: BattleState, initial_counts: Dictionary, round_limit_reached: bool) -> VictoryRules:
	var v := VictoryRules.new()
	var broken: Dictionary = {}
	for side: int in initial_counts:
		broken[side] = 0
		v.strength[side] = 0.0
	for f in state.formations:
		if not initial_counts.has(f.side):
			continue
		if f.condition == Formation.Condition.ROUTED or f.condition == Formation.Condition.DISPERSED:
			broken[f.side] += 1
		elif f.is_fighting():
			v.strength[f.side] += f.strength
	var collapsed: Array[int] = []
	for side: int in initial_counts:
		var total: int = initial_counts[side]
		v.broken_share[side] = float(broken[side]) / float(maxi(total, 1))
		if total > 0 and v.broken_share[side] >= state.params.collapse_share:
			collapsed.append(side)
	collapsed.sort()
	if collapsed.size() >= 2:
		v.result = Result.DRAW
		v.reason = REASON_DOUBLE_COLLAPSE
	elif collapsed.size() == 1:
		v.result = Result.WINNER
		v.reason = REASON_COLLAPSE
		for side: int in initial_counts:
			if side != collapsed[0]:
				v.winner = side
	elif round_limit_reached:
		var sides: Array = initial_counts.keys()
		sides.sort()
		var a: int = sides[0]
		var b: int = sides[1]
		var sa: float = v.strength[a]
		var sb: float = v.strength[b]
		var ratio := state.params.decisive_strength_ratio
		if sa >= sb * ratio and sa > 0.0:
			v.result = Result.WINNER
			v.winner = a
			v.reason = REASON_STRENGTH
		elif sb >= sa * ratio and sb > 0.0:
			v.result = Result.WINNER
			v.winner = b
			v.reason = REASON_STRENGTH
		else:
			v.result = Result.DRAW
			v.reason = REASON_STALEMATE
	return v


func is_over() -> bool:
	return result != Result.ONGOING
