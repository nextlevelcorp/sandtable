# Project Progress
**Last update:** 2026-12-08  
**Current milestone:** M2 — Simulation core (started 2026-12-10 with Utku's approval).

## Real repository state
- M1 prototype on branch `claude/project-thread-d9krze` (PR pending review): Godot 4.7.2 project, placeholder art, touch controls, headless tests, Web export preset.
- Documentation merged to `main` from PR #1 (starter pack) and PR #2 (M0 documentation pass).
- `CODEX.md` does not exist.

## M0 checklist
- [x] Repository and branches audited (2026-12-08).
- [x] Product vision, design pillars and MVP scope documented (`GDD.md`).
- [x] WEGO flow documented with a worked example.
- [x] Architecture, layer separation, platform/mobile UI and test strategy documented (`ARCHITECTURE.md`).
- [x] Art direction, technical asset standards and pipeline documented (`ART_BIBLE.md`).
- [x] Roadmap with deliverables, dependencies, acceptance criteria, risks and effort ranges (`ROADMAP.md`).
- [x] Latest stable Godot version checked on official site: 4.7.2 (4.8 at rc2) — 2026-12-08.
- [x] Utku approved D-011 (Godot 4.7.x), D-017 (Compatibility renderer), D-018 (Carthage side) — 2026-12-08.
- [x] Hosting for iPhone tests chosen: itch.io (D-019) — 2026-12-08.
- [ ] Art production approach decided (O-011).
- [x] Documentation PRs #1 and #2 approved by Utku for merge — 2026-12-08.
- [x] M1 started with Utku's approval (2026-12-08).

## M1 checklist
- [x] Godot 4.7.2 project: landscape, `canvas_items` + `expand`, Compatibility renderer, touch emulated from mouse on desktop.
- [x] Placeholder battlefield (generated, not final art) and 2 Rome + 2 Carthage formations of 24 animated soldiers.
- [x] Soldier sheets baked from the art-trial cut-out rig (Roman hastatus SE, Iberian): idle, walk, attack, hit, victory. Retreat = walk turned away. Only one direction (SE + mirror).
- [x] Tap select, tap move, drag from formation = turn, drag from destination marker = final facing, long press = context menu, pinch/wheel zoom, one- and two-finger pan.
- [x] HUD inside safe area with large buttons (hold, retreat, attack/hit/victory animation test); debug line shows FPS, zoom, view and safe area.
- [x] Fixed-tick movement/facing simulation separated from presentation; 9 headless unit tests pass (incl. determinism).
- [x] Single-threaded Web export builds; smoke-tested in headless Chromium with touch emulation (tap, drag, long press, pinch, buttons): no page errors. Software rendering, so FPS there is not meaningful.
- [x] Web build reachable over HTTPS: GitHub Pages via CI (PR #4). itch.io upload (D-019) still optional.
- [x] First real iPhone Safari test (Utku, 2026-12-09): results table below. Retest after fixes pending.
- [x] Utku accepted M1 and approved merging PR #3 (2026-12-09).

### iPhone Safari test results
| Date | Device / iOS | Build | Load time | FPS (debug line) | Touch: tap / drag / long press / pinch | Safe area / notch | Notes |
|---|---|---|---|---|---|---|---|
| 2026-12-09 | iPhone (model/iOS not recorded), Safari, GitHub Pages | PR #3 @ 64b5c39 | not measured | 60 | tap ✓ / drag not reported / long press ✓ / pinch ✓ (stops at max zoom 2.5) | Safari address + tab bar cover ~28% of height; side bars outside safe area | HUD panel covered a formation at the map's bottom edge → fixed: camera can scroll past the bottom by the panel height; max zoom 2.5 → 3.5; PWA enabled so "Add to Home Screen" opens fullscreen landscape. Retest needed. |
| 2026-12-09 | same iPhone, Home Screen | d4b2af0 | ~7 s | — | tap select + tap move ✓; drag-to-turn not confirmed (no visual feedback while dragging → arrow preview added) | — | Soldiers readable when zoomed in. |

## M2 checklist
- [x] Simulation model: params, seeded RNG, event log, orders with messenger delay, commanders (`scripts/simulation/`).
- [x] Front / flank / rear contact from footprint geometry.
- [x] Combat, morale, cohesion; flank/rear shock and pressure; encirclement via escape directions.
- [x] Disordered, retreat, rout, rally, dispersal, pursuit, rout contagion.
- [x] 26 headless tests pass (17 new scenario tests incl. a full deterministic battle and seed sensitivity).
- [x] Debug view in the prototype: morale/cohesion bars, condition symbols, commander ranges, pending (undelivered) orders, event list, pause and 1x/2x/4x speed; tap an enemy to attack it. Browser smoke test: no errors.
- [x] 2026-12-10: Home Screen app kept showing the old build. Cause: the PWA service worker (enabled in M1 for fullscreen) is cache-first. Fix: PWA export off, fullscreen via the `apple-mobile-web-app-capable` meta tag, and CI publishes a self-removing `index.service.worker.js` (`tools/web/kill_service_worker.js`) so devices drop the old cache. Verified in headless Chromium (old PWA build → new deploy → registrations 0, caches 0, new page loads). Browsers only re-check a service worker about once per 24 h, so a device may need a manual cache clear once.
- [ ] Utku plays the sandbox on iPhone and gives feedback on readability and feel.
- [ ] Parameter tuning against Cannae needs (M3).

## M3 checklist (in progress, not accepted)
- [x] WEGO round flow (`scripts/command/wego_controller.gd`): planning (time stands still) → commit → 20 s resolution → round review → next round / battle end. Orders in transit carry over.
- [x] Victory rules (`victory_rules.gd`) and basic AI (`scripts/ai/simple_ai.gd`); both deterministic.
- [x] Cannae scenario data and loader (`data/battles/cannae.json`, `scenario.gd`): 8 Roman vs 7 Carthaginian formations, commanders, orientation per Polybius. Values are gameplay abstraction.
- [x] Play UI: phase indicator, "Emirleri ver" commit button, round summary, result screen with retry. Only Carthage formations can be commanded; drafts are marked as not yet delivered.
- [x] Source records written (`data/history/cannae_source_records.md`), status **pending human review**.
- [x] 50 headless tests pass, including a balance guard: a scripted pincer plan beats the AI, passive play and a frontal-only advance do not.
- [x] Browser/headless smoke test: scene boots, a draft is committed and the round resolves with no script errors.
- [ ] Cavalry art: **placeholder only** (infantry sprites reused at 1.3× scale, 5×2 soldiers). Real cavalry art is part of open O-011.
- [ ] River is a visual placeholder on the west edge; it has no gameplay effect.
- [ ] Touch playtest on iPhone and tuning from Utku's feedback; briefing screen (M4) not done.
- [ ] Balance is first-pass: the AI only engages the nearest enemy, so it is weaker than a human; thresholds in O-007 untuned.

## Later milestones (none started)
- [ ] Cannae historical source review completed.
- [ ] Art prototype approved.
- [ ] Cannae vertical slice playable.
- [ ] AAR and learning loop validated.

Checked items refer only to documentation work. They do not claim that implementation, historical research or platform testing has been done.
