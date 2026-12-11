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

## M2 implementation (2026-12-10)
Code: `scripts/simulation/` (`BattleState`, `Formation`, `Order`, `Commander`, `BattleEvent`, `TacticalGeometry`, `SimParams`). Tests: `tests/unit/test_tactics.gd`, `tests/unit/test_battle_state.gd`. All numbers live in `SimParams` and are **untuned design values**, not historical facts.

| Rule | How it works now |
|---|---|
| Tick | 0.1 s fixed tick. Order per tick: deliver orders → move → contacts → combat → encirclement → morale → conditions. |
| Command delay | delivery = issue + 3 ticks + travel time of a messenger (150 units/s) from the formation's commander; 30 ticks if the side has no commander. Until delivery the old order continues. Routed formations ignore delivered orders. |
| Contact | Footprints (oriented rectangles) within a 6-unit margin touch. The touched side is the face of the defender's rectangle that the attacker's centre lies furthest outside of: FRONT, FLANK or REAR. |
| Combat | A formation strikes only an enemy touching its **front** (prefers its engage target). Loss per tick = base × strength × power × unit matchup × side multiplier (front 1.0, flank 1.6, rear 2.2) × (0.5 + 0.5 × cohesion) × disordered 0.6 × vs-routed 1.5 × seeded ±10 %. All losses of a tick are computed first, then applied (simultaneous). |
| Morale | 0–100. Losses cost morale and cohesion. One-off shock when a flank (−8) or rear (−15) contact starts; ongoing −1.5/s per flank and −3/s per rear attacker. Out of contact: +1/s, +1.5/s more within 260 units of the commander. |
| Encirclement | 8 escape directions, each checked at 70/105/140 units; blocked by the field edge or a fighting enemy's footprint grown by 26. ≤ 2 free directions = encircled. Proximity alone costs nothing; in contact, pressure grows once more than half the directions are blocked (up to −4/s). |
| Conditions | morale < 45 → DISORDERED (recovers ≥ 50); < 20 → ROUTED (friends within 220 units lose 10 morale); routed with morale ≥ 40, no contact and no enemy within 300 → RALLIED (back to DISORDERED); strength ≤ 0.15 or leaving the field → DISPERSED. RETREATING (ordered) keeps facing and can still rout. |
| Pursuit | An ENGAGE order on a routed enemy becomes pursuit: extra damage, but the pursuer loses 0.03 cohesion/s. |
| Movement | Formations do not move through other (non-routed) footprints; a formation in contact is pinned and can only retreat. |

Probe (seed 7, equal infantry, attacker touching the defender, no reinforcements): defender routs after ~11 s when hit in the rear, ~21 s on the flank, ~108 s frontally (both sides take losses). Use these only as a baseline for tuning in M3.

Known simplifications: no terrain effects yet, no formation shape changes, cavalry has stats but no art; contact side uses the attacker's centre, so a long attacker overlapping two faces counts once; friendly formations can block each other.

## M3 additions
- WEGO: planning does not advance time; on commit the AI side drafts from the same state, then all drafts are issued on one tick in formation-id order; resolution runs 200 ticks (20 s); max 8 rounds. Orders still travelling keep travelling into the next round.
- Victory: see `BATTLE_SPEC.md` (O-007, untuned).
- AI (`SimpleAI`): retreat when strength < 0.3 and in contact; cavalry rides behind the nearest enemy then engages; other formations engage the nearest enemy. Every order carries a `reason` for the later AAR.
- Balance check in `tests/unit/test_scenario.gd`: passive Carthage loses; a scripted pincer (centre advances then falls back, Libyans swing onto the Roman flanks, cavalry closes behind) wins; a frontal-only advance does not win.
