# Game Design Document — SANDTABLE
**Status:** Product direction baseline (v2, 2026-12-08) | **Genre:** Historical tactical strategy / educational strategy | **First vertical slice:** Cannae

This file is the single source for the game's vision, core loop and MVP scope. Other documents refer here instead of restating it:
technical design → `ARCHITECTURE.md`, rules → `SIM_MODEL.md`, Cannae scenario → `BATTLE_SPEC.md`, art → `ART_BIBLE.md`, phases → `ROADMAP.md`, decisions → `DECISIONS.md`.

## 1. Vision
SANDTABLE is a 2D historical tactical strategy game whose purpose is not only to let players replay historical battles but to make them *experience and learn* military tactical and strategic thinking.

The player is a commander. They study the battlefield, position formations, issue orders and observe what happens. The game should make players think like commanders rather than click faster than an opponent. It is **not a classic RTS**: continuous unit selection and real-time micro-management are not the core experience.

What makes SANDTABLE different:
- Playable simulations of historical battles.
- Real tactics taught in an understandable, experiential way.
- Morale, flanking, encirclement, retreat and command delay genuinely change outcomes.
- After the battle, the player's decisions are compared with the historical commander's tactics.
- Learned principles can later be related to decision-making, business, sport and project management (with stated limits, see §9).

## 2. Design pillars
1. Command formations, not individual-soldier micro.
2. WEGO: simultaneous planning, then simultaneous resolution.
3. Morale and cohesion are decisive systems; combat is not just numbers × damage.
4. Tactical learning is integrated into the After Action Review (AAR).
5. Historical claims are sourced; uncertainty and scholarly disagreement are visible.
6. High-quality hand-painted 2D art that never sacrifices tactical readability.
7. Mobile-first, landscape, touch-first from day one.

## 3. Core loop
1. Study the battlefield and the historical context (briefing).
2. Evaluate formations and the command structure.
3. Build a plan and send orders (planning).
4. Watch the battle unfold simultaneously (resolution).
5. Evaluate results (round review / battle end).
6. Compare own decisions with the historical commander (AAR + Ghost Army).
7. Learn the tactical principle and take a short check (lesson card + 3-question quiz) → retry.

## 4. WEGO
- Both sides create orders in the same planning phase. In the first playable version the player commands one side and an AI commands the other; the AI plans in the same phase using the same order interface. Two human players (hot-seat or online) is a later option the architecture must not block.
- Orders reach formations only after a command/messenger delay.
- Formations start executing an order only after it is delivered; until then they continue their previous order.
- Resolution runs in fixed simulation steps; both sides' movement and combat advance on the same timeline.
- During resolution the player observes (pause, speed, inspect) but does not directly control soldiers or rewrite committed orders.
- Outcome depends on the plan, formation state, terrain, morale and command delay — never on rendering speed or animations.

### 4.1 Worked example (illustrative numbers, not tuned values)
Assume a resolution window of 20 simulation ticks per round; numbers below are placeholders to explain the flow (tick length and window size are open decision O-004).

| Moment | Player (Carthage) | AI (Rome) | Simulation |
|---|---|---|---|
| Round 1 planning | Orders left-wing cavalry: "move to the Roman right-flank area". Orders centre infantry: "hold". | Orders centre infantry: "advance". | Nothing moves while planning. Player taps **Commit**. |
| Commit | — | — | Both order sets are validated and stamped with issue tick 0. Delay is computed per order (e.g. cavalry is near Hannibal → 3 ticks; a distant wing → 6 ticks). |
| Ticks 0–2 | Cavalry still on its previous "hold" order. | Roman centre order not yet delivered. | `ORDER_ISSUED` events only. |
| Tick 3 | Cavalry order delivered → starts moving. | — | `ORDER_RECEIVED`, `FORMATION_MOVED`. |
| Tick 5 | — | Roman centre order delivered → advances. | — |
| Ticks 11–20 | — | Roman centre contacts the Carthaginian centre frontally. | `CONTACT_STARTED` (front), `ATTACK_RESOLVED`, `MORALE_CHANGED`. |
| Round review | Player sees cavalry not yet in position; centre is under pressure. | — | Timeline of events is inspectable. |
| Round 2 planning | Player orders cavalry to attack the rear of the Roman cavalry wing; centre to give ground slowly. | AI re-plans with the same information rules. | Same cycle repeats. A later rear contact produces a larger morale shock than a frontal one, and restricted escape routes increase pressure (see `SIM_MODEL.md`). |

### 4.2 Evaluating a tactic (four separate questions)
The game and the AAR always distinguish:
1. **Attempted** — orders that express the tactic were given.
2. **Geometrically achieved** — formations actually reached flank/rear or encircling positions.
3. **Effective** — those contacts measurably changed combat/morale.
4. **Decisive** — they contributed to enemy morale collapse, rout or dispersal.

No tactic is assumed to succeed in every situation.

## 5. Tactical systems
Unit type and combat capability; facing and formation; movement, speed and terrain; front, flank and rear attacks; envelopment/encirclement and escape routes; morale loss and recovery; cohesion; disorder, rout and dispersal; pursuit and retreat; command chain; messenger/order delay; commander position and influence; mutual support and coordination. Rules are defined in `SIM_MODEL.md`.

Morale is a primary determinant of outcomes. Flank and rear attacks — especially under encirclement — must have meaningful morale consequences. The simulation must not overclaim historical realism.

## 6. Historical content and learning
### 6.1 Long-term ambition (not MVP)
About 60 battles, about 30 tactical/strategic principles, multiple eras and armies, sourced narratives and visible historiographical disagreement. Register: `BATTLE_CATALOG.md`.

### 6.2 Cannae learning objective
Primary: **double envelopment**. Secondary: centre under pressure, cavalry flank manoeuvre, encirclement pressure, cohesion and morale. Not every surrounding manoeuvre is labelled successful or historically accurate.

### 6.3 AAR (After Action Review)
- Summary of the player's orders and movements.
- Critical turning points of the battle.
- Tactics attempted / achieved / effective / decisive (§4.2).
- Comparison with the historical commander's strategy (sourced interpretation).
- Consequences of the player's decisions.
- One **lesson card** explaining the tactical principle.
- **Three-question quiz**.
- A **learning record** for the next repetition (simple spaced repetition).

### 6.4 Ghost Army
A semi-transparent overlay of the historical plan (scenario-authored keyframes of formation positions/facings, derived from sourced interpretation) shown alongside the player's replayed positions on the same timeline. Ghost data is presentation/AAR content only; it never takes part in the simulation. Where scholars disagree, the ghost shows one labelled interpretation, and the disagreement is noted.

Automated tests can prove the simulation follows its own rules; they cannot prove historical accuracy. Historical claims require human and source review (`HISTORICAL_SOURCE_TEMPLATE.md`).

## 7. MVP — Cannae vertical slice
A small but completable slice of Cannae. **In scope:**
- Basic infantry and cavalry formations.
- Formation selection, movement, facing and a basic formation shape.
- Front, flank and rear attacks; contact/combat resolution.
- Morale system; envelopment/encirclement; disorder, retreat and rout; pursuit.
- Order issuing; command chain and messenger delay.
- WEGO planning and resolution; player vs basic AI.
- Win and lose conditions; battle result screen.
- Historical briefing; Ghost Army comparison; AAR screen; lesson card; three-question quiz; simple learning record.
- Retry; a short wordless opening tactical puzzle (≤ 90 seconds, understandable without reading).
- A small set of animated representative soldiers (see `ART_BIBLE.md`).

**Out of MVP:** Malazgirt and Agincourt as playable battles (catalogue only), other battles, the 30-principle curriculum, two-human play, multiplayer, campaign, editor/mod tools, rewind and replay sharing, shareable battle cards, "On This Day" missions, weekly scenario league, Ghost Duel, commander profile, decision journal, teacher/education kit, team/company strategy workshop, institutional licensing.

Focus: make Cannae understandable, fun, visually striking and instructive before widening scope.

## 8. Platforms and controls
Targets: iOS, Android, Steam/Windows; Web for development, prototypes and demo/testing. One project, one simulation, one content base. Platform differences are limited to UI layout, input, resolution/aspect, performance profile and platform integrations (`ARCHITECTURE.md` §9).

Landscape, touch-first:
- Tap a formation to select.
- Tap the map to set a destination.
- Drag to set facing.
- Long press for contextual commands.
- Two-finger pinch to zoom; drag to pan.
- Large, easy touch targets; bottom or contextual command panel; map uses as much of the screen as possible; layered information.

Core play never depends on hover, right-click or keyboard shortcuts. PC/Steam may add mouse, keyboard and richer panels, but mobile-first never means less information on PC.

## 9. Learning beyond battle (later)
Tactical ideas may later be related to decision-making, business, sport and project management. Analogies must state their limits: battlefield command is not equivalent to modern organisational leadership. A Strategy Workshop is a later possibility.

## 10. Visual direction
High-quality hand-painted / painterly 2D, stylised realism, top-down with slight angle or three-quarter view, period-appropriate soldiers, terrain, banners, dust and effects. Not pixel art, not photorealism, not wooden Kriegsspiel blocks. Details: `ART_BIBLE.md`.

## 11. Retention and business hypotheses
Value comes from learning and tactical experience. No energy timers, loot boxes or aggressive ads.
- **MVP/early prototype:** wordless 90-second opening puzzle, retry, short learning check, basic spaced repetition.
- **Later:** rewind and replay sharing, shareable battle card, On This Day missions, weekly scenario league, Ghost Duel, commander profile, decision journal, teacher kit, team workshop, institutional licence.

Commercial hypotheses (not decisions; to be researched and tested): free Steam demo + paid full game; separate premium pricing for mobile researched later; institutional training licence as long-term option. Before major development investment, validate demand with visuals, a short gameplay video and a simple landing page (ROADMAP M5).
