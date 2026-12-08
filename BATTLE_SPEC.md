# Battle Specification — Cannae Vertical Slice

## Scenario intent
A compact, replayable scenario exploring centre engagement, flank manoeuvre, encirclement pressure and morale. Do not imply that drawing a ring around enemy formations automatically recreates the historical double envelopment.

## Sides
Initial implementation: player controls one side, basic AI controls the other. Both use the same order interface. Exact playable side, deployment and force composition require source review.

## Player phases
1. **Briefing:** historical context, objectives, forces, terrain and simplification notes.
2. **Planning:** select formations; inspect morale/cohesion/order; issue movement, facing and basic engagement/hold orders; commit.
3. **Resolution:** both sides execute simultaneously; orders activate after delay; fixed-step movement/combat/morale; player may inspect but cannot freely rewrite committed orders in the initial ruleset.
4. **Round review:** inspect events and continue planning if battle remains active.
5. **Battle end:** scenario objectives determine outcome.
6. **AAR:** event-based review and lesson.

## MVP command vocabulary
- Move to position.
- Change facing.
- Hold position.
- Engage/attack target or contact area if targeting model is ready.
- Retreat where scenario and command rules support it.

## Unit categories
Infantry formation and cavalry formation. Add subtypes only when required by Cannae design and supported by research.

## Readability
Show side, facing, current order/destination, morale/cohesion, contact/threat direction and organised/retreating/routed state. Do not rely on colour alone.

## AI
Use common order interface, obey delay and phase rules, use explainable priorities, avoid hidden bonuses and support repeatable tests.

## Victory
Define scenario-specific objectives using key formations, morale collapse/rout, battlefield control and/or resolution limits. Do not default to casualty count without justification.

## AAR
Outcome, event timeline, major orders/movements, flank/rear/encirclement events, morale/rout, one tactical lesson, three quiz questions and source/uncertainty notes.

## Acceptance criteria
- Complete briefing-to-AAR loop.
- Same seed and inputs reproduce same simulation.
- Orders cannot execute before delivery.
- Front/flank/rear contacts are distinguished by simulation geometry.
- Morale changes are visible and explainable.
- Retreat and rout are distinct.
- AAR derives from simulation events.
- Core actions work by touch in landscape.
- Readability is tested on a real iPhone Safari build.
- Historical claims are sourced or labelled as interpretation/game abstraction.
