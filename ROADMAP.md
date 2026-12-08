# Development Roadmap
**Status:** v2 (2026-12-08). Build one convincing Cannae vertical slice before scaling content. Each milestone needs Utku's approval before the next starts.

**Effort estimates** are rough ranges for one developer working with Claude Code, plus separate art and research effort. They assume no existing code (true on 2026-12-08) and will be re-estimated at the end of each milestone. They are not commitments.

## M0 — Project and technical foundation *(current)*
- **Deliver:** repository audit; Godot version verified from official sources; architecture decisions; Art Bible; asset pipeline; mobile-first UI principles; risks and decision log.
- **Depends on:** nothing.
- **Accept when:** core docs agree with each other; Godot version, renderer and Web export mode proposed with sources; open decisions listed; Utku approves M1 scope.
- **Risks:** docs drifting from reality; decisions made without approval.
- **Effort:** 4–10 h (mostly done in this documentation pass; remaining: Utku review, decisions D-011/O-008).

## M1 — Visual and touch prototype
- **Deliver:** minimal Godot project (no simulation rules yet); small battlefield patch; one infantry character with idle/walk/attack/retreat (rest of the states if art is ready); tap select, tap move, drag facing; pan/pinch zoom; landscape safe-area UI; single-threaded Web export on HTTPS; real iPhone Safari test report.
- **Depends on:** M0 approval; hosting choice (O-008); first character reference + frames (art track).
- **Accept when:** on a real iPhone in Safari a user can select, move and turn a unit by touch; text and silhouettes are readable; FPS, load time and limitations are measured and written in `PROGRESS.md`.
- **Risks:** Safari WebGL 2 issues; touch gesture conflicts with browser gestures; art consistency across frames; scale too small to read.
- **Effort:** engineering 30–60 h; art 25–60 h (depends heavily on tool results and paint-over); testing 5–10 h.

## M2 — Battle simulation core
- **Deliver:** BattleState/Formation/Order model; fixed-step headless simulation; movement and facing; front/flank/rear geometry; combat; morale and cohesion; encirclement/escape routes; retreat, rout, pursuit; order delay; seeded RNG; event log; unit, determinism and scenario tests; debug view.
- **Depends on:** M1 (scene/input foundation); test runner choice (O-014); tick model (O-004).
- **Accept when:** simulation runs without rendered nodes; determinism test passes (same seed + orders → identical event log); scenario tests for flank/rear/delay/rout pass.
- **Risks:** tuning complexity; overly complex rules; float determinism across platforms (O-012).
- **Effort:** engineering 60–120 h; design/tuning 15–30 h.

## M3 — Cannae vertical slice
- **Deliver:** source-reviewed Cannae scenario data; infantry and cavalry; basic AI; command chain + messenger delay in play; WEGO planning/resolution UI; win/lose; result screen; core visual battle experience (soldier sprites, dust, banners).
- **Depends on:** M2; Cannae source review (O-006, O-015); Roman/Carthaginian infantry and cavalry art.
- **Accept when:** a full battle can be played by touch from briefing to result; key orders and outcomes are inspectable; double envelopment is achievable but not guaranteed.
- **Risks:** AI too weak/too scripted; readability with many formations on a phone; art volume.
- **Effort:** engineering 60–110 h; art 60–150 h; historical research 15–30 h.

## M4 — Learning system
- **Deliver:** historical briefing; event-based AAR; Ghost Army; tactic evaluation (attempted/achieved/effective/decisive); lesson card; three-question quiz; simple repetition record; wordless 90-second opening puzzle.
- **Depends on:** M3 event log; sourced Cannae interpretation for ghost keyframes.
- **Accept when:** AAR statements match the event log; historical claims are sourced or labelled; quiz and learning record work offline.
- **Risks:** over-claiming historical certainty; too much text on small screens.
- **Effort:** engineering 35–70 h; content/research writing 15–35 h.

## M5 — User testing and demand validation
- **Deliver:** Web demo; iPhone Safari tests; 5–10 user test sessions; learning and fun evaluation; performance/usability fixes; gameplay video; simple landing page and demand test.
- **Depends on:** M4.
- **Accept when:** testers complete the loop without help; evidence on comprehension, engagement and demand is written down; go/no-go decision for M6.
- **Risks:** low signal from a small sample; Web performance not representative of native.
- **Effort:** 40–80 h (tests, fixes, video, landing page).

## M6 — Release preparation
- **Deliver:** Steam/Windows build; native iOS and Android builds; platform UI and performance profiles; saves/settings; accessibility; release QA; store materials.
- **Depends on:** M5 go decision; developer accounts (Apple, Google, Steamworks); pricing decision (O-009).
- **Accept when:** each release candidate passes platform-specific verification on real devices.
- **Risks:** store review requirements; device fragmentation; signing/export setup.
- **Effort:** 80–160 h engineering/QA, plus store assets.

**Indicative total M1–M6:** roughly 450–1,000 h across all disciplines; high uncertainty, mostly from art volume and tuning.

## Deferred (outside MVP)
More battles (Malazgirt, Agincourt and the wider catalogue), 30-principle curriculum, two-human play, multiplayer, campaign, rewind and replay sharing, shareable battle card, On This Day missions, weekly scenario league, Ghost Duel, commander profile, decision journal, teacher/education kit, team/company workshop, institutional licensing, eight-direction animation (unless M1 shows it is needed).

## Estimation policy
Separate engineering, art, historical research and testing effort; give ranges; re-estimate at the end of each milestone from actual data.
