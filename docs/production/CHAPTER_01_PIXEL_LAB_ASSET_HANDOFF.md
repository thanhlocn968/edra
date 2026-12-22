# ELYNDRA — Chapter 01 PixelLab Asset Handoff

**Package status:** PROPOSED ART BRIEFS — NOT APPROVED / NOT GENERATED  
**Target region:** Ashen Wastes  
**Style authority:** ELYNDRA Pixel Art Art Bible and approved Kael Varyn model direction  
**Production owner:** Art Director / Pixel-Art Technical Director

## Non-negotiable style constraints

- Handcrafted pixel art with intentional pixel clusters and hard-edged readable silhouettes.
- Gothic dark fantasy, weathered survival atmosphere, restrained visual storytelling.
- No vector-clean shapes, smooth digital painting, 3D renders, glossy mobile-game gradients, or AI-smoothed outlines.
- Palette anchors: Soot Black `#171c22`; Ash Grey `#52606d` / `#9fb0b5`; Cold Stone `#243035`; Desaturated Brown `#4e382f`; Tarnished Iron `#8fa3b0`; Echo Ember `#f59e0b`.
- Preserve the approved Kael Varyn identity: Victorian Gothic trench coat, high standing collar, beige waistcoat, voluminous curly hair and sword-cane. Do not redesign Kael in this package.
- All assets must be legible at native game scale. Avoid micro-detail that collapses when displayed.

## Technical export contract

| Asset class | Working target | Export requirements |
|---|---|---|
| NPC sprites | 64×64 RGBA frame | Transparent background, consistent ground baseline, no baked shadow |
| NPC model sheet | 4-direction or required side-facing pose sheet | Same body proportions and outfit between frames |
| Animation strips | Separate strips per action | Equal frame dimensions, explicit frame order, no gutters unless requested by importer |
| Environment atlas | 512×512 RGBA working atlas | 16×16 logical tile grid unless project TileSet says otherwise; no blended tile edges |
| Inspectable props | 32×32 or 64×64 RGBA | Clear silhouette, pivot/origin documented |
| VFX | 32×32 / 64×64 frame families | Transparent background, additive glow kept subtle and palette-limited |

These are handoff targets, not permission to change the existing project's import settings. Before final export, compare against the project's actual TileSet, sprite import filter, pixel scale and collision conventions.

## Asset brief A — Scout (`ch01.scout`)

**Narrative function:** Practical survivor who prioritizes keeping a route and shelter safe.  
**Silhouette:** Lean, alert, travel-worn; asymmetrical outer layer and compact field equipment.  
**Visual read:** A person who watches the horizon, not a heroic soldier.  
**Palette:** Ash Grey and Desaturated Brown with restrained Tarnished Iron hardware.  
**Avoid:** Noble regalia, ornate armor, oversized weapons, faction insignia not yet canon-approved.  
**Expression/pose set:** Neutral watch; guarded greeting; brief pointing gesture toward the damaged waymarker; post-hunt acknowledgement.  
**Animation ask:** Idle (4 frames), walk (6 frames), interaction gesture (4 frames), hit reaction (2–3 frames). Keep motion restrained and grounded.

## Asset brief B — Pilgrim (`ch01.pilgrim`)

**Narrative function:** Traveler searching for a missing record; observant, careful with claims.  
**Silhouette:** Tall or narrow layered travel garments with a distinctive document case or wrapped record bundle.  
**Visual read:** A keeper of fragments, not a priest, monarch, or confirmed member of any faction.  
**Palette:** Cold Stone, Ash Grey and muted Tarnished Iron; Echo Ember only for a tiny optional memory-related accent after review.  
**Avoid:** Holy symbols, faction marks, glowing magic, identifiable rank or ancestry not approved by story.  
**Expression/pose set:** Observing stone; holding a record; cautious explanation; presenting the memory fragment.  
**Animation ask:** Idle (4 frames), walk (6 frames), examine object (4 frames), dialogue gesture (3–4 frames).

## Asset brief C — Ashen Wastes environment kit

Build a reusable modular kit before painting a complete level:
- Ground: compact ash soil, cracked stone, buried masonry, shallow rubble.
- Vertical structure: broken waymarker base, eroded wall, leaning post, low ruin fragments.
- Background layers: distant ruined silhouettes, ash haze, sparse dead vegetation.
- Foreground blockers: stones, dry roots and low debris that do not obscure the player silhouette.
- Three inscription-trace props, one echo-site focal prop and one memory-bearing fragment as separate inspectable objects.

**Readability rule:** Interactive objects need a distinct silhouette and a restrained Echo Ember cue; do not use the same cue on decorative props.

## Asset brief D — Memory-bearing fragment\n\nA small, inspectable shard-like object found near the Pilgrim's rest point. It must read as a physical remnant, not a glowing magical artifact or a known cosmological relic. Use Cold Stone and Tarnished Iron with a restrained Echo Ember seam. Keep the silhouette distinct at 32×32 or 64×64 and export a separate subtle interaction highlight. Do not add runes, writing or faction symbols.\n\n## Asset brief E — Ashen Husk

Reuse the already established enemy identity and combat silhouette. This brief requests consistency passes only:
- Idle / stalk / approach / attack wind-up / attack / hit / defeat states.
- Maintain readable anticipation before damage frames.
- Keep weapon/contact effects separate from the base sprite.
- Do not increase visual threat level or add lore-bearing anatomy without narrative approval.

## Copy-ready prompt pack\n\nUse `docs/production/CHAPTER_01_PIXEL_LAB_PROMPT_PACK.md` for nine copy-ready prompts covering the environment atlas, Scout, Pilgrim, Ashen Husk, waymarker, echo site, inscription traces, memory fragment and interaction VFX.\n\n## Required PixelLab delivery

For every asset, return:
1. Source/editable project if PixelLab supports it.
2. Transparent PNG exports and exact pixel dimensions.
3. Contact sheet with frame names and order.
4. Palette swatches or palette reference.
5. Pivot/origin and baseline notes.
6. Animation frame rate recommendation.
7. A list of unresolved visual ambiguities; do not silently invent lore marks.

## Acceptance checklist

- [ ] Native-scale silhouette readable against Ashen Wastes background.
- [ ] No anti-aliased or semi-transparent edge contamination.
- [ ] Consistent proportions across animation frames.
- [ ] Correct approved Kael model preserved in any comparison sheet.
- [ ] No unapproved faction insignia, sacred symbols, currency marks or lore text.
- [ ] All interactive props separable from background tiles.
- [ ] Sprite and atlas dimensions verified before import.
