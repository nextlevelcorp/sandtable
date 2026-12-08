# Technical Architecture
**Status:** Proposed baseline. Validate against the actual Godot version and repository before implementation.

## Goals
Deterministic/testable battle simulation; strict separation of simulation and presentation; mobile-first interaction; shared game/content model across targets; data-driven scenarios.

## Layers
- **Simulation:** authoritative battle state, formations, movement, contact, combat, morale, rout and victory.
- **Command:** orders, planning/commit phases, hierarchy, delivery delay and AI order generation.
- **Presentation:** formation sprites, animation, effects, camera and visual interpolation.
- **UI/Input:** touch, mouse and keyboard mapped to shared game actions.
- **AAR/Learning:** event timeline, historical comparison, lesson and quiz.
- **Content:** battle, unit, terrain, tactic and historical-source data.
- **Platform:** saves, settings, audio and export-specific integration.

Conceptual flow: Simulation → structured battle events → Presentation and AAR. Rendering must not be required for simulation execution.

## Suggested Godot structure
Adapt to existing repository; do not duplicate an established layout.
```text
res://
  scenes/{boot,battle,battlefield,units,ui}/
  scripts/{core,simulation,command,presentation,input,ai,aar,learning,platform}/
  data/{battles,units,terrain,tactics,history}/
  assets/{characters,cavalry,terrain,effects,ui,audio}/
  tests/{unit,simulation,integration}/
```

## Authoritative state
BattleState owns phase, tick, scenario, terrain, formations, commanders, orders, seed and event log. Formation owns ID/side, unit type, position/facing, formation type, strength abstraction, cohesion, morale, condition, order and contact state. Order owns issuer, target, type/parameters, issue/delivery ticks and status.

## Event boundary
Use structured events such as `ORDER_ISSUED`, `ORDER_RECEIVED`, `FORMATION_MOVED`, `CONTACT_STARTED`, `ATTACK_RESOLVED`, `FLANK_EXPOSED`, `MORALE_CHANGED`, `ROUT_STARTED`, `PURSUIT_STARTED`, `BATTLE_ENDED`. AAR consumes authoritative events, not animations.

## WEGO orchestration
Briefing → Planning → Commit/validation → fixed-step Resolution → round review → next planning phase or battle end → AAR. Rendering FPS must not determine outcomes.

## Determinism
Use explicit random seed; stable entity/system update order; no wall-clock time in authoritative calculations; repeatable scenario tests. Record scenario/simulation version and seed in diagnostics or replay metadata.

## AI
AI uses the same order interface and simulation rules as the player. Avoid hidden stat bonuses. Difficulty can alter planning quality or declared parameters.

## Platform constraints
Verify exact stable Godot version and renderer/export support from official docs. Test Web export early on iPhone Safari over HTTPS. Do not assume Web performance equals native. Prefer GDScript for first cross-platform build; avoid C# and unverified GDExtensions until compatibility is proven.

## Testing
Unit tests for simulation systems; determinism tests; scenario tests for front/flank/rear, morale, order delay and phase transitions; AAR/event consistency tests; input/UI integration; export smoke tests. Tests prove software behaviour against rules, not historical truth.
