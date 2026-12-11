# Battle Specification — Cannae Vertical Slice
**Status:** v2 (2026-12-08). Vision and MVP list: `GDD.md` §7. Rules: `SIM_MODEL.md`. Nothing here is implemented yet.

## Scenario intent
A compact, replayable scenario exploring centre engagement, flank manoeuvre, encirclement pressure and morale, with **double envelopment** as the learning goal. Do not imply that drawing a ring around enemy formations automatically recreates the historical double envelopment.

## Sides
Player controls one side; basic AI controls the other; both plan in the same planning phase with the same order interface. Decision D-018: the player commands Carthage in the MVP, because the learning objective is executing the double envelopment; playing Rome can be added later as a replay variant. Exact deployment and force composition require source review (O-006). Formation count is kept small for phone readability (proposal: about 6–10 formations per side, abstracted, not real troop counts).

## Historical basis (to be reviewed)
Candidate primary narratives: Polybius, *Histories* 3.107–118; Livy, *Ab Urbe Condita* 22.40–52. Candidate modern studies: A. Goldsworthy, *Cannae* (2001); G. Daly, *Cannae: The Experience of Battle in the Second Punic War* (2002). Known contested topics to flag: army sizes and losses, the exact battlefield location relative to the Aufidus (Ofanto) river, the shape and conduct of the Carthaginian centre. Each claim used in briefing, map, ghost or AAR needs a `HISTORICAL_SOURCE_TEMPLATE.md` record. These references are a reading list, not yet verified page-level citations.

## Player phases
1. **Opening puzzle (first launch):** a wordless ≤ 90 s mini tactical puzzle teaching tap-select, tap-move and flank vs front contact.
2. **Briefing:** historical context, objectives, forces, terrain and simplification notes; short and skippable.
3. **Planning:** select formations; inspect morale/cohesion/current order; issue movement, facing, hold, engage and retreat orders; commit. AI plans simultaneously.
4. **Resolution:** both sides execute simultaneously; orders activate after delay; fixed-step movement/combat/morale. Player can pause, change speed and inspect, but cannot rewrite committed orders.
5. **Round review:** key events of the round; continue to planning if the battle is still active.
6. **Battle end / result screen:** win/lose/draw, short reason (e.g. "Roman centre routed"), retry button.
7. **AAR:** event-based review, Ghost Army, lesson card, three-question quiz, learning record.

## Touch interaction (planning phase)
| Action | Touch | Mouse/keyboard (PC) |
|---|---|---|
| Select formation | Tap formation (enlarged hit area) | Left click |
| Set destination | Tap map with formation selected | Left click on map |
| Set facing | Drag from destination/formation in the desired direction | Drag, or right-drag (optional) |
| Contextual orders (hold, engage, retreat) | Long press, or command panel buttons | Right click (optional) + panel |
| Pan / zoom | One-finger drag on empty map / pinch | Edge or drag pan, wheel zoom |
| Commit | Large Commit button | Button / Enter |

The command panel sits at the bottom or opens contextually, within the safe area. See `ARCHITECTURE.md` §9.

## MVP command vocabulary
Move to position; change facing; hold position; engage target/area; retreat (where command rules allow). Formation shape: one basic shape per unit type in MVP (e.g. line for infantry); shape changes only if research and readability justify it.

## Unit categories
Infantry formation and cavalry formation. Add subtypes (e.g. light infantry) only when the Cannae design and research require them.

## Readability
Show side, facing, current order/destination, pending (undelivered) order, morale/cohesion, contact/threat direction and organised/retreating/routed state. Never rely on colour alone (use banners, shapes, icons, outlines).

## AI
Common order interface, obeys delay and phase rules, explainable priorities, no hidden bonuses, repeatable under a fixed seed.

## Victory (proposal; O-007)
Battle ends when one side's army morale collapses (a share of its formations routed/dispersed) or the round limit is reached. Win/lose evaluated from army morale and routed formations, not casualty count alone. Exact thresholds after playtest.

M3 prototype values (`SimParams`, untuned): a side collapses when ≥ 60 % of its starting formations are routed or dispersed; if both collapse the battle is a draw; at the round limit (8 rounds of 20 s) the side with at least 1.25× the other's summed strength of fighting formations wins, otherwise a draw. Scenario data: `data/battles/cannae.json`; sources: `data/history/cannae_source_records.md`.

## Ghost Army
Scenario-authored keyframes of the historical interpretation (formation positions/facings over the battle timeline), shown as a translucent overlay in the AAR next to the player's replay. Labelled as interpretation, with source references. Not used by the simulation.

## AAR
Outcome; event timeline; player's major orders and movements; turning points; flank/rear/encirclement events evaluated as attempted/achieved/effective/decisive; morale/rout; comparison with the historical commander; one lesson card (double envelopment); three quiz questions; learning record; source/uncertainty notes.

## Acceptance criteria
- Complete opening-puzzle/briefing → planning → resolution → result → AAR loop, with retry.
- Same seed and inputs reproduce the same event log.
- Orders cannot execute before delivery.
- Front/flank/rear contacts are distinguished by simulation geometry.
- Morale changes are visible and explainable.
- Retreat and rout are distinct.
- AAR and Ghost comparison derive from simulation events and labelled scenario data.
- All core actions work by touch in landscape; nothing requires hover or keyboard.
- Readability tested on a real iPhone (Safari Web build).
- Historical claims are sourced or labelled as interpretation/game abstraction.
