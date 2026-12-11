# Decision Log
Last update: 2026-12-08. Do not silently convert an open question into an accepted decision.

## Accepted direction
| ID | Decision | Status | Notes |
|---|---|---|---|
| D-001 | Historical tactical strategy game with learning layer; not a classic RTS | Accepted | `GDD.md` §1 |
| D-002 | WEGO: simultaneous planning, then simultaneous fixed-step resolution | Accepted | `GDD.md` §4 |
| D-003 | Cannae is the first and only MVP battle; Malazgirt and Agincourt are catalogue-only | Accepted | `BATTLE_CATALOG.md` |
| D-004 | Morale, flanking, rear attacks, encirclement, command delay, rout and pursuit are core | Accepted | Formulas need tuning |
| D-005 | High-quality hand-painted/painterly 2D; not pixel art, photorealism or wooden blocks | Accepted | `ART_BIBLE.md` |
| D-006 | Simulation and visual presentation are separate; visuals cannot alter outcomes | Accepted | `ARCHITECTURE.md` |
| D-007 | Mobile-first, landscape, touch-first; core play never needs hover/right-click/keyboard | Accepted | PC input added on top |
| D-008 | Targets: iOS, Android, Steam/Windows; Web for development/test/demo; one project and content base | Accepted | — |
| D-009 | Godot 4 + typed GDScript; no C# and no GDExtension in the first phase | Accepted | C# cannot export to Web in Godot 4 |
| D-010 | About 60 battles and 30 principles long-term | Directional target | Not an MVP commitment |
| D-012 | MVP: player commands one side, AI the other; both plan in the same phase; two humans later | Accepted | Prompt of 2026-12-08 |
| D-013 | Tactics are evaluated separately as attempted / geometrically achieved / effective / decisive | Accepted | `GDD.md` §4.2 |
| D-014 | Animation starts with 4 directions; 8 only after M1 evaluation | Accepted | `ART_BIBLE.md` §4 |
| D-015 | Web export is single-threaded unless a later decision changes it | Accepted | Godot docs: preferred/default since 4.3, best on iOS |
| D-011 | Godot **4.7.x stable** (4.7.2 on 2026-12-08); re-evaluate 4.8 only after it is stable, between milestones | Accepted 2026-12-08 (Utku) | 4.8 was rc2 on 2026-12-08 |
| D-017 | **Compatibility** renderer on all targets | Accepted 2026-12-08 (Utku) | Only Web-capable renderer; visual parity |
| D-018 | Player commands **Carthage** in the MVP | Accepted 2026-12-08 (Utku) | Learning goal is executing the double envelopment |
| D-019 | iPhone/Web test hosting on **itch.io** (restricted/draft page), single-threaded HTML5 build | Accepted 2026-12-08 (Utku) | Was O-008 |
| D-016 | MVP retention: retry, wordless ≤90 s opening puzzle, short quiz, simple spaced repetition; no energy timers, loot boxes or aggressive ads | Accepted | Later features in `GDD.md` §11 |

## Open decisions
| ID | Question | Next step / recommendation |
|---|---|---|
| O-002 | Camera angle, world scale, sprite scale | Decide from M1 prototype on iPhone |
| O-003 | 4 vs 8 animation directions; E/W mirroring allowed? | Prototype 4, then evaluate |
| O-004 | Simulation tick length and WEGO round window | 0.1 s tick; M3 prototype uses a 20 s resolution window (200 ticks) and 8 rounds; to be confirmed by playtest |
| O-005 | Command delay formula | M2: base + messenger travel time from the commander (`SIM_MODEL.md`); tune in M3 |
| O-006 | Cannae force composition and deployment | Historical source review |
| O-007 | Scenario victory conditions | Implemented as proposal (collapse at ≥60 % routed/dispersed formations; at round 8 strength ratio ≥1.25 wins, else draw); tune after playtest |
| O-009 | Mobile and Steam pricing | Validate demand in M5 |
| O-010 | Replay/save depth in MVP | Keep minimal until core loop validates |
| O-011 | Who produces art (Utku with image tools, freelance painter, mix) and budget | Still open; needed before M1 art track |
| O-012 | Is cross-platform bit-identical determinism required (e.g. for shared replays)? | Not for MVP; revisit with replay sharing |
| O-013 | Data format: Godot `Resource` (.tres) vs JSON | Recommend typed `Resource` |
| O-014 | Test framework: in-repo minimal runner vs GUT addon | Recommend in-repo runner first (no dependency) |
| O-016 | Frame-by-frame sprite sheets vs 2D cut-out rig | Art trial: AI reference + cut-out rig works. M1 bakes the rig into sprite sheets (cheap to draw many soldiers). Decide after Utku's iPhone review |
| O-017 | Language of in-game text (Turkish, English, both) and localisation from day one? | Recommend English + Turkish string tables from M3 |

## Conflicts found and resolved (2026-12-08 review)
- Earlier ideas of wooden Kriegsspiel blocks / board-game pieces as the main visual direction: superseded by D-005. No file in the repository still uses them as main direction.
- `README.md` on `main` is a one-line placeholder; replaced by the documentation-pack README (PR #1).
- `CODEX.md` was requested for review but does not exist; nothing to preserve.

## Decision record format
Context; options; decision/rationale; trade-offs; date/approver; related files.
