# Art Bible — SANDTABLE
**Status:** v2 (2026-12-08). Single central document for art direction, asset production standards and asset pipeline. Numeric standards below are **initial proposals** to validate in the M1 prototype on a real phone; change them here (and log in `DECISIONS.md`) rather than in other files.

**Direction:** High-quality hand-painted / painterly 2D historical battlefield art with stylised realism. Atmospheric and tactile, always tactically readable on a phone. Not pixel art, not photorealistic, and not wooden Kriegsspiel blocks or board-game pieces.

## 1. Camera and battlefield
Landscape orientation; top-down with slight angle / three-quarter view. Preserve spatial relationships and readable formation geometry; terrain silhouettes must be clear. Natural light, soft shadows, atmosphere (haze, dust). Final camera angle, world scale and sprite scale are decided in M1 (O-002).

## 2. Characters
Realistic but stylised soldiers; period-appropriate clothing, armour, shields, weapons and standards (research-backed; do not claim exact accuracy without sources). Consistent proportions (proposal: ~6.5–7 heads tall), consistent light direction (proposal: top-left key light) and consistent brush rendering. Silhouettes must read at small size.

## 3. Factions
Differentiate Roman and Carthaginian forces by silhouette (helmet/shield shape), equipment, shield/banner design and restrained palette. Never rely on colour alone; colour-blind check is part of QA.

## 4. Animation states
- **Infantry (first character):** idle, walk, run/charge, attack, hit, retreat/rout, victory. Later: rally, death/fall (optional).
- **Cavalry:** idle, walk, gallop/charge, attack, hit, retreat/rout.
- **Directions:** start with **4 directions** (proposal: the diagonals SE, SW, NE, NW, which suit a three-quarter camera). Mirroring E↔W halves work but flips shield/weapon hand — allowed only if the result passes readability/accuracy review. Eight directions only after M1 testing (O-003).
- **Animations never affect simulation** (see `ARCHITECTURE.md` §3, §8). One simulation Formation is shown by several soldier sprites; reducing their number for performance does not change outcomes.

## 5. Environment, effects and banners
Terrain (grass, scrub, dry ground, river edge, tracks, gentle elevation cues), dust, arrows/javelins where appropriate, subtle impacts, smoke, period banners and unit markers. Effects must never hide facing, contact geometry or orders; effects are capped per quality tier.

## 6. UI art
Clear hierarchy, large touch targets, high contrast, safe-area-aware layout, minimal permanent clutter, contextual command panel. Icons + shapes, not colour alone. UI style complements the painterly world (parchment/ink accents allowed) but clarity wins.

## 7. Technical standards (initial proposals)
| Item | Proposal | Note |
|---|---|---|
| Logical base resolution | 1280×720, `canvas_items` stretch, `expand` aspect | `ARCHITECTURE.md` §9 |
| Soldier on-screen height | ~40–64 logical px at default zoom | validate readability on iPhone |
| Soldier source frame | 256×256 px canvas, character ~200 px tall | painted at 2× or higher, exported at this size |
| Cavalry source frame | 384×320 px canvas | — |
| Pivot | Bottom-centre at the feet (hooves centre for cavalry); same pixel in every frame | needed for stable placement/sorting |
| Animation FPS | 12 fps (idle 8 fps) | walk ~8 frames, attack ~8–10, hit ~4–6 |
| File format | PNG, RGBA, straight alpha, sRGB, transparent background | source PSD/KRA kept outside the game export |
| Atlas/sprite sheet size | ≤ 2048×2048 px per sheet, 2–4 px padding | 2048 is the minimum max texture size guaranteed by OpenGL ES 3.0/WebGL 2; verify on target devices |
| Godot import | Lossless (default) first; filter Linear with mipmaps for zoom-out; evaluate VRAM compression in M1 | not nearest (not pixel art) |
| Terrain | Painted tiles or large painted chunks (≤ 2048 px) + decal props | decided in M1 |

## 8. Asset folders and naming
```text
assets/
  characters/{rom,car}/<unit>/        # e.g. assets/characters/rom/inf_hastatus/
  cavalry/{rom,car}/<unit>/
  terrain/  props/  effects/  banners/  ui/  audio/
  _placeholder/                       # clearly marked temporary art
  _source/                            # optional; large sources usually kept outside repo
```
File name pattern (lowercase, snake_case): `<faction>_<unit>_<state>_<dir>[_<frame>].png`
Examples: `rom_inf_hastatus_walk_se.png` (sheet), `car_cav_numidian_charge_nw_03.png` (single frame), `terrain_grass_dry_01.png`, `ui_btn_commit.png`. Faction codes: `rom`, `car`; directions: `se, sw, ne, nw` (later `n, s, e, w`).

**Placeholders:** missing assets use simple, clearly labelled placeholders in `_placeholder/` with the final file name, so replacing them needs no code change.

## 9. Production pipeline
Prompts alone do not produce consistent professional game art; a consistency process is required.
1. Approve this direction and a small reference board (mood, palette, armour references with sources).
2. Create one **character reference sheet** per initial unit (front/back/side, colour callouts, equipment).
3. Approve scale and camera view with a mock-up on a phone screen.
4. Produce poses from the approved reference (pose guides, same light, same lens) — use image tools (e.g. ChatGPT image generation or others) with the reference attached, plus manual paint-over; never generate each frame independently without the reference.
5. Assemble sprite sheets, or use a 2D cut-out rig (e.g. Godot `Skeleton2D`/`AnimationPlayer`) if frame-by-frame consistency is too costly — decide after M1 (O-016).
6. Import into Godot; verify pivot, scale, timing, filtering.
7. Test on a real phone at all zoom levels.
8. Expand only after prototype approval.

Claude Code's role: folder structure, naming, Godot import/scenes/animation integration, detailed generation prompts, requirements docs, placeholders, QA checklists. Image generation itself is a separate process run by the team.

### Prompt template (for image tools)
`[Unit] — [faction], [period], hand-painted painterly 2D game sprite, stylised realism, three-quarter top-down view facing [direction], full body, [pose/state], consistent with attached reference sheet, top-left soft key light, transparent/plain background, no text, no frame, readable silhouette at small size.` Always attach the approved reference sheet and record the tool, date and prompt.

## 10. First visual prototype (M1)
Small battlefield patch; one Roman infantryman, one Carthaginian infantryman, one cavalryman (cavalry may stay placeholder in M1); first character with idle, walk, run/charge, attack, hit, retreat/rout and victory in 4 directions; selection/facing indicator; iPhone landscape readability test.

## 11. Visual QA checklist
- Silhouette readable at minimum zoom on an iPhone-size screen; faction distinguishable without colour.
- Same proportions, light direction, palette and brush style across frames and units.
- Pivot stable (no foot sliding/jitter); loop seams clean.
- Facing direction obvious; selection/order/morale indicators not hidden by effects.
- No artefacts (extra fingers, melted weapons, text/watermarks) from generators.
- Equipment checked against the reference board/sources; anachronisms logged.
- Import settings correct; atlas within size limit; performance measured.

## 12. Licensing checklist (every asset)
Creator/tool, source, date, prompt (if AI), licence and **commercial-use permission** recorded in an asset register. Check the image tool's current terms of use at generation time (they change). Do not assume downloaded or AI-generated assets are cleared for commercial use. Fonts and audio need the same record. Third-party references are used for study only, not traced.
