# Art Bible — SANDTABLE

**Direction:** High-quality hand-painted / painterly 2D historical battlefield art with stylised realism. Atmospheric and tactile, but always tactically readable on a phone. Not pixel art, not photorealistic, and not wooden Kriegsspiel blocks.

## Camera and battlefield
Landscape orientation; top-down with subtle angled/three-quarter depth. Preserve spatial relationships and readable formation geometry. Terrain silhouettes should be clear. Final camera angle, world scale and sprite scale must be validated in the prototype.

## Characters
Period-inspired, recognisable silhouettes; consistent proportions, lighting and rendering; readable poses at small scale. Clothing, armour, shields, weapons and standards must be researched. Do not claim exact historical accuracy without evidence.

## Factions
Differentiate Roman and Carthaginian forces through silhouette, equipment, shield/banner design and restrained palette. Never rely on colour alone.

## Animation
Infantry states: idle, walk, run/charge, attack, hit/stagger, retreat, rout and optional victory/rally. Cavalry later: idle, walk, trot, charge, contact/attack, hit, retreat and rout.

Start with one representative infantry character. Four-direction animation may be enough for prototype; evaluate eight directions only after testing workload and readability.

## Environment and effects
Terrain, grass, scrub, rocks, tracks, elevation cues, dust, arrows/projectiles where appropriate, subtle impacts, smoke and banners. Effects must not hide facing, contact geometry or orders.

## UI
Clear hierarchy, large touch targets, high contrast, safe-area-aware layout, minimal permanent clutter, contextual command panel. Do not communicate critical information through colour alone.

## Asset pipeline
1. Approve this art direction and a small reference board.
2. Create one concept per initial faction.
3. Approve character scale and views.
4. Generate consistent animation poses using approved references.
5. Assemble sprite sheets or a suitable 2D rig.
6. Import into Godot and verify pivot, scale, timing and filtering.
7. Test at real mobile resolution and zoom levels.
8. Expand only after prototype approval.

AI-generated frames are not automatically consistent. Use fixed character references, pose guides, controlled editing and manual review; do not independently generate every frame without a consistency process.

## Technical asset metadata
For each production asset record format, dimensions, alpha/background, pivot, world scale, frame count/FPS, atlas rules, naming, compression/import settings, source and licence. Set exact numeric standards after prototype validation.

## Simulation/presentation boundary
A simulation Formation is not a sprite. One Formation may be represented by several animated soldiers. Simulation owns position, facing and state; presentation maps these to sprites. Reducing sprite count for performance must not change battle outcomes.

## First art prototype
Small terrain patch, one Roman infantryman, one Carthaginian infantryman, optional cavalry, infantry idle/walk/attack/retreat states, selection/facing indicator and iPhone landscape readability test.

## Licensing
Track creator/tool, source, date, licence and commercial-use permission. Do not assume downloadable or AI-generated assets are automatically cleared for commercial use.
