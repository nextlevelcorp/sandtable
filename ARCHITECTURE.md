# Technical Architecture
**Status:** Baseline v2 (2026-12-08). Engine facts below were checked against official Godot sources on 2026-12-08; re-check them at the start of each milestone. Nothing here is implemented yet.

## 1. Goals
Deterministic, testable battle simulation; strict separation of simulation, presentation, UI, input and platform; mobile-first interaction; one project and content base for all targets; data-driven scenarios; no unnecessary architecture.

## 2. Engine and versions (verified sources)
| Item | Finding | Source |
|---|---|---|
| Latest stable Godot | 4.7.2-stable (18 Aug 2026). 4.8 is at rc2 (4 Dec 2026), not stable. | https://godotengine.org/download/archive/ |
| "stable" docs version | 4.7 | godot-docs `stable` branch `conf.py` |
| Web renderer | Godot 4 Web targets WebGL 2.0 via the **Compatibility** renderer only; Forward+/Mobile are not supported on Web. | [Exporting for the Web](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html) |
| Web threads | Since 4.3 single-threaded Web export is the default/preferred mode; it avoids cross-origin isolation (COOP/COEP) headers and "works very well on macOS and iOS". Thread Support requires `SharedArrayBuffer` + COOP/COEP headers. | same page |
| Safari | Docs note Safari has several WebGL 2.0 issues other browsers lack. | same page |
| HTTPS | Many browser features need a secure context (HTTPS; localhost usually exempt). | same page |
| C# on Web | Godot 4 C# projects cannot be exported to Web. | same page |
| Mobile Web | Runs with caveats; native Android/iOS "will always perform better by a significant margin". | same page |

Accepted decisions D-011/D-017 (2026-12-08): develop on **Godot 4.7.x stable** (currently 4.7.2), **typed GDScript**, **Compatibility renderer** on every target for visual parity, **single-threaded Web export**. Re-evaluate upgrading to 4.8 only after it reaches stable and only between milestones.

## 3. Layers
| Layer | Owns | Must not |
|---|---|---|
| **Simulation** | Authoritative battle state, formations, movement, contact, combat, morale, cohesion, rout, pursuit, victory. | Use nodes, rendering, wall-clock time, input. |
| **Command** | Orders, WEGO phases, commit/validation, command chain, delivery delay, AI order generation. | Bypass delay rules; give AI hidden information or bonuses. |
| **Presentation** | Battlefield rendering, soldier sprites, animation, effects, camera, interpolation, Ghost Army overlay. | Write to simulation state. |
| **UI** | Panels, HUD, briefing, AAR, quiz, result screen. | Hold game rules. |
| **Input** | Touch/mouse/keyboard → shared game actions (`select`, `set_destination`, `set_facing`, `context_menu`, `pan`, `zoom`, `commit`). | Know about platforms beyond its mapping. |
| **AAR/Learning** | Event timeline analysis, tactic evaluation (attempted/achieved/effective/decisive), lesson card, quiz, learning record. | Read animation state. |
| **Content** | Battle, unit, terrain, tactic, ghost and source data. | Contain code. |
| **Platform** | Saves, settings, audio, safe area, export/store integration. | Leak into simulation. |

Flow: Input → Command (orders) → Simulation (fixed ticks) → structured `BattleEvent`s → Presentation, UI and AAR.

## 4. Godot structure (target; M1 created the parts marked ✓)
```text
res://
  project.godot                     ✓ landscape, canvas_items/expand, Compatibility
  export_presets.cfg                ✓ Web preset, single-threaded
  scenes/{boot,menu,battle,ui}/     ✓ battle/battle.tscn
  scripts/
    core/          # ids, constants, seeded RNG wrapper, event types
    simulation/    # BattleState, Formation, rules — RefCounted, no Node   ✓ (movement/facing only)
    command/       # Order, WegoController, delay model
    ai/
    presentation/  # FormationView, SoldierSprite, camera, ghost overlay   ✓ battle_controller, formation_view, unit_art, battle_camera
    input/         # touch/mouse/keyboard → actions   ✓ touch_gestures
    ui/            ✓ battle_hud
    aar/  learning/
    platform/
  data/{battles,units,terrain,tactics,history}/
  assets/          # layout and naming in ART_BIBLE.md
  tests/{unit,simulation,integration}/   ✓ run_tests.gd + unit/
  tools/           # dev-only scripts (.gdignore), e.g. tools/art/bake_rig.py   ✓
```
Simulation classes extend `RefCounted`/`Resource`, not `Node`, so they run in headless tests and are independent of the scene tree. Keep autoloads to a minimum (e.g. one `GameSession` for scene flow and settings).

## 5. Authoritative state and events
BattleState: scenario id/version, phase, tick, seed, terrain, formations, commanders, orders, outcome, event log.
Formation: id, side, unit type, position, facing, formation shape/footprint, strength abstraction, cohesion, morale, condition (organised/disordered/retreating/routed), current order, contact state.
Order: id, issuer, target formation, type + parameters, issue tick, delivery tick, status.
Events (examples): `ORDER_ISSUED`, `ORDER_RECEIVED`, `FORMATION_MOVED`, `CONTACT_STARTED` (with front/flank/rear), `ATTACK_RESOLVED`, `FLANK_EXPOSED`, `ENCIRCLEMENT_CHANGED`, `MORALE_CHANGED`, `RETREAT_STARTED`, `ROUT_STARTED`, `PURSUIT_STARTED`, `BATTLE_ENDED`. AAR and Ghost comparison consume these events, never animations. Rule details: `SIM_MODEL.md`.

## 6. WEGO orchestration and time
Phases: `BRIEFING → PLANNING → COMMIT → RESOLUTION → ROUND_REVIEW → (PLANNING | BATTLE_END) → AAR`.
- Simulation advances in fixed ticks via an explicit `step()` call, driven by an accumulator in the battle controller. Rendering FPS, `delta` jitter and playback speed only change *how fast ticks are consumed*, never their content.
- Presentation interpolates between the last two tick snapshots for smooth movement.
- Tick length and round window are open (O-004).
- A worked example of a round is in `GDD.md` §4.1.

## 7. Determinism
- One seeded RNG owned by BattleState (wrapping `RandomNumberGenerator` with explicit `seed`/`state`); no global `randi()`/`randf()` in simulation.
- Stable iteration order (sorted ids); no dictionary-order dependence; no wall-clock time.
- Record scenario version, rules version and seed with every run (diagnostics, AAR, future replays).
- Risk: GDScript `float` is 64-bit; results should match on the same build/platform, but bit-identical results across CPUs/platforms are **not assumed**. MVP requires same-platform determinism; cross-platform replay identity is open decision O-012.

## 8. Presentation and performance
- One Formation ↔ one `FormationView` that spawns N soldier sprites. N depends on zoom/quality tier (LOD); changing N never changes the simulation.
- Soldier frames come from texture atlases/sprite sheets to limit texture switches and draw calls; prefer few large atlases (size limits in `ART_BIBLE.md`).
- Do not process soldiers that are off-screen (e.g. `VisibleOnScreenNotifier2D`/manual culling); reduce animation detail and effects at far zoom.
- Effects (dust, arrows) are cosmetic and capped per quality tier.
- Budgets to measure in M1 (not guaranteed): target 60 FPS on supported devices, stable 30 FPS as minimum on lower-end; memory budget and soldier count per tier set from M1 measurements on a real iPhone (Safari and later native).
- If many soldiers are needed, evaluate `MultiMeshInstance2D` or batched drawing only after profiling shows a need.

## 9. Platform, display and mobile UI
- **Orientation:** landscape (sensor landscape on mobile).
- **Stretch:** `canvas_items` stretch mode with `expand` aspect so different aspect ratios (16:9 to ~20:9, 4:3 tablets) show more map rather than letterboxing. Base resolution decided in M1 (proposal 1280×720 logical).
- **Safe area:** layout UI inside `DisplayServer.get_display_safe_area()`; the battlefield may extend under notches, controls may not.
- **Touch:** handle `InputEventScreenTouch`/`InputEventScreenDrag` directly; pinch-zoom and two-finger pan are computed from multiple touch indices. Map gestures: tap = select / set destination, drag from a selected formation = facing, long press = context menu, pinch = zoom, one-finger drag on empty map = pan. Thresholds (tap vs drag distance, long-press time) are tunable settings.
- **Touch targets:** minimum ~44 pt / ~9 mm physical (follow platform HIG; verify on device). Selection uses enlarged hit areas around formations, not sprite pixels.
- **Layout:** map uses most of the screen; bottom or contextual command panel; information layered (tap for details), no hover-only info; text readable at phone size; colour never the only signal.
- **PC/Steam:** mouse and keyboard map to the same actions; optional richer side panels. Every action remains possible by touch.

## 10. Web and iPhone Safari test strategy
- Export: Web, Compatibility renderer, Thread Support **off** (single-threaded) — matches docs and avoids COOP/COEP.
- Host on HTTPS from M1 on **itch.io** (D-019): HTML5 upload to a restricted/draft project page. Verify itch.io's current HTML5 upload limits and page-visibility options before the first upload.
- Test on a real iPhone in Safari each M1/M3 milestone: load time, FPS, touch gestures, safe area, audio unlock after first tap, memory/crash on reload, landscape rotation. Record device model, iOS version, Godot version and results in `PROGRESS.md`.
- Do not assume Web performance equals native; native iOS/Android builds are validated in M6.

## 11. Data
Scenario, unit and tactic data are data files versioned with the scenario. Format (Godot `Resource` `.tres` vs JSON) is open (O-013); recommendation: typed custom `Resource` classes for editor support, with a plain-text export for review.

## 12. Testing
- **Unit tests** for each simulation system (geometry, contact side, morale changes, delay).
- **Determinism tests:** run the same scenario + orders + seed twice, compare event logs and final state hashes.
- **Scenario tests:** frontal vs flank vs rear contact; restricted escape increases pressure; routed formations stop organised attacks; orders never act before delivery tick; phase transitions.
- **AAR consistency:** AAR claims are derivable from the event log.
- **Integration/manual:** touch input, UI layout on several aspect ratios, Web export smoke test, real iPhone Safari test.
- **Runner:** in-repo minimal runner (M1): `godot --headless --path . -s tests/run_tests.gd` runs every `tests/unit/test_*.gd` and exits non-zero on failure. Framework choice stays open (O-014); revisit if tests grow. Run `godot --headless --path . --import` once on a fresh checkout first.
- Tests prove software behaviour against the rules, not historical truth.

## 13. AI
Uses the same order interface, information rules and delay as the player; no hidden stat bonuses. MVP AI: scripted/priority-based plans per scenario with explainable choices; difficulty changes plan quality, not rules.
