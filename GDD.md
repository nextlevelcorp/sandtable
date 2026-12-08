# Game Design Document — SANDTABLE
**Status:** Product direction baseline | **Genre:** Historical tactical strategy / educational strategy | **First vertical slice:** Cannae

## 1. High concept
SANDTABLE is a historical tactical strategy game in which players command formations in historically grounded battles. Players study terrain and forces, issue orders, watch both armies execute simultaneously, then review their decisions against documented historical tactics.

The game should make players think like commanders rather than click faster than an opponent.

## 2. Design pillars
1. Command formations, not individual-soldier micro.
2. WEGO planning and resolution.
3. Morale and cohesion are decisive systems.
4. Tactical learning is integrated into the AAR.
5. Historical claims are sourced and uncertainty is visible.
6. High-quality 2D art supports tactical readability.
7. Mobile-first interaction shapes design from the beginning.

## 3. Core loop
Briefing → inspect battlefield → plan orders → commit → simultaneous resolution → review → learn → retry.

## 4. WEGO
Both sides prepare orders during planning. Orders are committed, delivered through command/messenger delay, and executed during the same fixed-step resolution window. The player observes resolution rather than freely micro-managing units. First version: player commands one side and AI the other; architecture should allow both sides to become human-controlled later.

## 5. Tactical systems
Unit type, strength abstraction, formation and facing, movement, terrain, front/flank/rear contact, support, morale, cohesion, encirclement, escape routes, retreat, rout, pursuit, command hierarchy and order delay.

Do not reduce combat to a single strength comparison. Tactical position and morale must matter. Distinguish a tactic being attempted, achieving geometry, having an effect, and contributing to rout.

## 6. Historical content
Long-term ambition: about 60 battles and 30 tactical/strategic principles. These are directional goals, not MVP commitments.

### Cannae learning objective
Explore centre engagement, flank manoeuvre, encirclement pressure, cohesion and morale. Double envelopment is the central topic. Do not automatically label every surrounding manoeuvre as successful or historically accurate.

## 7. AAR and learning
AAR includes event timeline, player orders and major movements, morale/cohesion changes, turning points, tactical opportunities, comparison with sourced historical interpretation, one lesson card, three quiz questions and a learning/repetition record.

The AAR must distinguish the simulation's explanation from historical scholarship.

## 8. Learning beyond battle
Later, tactical ideas may be related to business, sport and project management. Analogies must state their limits; battlefield command is not equivalent to modern organisational leadership. A separate Strategy Workshop is a later possibility.

## 9. MVP — Cannae vertical slice
Required: small researched scenario; infantry and cavalry formations; selection, movement, facing and basic formation orders; front/flank/rear relationships; contact; morale/cohesion; encirclement pressure; retreat/rout/pursuit; command chain and order delay; WEGO; basic AI; victory conditions; event timeline; briefing; AAR; Ghost Army comparison; lesson card; three-question quiz; small set of animated representative soldiers.

Not required: 60 battles, full 30-principle curriculum, multiplayer, full campaign, advanced editor/mod tools, leagues, institutional suite or extensive replay-sharing infrastructure.

## 10. Platforms and controls
Targets: iOS, Android, Steam/Windows and Web for development/testing/demo. One shared simulation and content model; platform-specific UI, input and performance profiles.

Landscape, touch-first: tap to select; tap map to set destination; drag to set facing where appropriate; long press for contextual actions; pinch zoom; one-finger pan. Large touch targets, safe-area awareness and small-screen legibility. PC may add mouse/keyboard and richer panels but core actions remain touch-accessible.

## 11. Visual direction
High-quality hand-painted/stylised-realism 2D, slightly angled/top-down battlefield, period-inspired soldiers, cavalry, terrain, banners, dust and effects. Not pixel art; not wooden Kriegsspiel blocks. See `ART_BIBLE.md`.

## 12. Retention and business hypotheses
Early candidates: retry, minimal-text opening puzzle, short learning check, basic spaced repetition. Later: rewind/replay, shareable battle cards, anniversary challenges, weekly scenarios, Ghost Duel, commander profile, decision journal, teacher kit and team workshop.

Potential commercial routes (not decisions): free Steam demo + paid game, premium mobile, later educational licensing. Validate demand before major investment. Avoid loot boxes, energy timers and aggressive monetisation.
