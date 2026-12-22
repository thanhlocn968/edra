# ELYNDRA — Chapter 01 PixelLab Prompt Pack

**Purpose:** Copy-ready art-generation briefs for the Ashen Wastes vertical slice.  
**Status:** Production prompts / art not yet generated or approved.  
**Reference authority:** ELYNDRA Pixel Art Art Bible, Kael Varyn approved model direction, Chapter 01 asset handoff.

## Global prompt prefix

Paste this style prefix before each asset prompt:

> Create handcrafted 2D pixel art for ELYNDRA — THE LAST ECLIPSE, a grounded Gothic dark-fantasy side-scrolling RPG. Use deliberate pixel clusters, clean pixel edges, hard readable shadows, restrained texture and a strong silhouette at native game scale. Palette anchors: Soot Black #171c22, Ash Grey #52606d and #9fb0b5, Cold Stone #243035, Desaturated Brown #4e382f, Tarnished Iron #8fa3b0, Echo Ember #f59e0b. No vector shapes, no smooth digital painting, no 3D render, no anti-aliased outlines, no glossy gradients, no UI, no captions, no lettering, no watermark. Keep the result compatible with a 2D side-view game.

## Prompt 01 — Ashen Wastes modular environment atlas

> Create a seamless modular environment tileset atlas for the Ashen Wastes. Canvas 512×512 pixels, transparent RGBA where appropriate, strict 16×16 logical tile grid, every tile aligned exactly to the grid. Include ash-covered ground edges, flat ground, cracked stone, buried masonry, broken wall segments, rubble piles, low ruin corners, dead roots, sparse dead vegetation, and a few dark stone trim pieces. Provide separate terrain pieces for top, middle, bottom and corners so the level can be assembled without stretching. Keep all tiles readable at native scale. Do not include characters, props that imply faction ownership, readable runes, signs, symbols or text. Do not blend adjacent tiles together. Return the atlas and a labeled contact sheet as separate outputs if supported.

**Acceptance:** Grid alignment verified; no half-pixel placement; tile edges connect without seams; no baked lighting that prevents reuse.

## Prompt 02 — Scout NPC

> Create the Chapter 01 Scout, stable identity ch01.scout. 64×64 pixel transparent RGBA sprite frames, side-facing three-quarter profile suitable for a side-scrolling game. Lean, alert, travel-worn survivor; asymmetrical weathered outer layer, compact field equipment, practical boots and restrained Tarnished Iron fasteners. The silhouette should communicate caution and route-watching rather than heroic military rank. Use Ash Grey and Desaturated Brown. No faction insignia, medals, ornate armor, oversized weapon, holy symbol or readable text. Keep the face and outfit consistent across all frames. Provide neutral idle, cautious greeting, pointing toward the damaged waymarker, and post-hunt acknowledgement poses. No weapon attack animation is required.

**Animation request:** idle 4 frames; walk 6 frames; greeting 4 frames; point 4 frames; post-hunt gesture 3 frames. Same baseline and proportions across strips.

## Prompt 03 — Pilgrim NPC

> Create the Chapter 01 Pilgrim, stable identity ch01.pilgrim. 64×64 pixel transparent RGBA sprite frames, side-facing three-quarter profile. Narrow layered travel garments, weathered cloak or wrap, compact document case or wrapped record bundle. The character should look observant and careful with claims, not like a priest, monarch, scholar-knight or confirmed faction member. Use Cold Stone, Ash Grey and muted Tarnished Iron. No holy symbols, faction marks, glowing magic, ancestry markers, rank insignia or readable writing. Preserve one consistent silhouette and outfit across all poses.

**Animation request:** idle 4 frames; walk 6 frames; examine stone 4 frames; present record 4 frames; cautious dialogue gesture 3 frames.

## Prompt 04 — Ashen Husk consistency and animation

> Use the existing approved Ashen Husk design as the sole identity reference. Do not redesign its anatomy, add lore-bearing mutations or change its silhouette. Create clean 64×64 transparent RGBA side-view frames with consistent baseline and scale. Keep attack anticipation readable and keep contact effects separate from the base sprite.

**Animation request:** idle 4 frames; stalk 6 frames; approach 6 frames; attack wind-up 3 frames; attack 3 frames; hit 2 frames; defeat 5 frames. Provide a frame-name contact sheet.

## Prompt 05 — Damaged waymarker

> Create a standalone inspectable environmental prop: an old broken stone waymarker, 64×64 transparent RGBA. Side-view silhouette, chipped top, fractured face and worn base. Suggest that an inscription once existed, but do not draw readable letters, invented runes, faction symbols or a recognizable alphabet. Use Cold Stone and Ash Grey with restrained Desaturated Brown dust. The object must remain legible against a dark ash landscape and must not resemble a shrine or gravestone.

## Prompt 06 — Echo site

> Create a standalone inspectable ground prop for the Ashen Wastes echo site, 64×64 transparent RGBA. A shallow broken stone depression with a few displaced fragments and a subtle warm ember seam at its center. The ember is a quiet interaction clue, not a magical explosion. Use Soot Black, Cold Stone, Ash Grey and a tiny amount of Echo Ember. No runes, glyphs, floating symbols, portals, faces or readable text.

## Prompt 07 — Inscription traces A, B and C

> Create three distinct but related 32×32 or 64×64 transparent RGBA stone fragments for the same damaged inscription. Trace A: a clean missing-name gap and a short broken groove. Trace B: two misaligned chisel marks. Trace C: a worn edge where the stone surface has been removed. Each must be a separate asset with a clearly different silhouette. Do not invent the missing name, alphabet, language, faction mark or symbol sequence. Use the same stone palette and pixel cluster scale across all three.

## Prompt 08 — Memory-bearing fragment

> Create a small physical stone/glass-like fragment, 32×32 or 64×64 transparent RGBA. It should feel like a real remnant found in ash, not a known magical artifact. Angular broken silhouette, muted Tarnished Iron and Cold Stone, with one restrained Echo Ember seam. No eye, face, runes, lettering, floating particles, aura, portal or cosmological symbol. The object must read clearly at native scale.

## Prompt 09 — Chapter 01 interaction VFX

> Create a restrained 4-frame 32×32 transparent RGBA pixel-art interaction cue family for inspectable props. One tiny ember pulse, one brief dust response, and one short memory-fragment glint. No large bloom, no screen-filling glow, no smooth gradients, no text. Use Echo Ember sparingly against the Ashen Wastes palette. Keep effects as separate frames and separate from the prop sprites.

## Export and import handoff

For every generated asset, provide:
1. Original/editable project if the tool supports it.
2. PNG export with exact dimensions and transparent background.
3. Frame strip and labeled contact sheet for animation.
4. Palette swatches or palette reference.
5. Pivot/origin and ground-baseline notes.
6. Recommended animation FPS.
7. A list of uncertain details rather than invented lore.

Do not upscale sprites with smoothing. Do not merge the tileset into one painted background. Keep props, NPCs, VFX and terrain in separate files. The Godot importer should receive clean PNGs with consistent naming and no baked UI or text.

## Naming targets

- CHR_SCOUT_IDLE, CHR_SCOUT_WALK, CHR_SCOUT_GREET, CHR_SCOUT_POINT
- CHR_PILGRIM_IDLE, CHR_PILGRIM_WALK, CHR_PILGRIM_EXAMINE, CHR_PILGRIM_PRESENT_RECORD
- ENM_ASH_HUSK_IDLE, ENM_ASH_HUSK_STALK, ENM_ASH_HUSK_ATTACK, ENM_ASH_HUSK_HIT, ENM_ASH_HUSK_DEFEAT
- ENV_ASH_TILESET_01
- PRP_DAMAGED_WAYMARKER, PRP_ECHO_SITE, PRP_INSCRIPTION_TRACE_A, PRP_INSCRIPTION_TRACE_B, PRP_INSCRIPTION_TRACE_C, PRP_MEMORY_FRAGMENT
- VFX_INSPECT_EMBER, VFX_ECHO_DUST, VFX_MEMORY_GLINT

## Review gate

Generated art remains unapproved until:
- It matches the global style prefix and approved Kael model direction.
- Pixel dimensions, grid and transparency are verified.
- NPC identity remains consistent across frames.
- No unapproved faction or cosmological iconography appears.
- All sprites are readable at native scale in the Chapter 01 preview.
- The art owner signs off before assets replace greybox placeholders.
