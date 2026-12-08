# Simulation Model
**Status:** Conceptual rules baseline. Numerical parameters must be calibrated, not invented as historical facts.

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

## Movement and geometry
Movement considers destination/path, speed, terrain, obstacles, facing/turning and cohesion restrictions as applicable. Combat geometry distinguishes front, flank and rear contact using formation orientation and footprint, not sprite positions. Define oblique contact, multiple attackers, turning during contact and overlapping formations.

## Morale and cohesion
Morale is a core state, not cosmetic. Potential influences include casualties/effective strength loss, flank/rear threat, encirclement and escape availability, friendly support, cohesion, fatigue/disorder, commander influence and nearby routs. Cohesion (formation integrity) and morale (willingness/ability to continue) are distinct.

## Encirclement, retreat and rout
Do not classify a formation as encircled merely because enemies are nearby. Model directional threat, exposed flanks/rear, restricted escape routes and pressure separately. Retreat is controlled withdrawal; rout is loss of organised resistance. Pursuit is separate and has costs/risks.

## Determinism
Same scenario/version, initial state, orders/timing, parameters and random seed should produce the same event sequence and final state. Keep stable iteration order and controlled randomness.

## Calibration
Expose gameplay parameters for tuning and document rationale. Qualitative tests may assert that rear threats are generally more dangerous than comparable frontal contact, restricted escape increases pressure, routed formations cease organised attacks, and orders cannot act before delivery. These are design expectations, not universal historical laws.
