# SANDTABLE
**A mobile-first 2D historical tactical strategy game built around WEGO battles and post-battle learning.**

SANDTABLE lets players command formations in historically grounded battles, issue orders, watch both armies act simultaneously, and review their decisions against documented historical tactics. The goal is to teach tactical thinking, not fast clicking. Full vision: `GDD.md`.

## Current status (2026-12-08)
- **Milestone M0** (foundation, documentation only). See `PROGRESS.md`.
- No Godot project, code or assets yet. Nothing is playable.
- Planned engine: Godot 4 stable (proposal: 4.7.x, see `DECISIONS.md` D-011), typed GDScript, Compatibility renderer.

## Principles
- Command formations, not individual soldiers.
- WEGO: both sides plan, then orders resolve simultaneously after command delay.
- Morale, cohesion, flanking, rear attacks, encirclement and command delay matter.
- AAR and Ghost Army connect player decisions to historical tactics.
- Mobile-first, landscape, touch-first; targets iOS, Android, Steam/Windows, plus Web for testing/demo.
- High-quality hand-painted 2D art that preserves tactical readability.
- Historical claims require sources; uncertainty is visible.

## First vertical slice
Cannae only, teaching double envelopment. Malazgirt, Agincourt and the wider catalogue are long-term goals, not MVP commitments.

## How to start
1. Read `BASLA.md` (Turkish onboarding) or `CLAUDE.md` (working rules).
2. Check `ROADMAP.md` for the current milestone and `DECISIONS.md` for open questions.
3. When M1 is approved: install the Godot version in `DECISIONS.md` from https://godotengine.org/download/, then follow `ARCHITECTURE.md` §4 for project layout.

## Repository map
- `CLAUDE.md` — persistent Claude Code instructions
- `BASLA.md` — Turkish onboarding guide
- `GDD.md` — vision, core loop, WEGO example, MVP scope
- `ARCHITECTURE.md` — technical architecture, platform/mobile UI, Web/iPhone tests, testing
- `SIM_MODEL.md` — deterministic simulation rules
- `BATTLE_SPEC.md` — Cannae battle loop, controls and acceptance criteria
- `BATTLE_CATALOG.md` — long-term battle catalogue
- `ART_BIBLE.md` — visual direction, asset standards and pipeline
- `ROADMAP.md` — milestones M0–M6, acceptance criteria, effort ranges
- `DECISIONS.md` — accepted, proposed and open decisions
- `PROGRESS.md` — verified status
- `HISTORICAL_SOURCE_TEMPLATE.md` — record for every historical claim

This repository is the canonical source of truth.
