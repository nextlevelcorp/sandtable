# SANDTABLE
**A mobile-first 2D historical tactical strategy game built around WEGO battles and post-battle learning.**

SANDTABLE lets players command formations in historically grounded battles, issue orders, watch both armies act simultaneously, and review their decisions against documented historical tactics. The goal is to teach tactical thinking, not fast clicking. Full vision: `GDD.md`.

## Current status (2026-12-08)
- **Milestone M1** (visual and touch prototype) in progress. See `PROGRESS.md`.
- A small touch prototype exists: move and turn formations, camera, placeholder art. No combat or game rules yet.
- Planned engine: Godot 4.7.x stable (`DECISIONS.md` D-011), typed GDScript, Compatibility renderer.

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
3. Install Godot 4.7.x (standard, not .NET) from https://godotengine.org/download/ and open `project.godot`. Press Play; on desktop the mouse emulates touch, the wheel zooms.
4. Tests: `godot --headless --path . --import` once, then `godot --headless --path . -s tests/run_tests.gd`.
5. Web build: install the 4.7.x export templates, then `godot --headless --path . --export-release "Web" build/web/index.html`. Serve `build/web` over HTTPS (itch.io, D-019).
6. Automatic Web build: `.github/workflows/web-pages.yml` imports, runs the headless tests and exports Web on every PR; pushes to `main` or the M1 branch also deploy to GitHub Pages (`https://nextlevelcorp.github.io/sandtable/`). Requires Settings → Pages → Source: GitHub Actions.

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
