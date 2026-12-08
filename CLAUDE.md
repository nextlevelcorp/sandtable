# Claude Code Project Instructions

## Source of truth
- This GitHub repository is canonical. Inspect the current branch, working tree, structure and relevant files before changes.
- Read this file, `DECISIONS.md`, `ROADMAP.md` and relevant specifications.
- Preserve existing work. Do not create duplicate documents or silently replace decisions.
- If existing repository content conflicts with these docs, report the conflict and propose a resolution before consequential changes.

## Where things are
Vision and MVP scope: `GDD.md` · technical design, platform/mobile UI, tests: `ARCHITECTURE.md` · rules: `SIM_MODEL.md` · Cannae: `BATTLE_SPEC.md` · art and assets: `ART_BIBLE.md` · phases: `ROADMAP.md` · decisions/open questions: `DECISIONS.md` · real status: `PROGRESS.md`. Do not copy the GDD into this file.

## Phase gate
- Work only inside the current ROADMAP milestone. Check its acceptance criteria before moving on.
- Do not start the next milestone (e.g. M1 code) without Utku's explicit approval.
- Do not convert an open decision in `DECISIONS.md` into an accepted one without approval.

## Communication
- Communicate in Turkish unless asked otherwise.
- Use English for code identifiers, class/function/variable names and filenames.
- State assumptions. Never present guesses as verified facts.

## Engineering
- Make small, testable changes.
- Do not invent Godot APIs, historical facts, sources or test results.
- Verify engine details against official documentation for the actual Godot version. Target: Godot 4 stable line recorded in `DECISIONS.md` (D-011); never guess a version number.
- Use typed GDScript. No C# (not exportable to Web in Godot 4).
- Renderer: Compatibility (the only Web-capable renderer). Web export: single-threaded unless a decision changes it.
- Simulation code must run headless without scene nodes; see `ARCHITECTURE.md`.
- Separate simulation from rendering, animation, UI and input.
- Keep simulation deterministic where practical; use explicit seeds for randomness.
- Presentation must never alter authoritative simulation outcomes.
- Add/update tests for simulation rules and bug fixes.
- Do not add dependencies, C#, GDExtensions or plugins without explaining compatibility and maintenance cost.

## Product constraints
- This is a historical tactical strategy game, not a conventional high-micro RTS.
- Core battle structure is WEGO: planning followed by simultaneous resolution.
- First vertical slice is Cannae. Do not expand MVP without approval.
- Morale, command delay, facing, flanking, rear attacks, encirclement, rout and pursuit are core concerns.
- Mobile-first, landscape, touch-first; mouse/keyboard also supported.
- Targets: iOS, Android, Steam/Windows and Web for testing/demo.
- Tactical readability on small screens is mandatory.

## Historical integrity
- Separate documented facts, scholarly interpretations, design abstractions and gameplay assumptions.
- Cite sources for historical claims and label contested interpretations.
- Automated tests validate software behaviour, not historical truth.

## Git and workflow
- Work on the assigned feature branch. Do not commit to the default branch unless instructed.
- Never merge, publish, deploy or release without approval.
- Do not delete or overwrite user files without explicit approval.
- Keep `PROGRESS.md` truthful: tick an item only after it is verified.
- Before substantial work, state plan, affected files, risks and acceptance criteria.
- After work, report files changed, tests run/results, limitations and remaining work.
- If asked only to plan/document, do not implement.

## Definition of done
A task is done only when the change is in scope, relevant validation is run (or inability is stated), documentation is updated, unrelated files are untouched, and limitations are reported.
