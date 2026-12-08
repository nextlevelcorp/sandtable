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
| D-016 | MVP retention: retry, wordless ≤90 s opening puzzle, short quiz, simple spaced repetition; no energy timers, loot boxes or aggressive ads | Accepted | Later features in `GDD.md` §11 |

## Proposed — waiting for Utku's approval
| ID | Proposal | Rationale |
|---|---|---|
| D-011 | Use **Godot 4.7.x stable** (4.7.2 on 2026-12-08); re-evaluate 4.8 only after it is stable, between milestones | 4.7.2 is the newest stable on godotengine.org/download/archive; 4.8 is rc2 |
| D-017 | Use the **Compatibility** renderer on all targets | Only Web-capable renderer; keeps visuals identical between Web tests and native |
| D-018 | Player side in MVP is Carthage | Learning objective is executing the double envelopment (O-015) |

## Open decisions
| ID | Question | Next step / recommendation |
|---|---|---|
| O-001 | Exact Godot version | See D-011; confirm with Utku |
| O-002 | Camera angle, world scale, sprite scale | Decide from M1 prototype on iPhone |
| O-003 | 4 vs 8 animation directions; E/W mirroring allowed? | Prototype 4, then evaluate |
| O-004 | Simulation tick length and WEGO round window | Prototype in M2 |
| O-005 | Command delay formula | Start simple (`SIM_MODEL.md`), tune |
| O-006 | Cannae force composition and deployment | Historical source review |
| O-007 | Scenario victory conditions | Proposal in `BATTLE_SPEC.md`; tune after playtest |
| O-008 | HTTPS hosting for iPhone tests | Recommend itch.io restricted page or Cloudflare Pages; GitHub Pages needs a paid plan for a private repo (verify) |
| O-009 | Mobile and Steam pricing | Validate demand in M5 |
| O-010 | Replay/save depth in MVP | Keep minimal until core loop validates |
| O-011 | Who produces art (Utku with image tools, freelance painter, mix) and budget | Needed before M1 art track |
| O-012 | Is cross-platform bit-identical determinism required (e.g. for shared replays)? | Not for MVP; revisit with replay sharing |
| O-013 | Data format: Godot `Resource` (.tres) vs JSON | Recommend typed `Resource` |
| O-014 | Test framework: in-repo minimal runner vs GUT addon | Recommend in-repo runner first (no dependency) |
| O-015 | Playable side(s) in MVP | See D-018 |
| O-016 | Frame-by-frame sprite sheets vs 2D cut-out rig | Decide after first character in M1 |
| O-017 | Language of in-game text (Turkish, English, both) and localisation from day one? | Recommend English + Turkish string tables from M3 |

## Conflicts found and resolved (2026-12-08 review)
- Earlier ideas of wooden Kriegsspiel blocks / board-game pieces as the main visual direction: superseded by D-005. No file in the repository still uses them as main direction.
- `README.md` on `main` is a one-line placeholder; replaced by the documentation-pack README (PR #1).
- `CODEX.md` was requested for review but does not exist; nothing to preserve.

## Decision record format
Context; options; decision/rationale; trade-offs; date/approver; related files.
