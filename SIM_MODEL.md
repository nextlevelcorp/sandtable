# Simulation Model
**Status:** Conceptual rules baseline (v2, 2026-12-08). Numerical parameters must be calibrated, not invented as historical facts. Architecture context: `ARCHITECTURE.md` §5–7; worked WEGO round: `GDD.md` §4.1.

## Core entities
- **BattleState:** scenario/version, tick, phase, seed, terrain, formations, commanders, orders, outcome and event log.
- **Formation:** ID/side, unit type, position/facing, formation shape, strength abstraction, cohesion, morale, condition, current order, movement/contact state.
- **Commander:** ID/side, position, command influence/range if used, capability parameters and connected formations.
- **Order:** ID, issuer, target, type/parameters, issue tick, delivery tick, status and optional expiry.
- **BattleEvent:** stable type/ID, tick, entity IDs and structured payload.

## Time and phases
Use a fixed simulation timestep independent of render FPS. WEGO phases: `BRIEFING`, `PLANNING`, `COMMIT`, `RESOLUTION`, `ROUND_REVIEW`, `BATTLE_END`, `AAR`. Both sides' orders advance on the same resolution timeline.

## Command delay
Orders may be delayed by distance, command structure and scenario communication assumptions. Start with a simple transparent model; do not simulate individual messengers unless it adds proven value. Define stale-order behaviour explicitly.

MVP proposal: delay = base delay + distance from the issuing commander × factor (+ chain step if the order passes through a sub-commander). Until delivery the formation keeps its previous order. A commander's own position therefore matters; moving the commander is itself an order. Exact formula is open (O-005).

## Movement and geometry
Movement considers destination/path, speed, terrain, obstacles, facing/turning and cohesion restrictions as applicable. Combat geometry distinguishes front, flank and rear contact using formation orientation and footprint, not sprite positions. Define oblique contact, multiple attackers, turning during contact and overlapping formations.

## Contact side
Front/flank/rear is determined from the attacker's position relative to the defender's facing and footprint (e.g. angle sectors around the facing vector), never from sprite positions. Sector boundaries are parameters. Multiple simultaneous attackers stack pressure with diminishing returns (to be tuned).

## Combat
Combat output depends on unit type matchup, strength abstraction, cohesion, contact side, terrain and support — not a single strength comparison. Losses reduce strength and cohesion and feed morale.

## Commander influence and support
Commanders may provide a morale/cohesion modifier within a range and shorten order delay nearby. Friendly formations adjacent to a flank reduce flank exposure (support). Both are parameters, kept small and explainable.

## Morale and cohesion
Morale is a core state, not cosmetic. Potential influences include casualties/effective strength loss, flank/rear threat, encirclement and escape availability, friendly support, cohesion, fatigue/disorder, commander influence and nearby routs. Cohesion (formation integrity) and morale (willingness/ability to continue) are distinct.

## Encirclement, retreat and rout
Do not classify a formation as encircled merely because enemies are nearby. Model directional threat, exposed flanks/rear, restricted escape routes and pressure separately. Retreat is controlled withdrawal; rout is loss of organised resistance. Pursuit is separate and has costs/risks (pursuing formations lose cohesion and may leave the battle area).

Condition states: `ORGANISED → DISORDERED → RETREATING → ROUTED`, plus `RALLIED` recovery where morale and commander influence allow. Routed formations do not make organised attacks. Dispersal/removal from battle is a separate threshold.

## Tactic evaluation (for AAR)
The simulation emits enough events for the AAR to judge separately whether a tactic was **attempted** (orders), **geometrically achieved** (flank/rear/encircling positions reached), **effective** (measurable combat/morale change) and **decisive** (contributed to rout/collapse). See `GDD.md` §4.2.

## Determinism
Same scenario/version, initial state, orders/timing, parameters and random seed should produce the same event sequence and final state. Keep stable iteration order and controlled randomness (single seeded RNG in BattleState). Cross-platform bit-identity is not assumed (O-012).

## Calibration
Expose gameplay parameters for tuning and document rationale. Qualitative tests may assert that rear threats are generally more dangerous than comparable frontal contact, restricted escape increases pressure, routed formations cease organised attacks, and orders cannot act before delivery. These are design expectations, not universal historical laws.
