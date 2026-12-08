# Development Roadmap

Build one convincing vertical slice before scaling content. Estimates must be made after repository and resource assessment.

## M0 — Audit and foundation
Deliver: repository audit; confirmed Godot version/export support; architecture; simulation boundaries; Art Bible; asset pipeline; mobile UI/input principles; risks.
Accept when: core docs agree, platform risks are known and M1 scope is approved.

## M1 — Visual and touch prototype
Deliver: minimal Godot project foundation if absent; small battlefield; one animated infantry character; tap selection, movement and facing; camera gestures; landscape responsive UI; HTTPS Web export; iPhone Safari test.
Accept when: a user can select and move a unit by touch, visuals are legible and actual iPhone browser limitations are recorded.

## M2 — Simulation core
Deliver: battle/formation model; fixed-step simulation; movement/facing; front/flank/rear geometry; combat; morale/cohesion; encirclement; retreat/rout/pursuit; order delay; deterministic scenario tests.
Accept when: repeatability and core tactical rules are covered by tests; simulation runs without rendered nodes.

## M3 — Cannae vertical slice
Deliver: source-reviewed scenario data; infantry/cavalry; WEGO; basic AI; objectives; event playback.
Accept when: complete battle can be played and key orders/outcomes are inspectable.

## M4 — Learning and AAR
Deliver: historical briefing; event-based AAR; Ghost Army comparison; lesson card; three-question quiz; basic repetition record.
Accept when: AAR matches event data and historical claims are sourced/qualified.

## M5 — User validation
Deliver: Web demo; iPhone Safari tests; usability/comprehension sessions; gameplay capture; landing-page demand test; performance improvements.
Accept when: testers can complete the loop and the team has evidence about engagement and demand.

## M6 — Release preparation
Deliver: Windows/Steam, native iOS and Android builds; platform UI/performance; save migration; accessibility; release QA and store materials.
Accept when: each release candidate has platform-specific verification.

## Deferred
More battles, campaign, multiplayer, leagues, replay sharing, rewind timeline, commander profile, decision journal, teacher suite and institutional licensing.

## Estimation policy
Provide ranges only after inspecting existing code, assets, developer capacity, research needs and platform constraints. Separate engineering, art, historical research and testing effort.
