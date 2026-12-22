# ELYNDRA — Chapter 01 Character Animation Production Matrix

**Status:** Production specification. No new PixelLab artwork is included or approved by this document.
**Related:** `data/art/chapter_01_asset_manifest.json`, `docs/production/CHAPTER_01_PIXEL_LAB_PROMPT_PACK.md`, `docs/production/PIXEL_ASSET_PIPELINE.md`.

## 1. Non-negotiable character identity

### Kael Varyn

Use the approved visual direction: Victorian Gothic trench coat, high standing collar, beige waistcoat, voluminous curly hair and sword-cane. Keep the approved face, hair silhouette, coat length, waistcoat and proportions consistent across every animation.

- Canvas: 64×64 per frame.
- Target visible character height: approximately 50 pixels; do not enlarge the head into a chibi proportion.
- Ground pivot: pixel coordinate (32, 60) in each frame.
- Gameplay anchor: local world position represents the ground contact point, not the sprite center.
- Keep the sword-cane readable but proportionate. Do not turn it into an oversized fantasy sword.
- Combat poses should show weight transfer and distinct weapon handling, not only rotate the same rigid body.

### Scout and Pilgrim

- Keep each NPC's approved Chapter 01 silhouette and outfit identical across all frames.
- Canvas: 64×64 per frame; pivot at (32, 60).
- Their social gestures must be restrained and readable at native scale.
- Do not add faction insignia, religious symbols, invented scripts or lore-bearing ornaments.

### Ashen Husk

- Treat the approved Ashen Husk design as the sole identity reference.
- Canvas: 64×64 per frame; pivot at (32, 60).
- Preserve anatomy and silhouette between idle, locomotion, attack, hit and defeat.
- The wind-up must communicate danger before the attack becomes active.

## 2. Animation list and gameplay intent

The asset manifest is authoritative for exact IDs, frame counts, dimensions, FPS and loop flags.

| Character | Animation | Frames | FPS | Loop | Intended trigger |
|---|---|---:|---:|---|---|
| Kael | Idle | 4 | 6 | Yes | No movement or action |
| Kael | Walk | 6 | 9 | Yes | Horizontal movement |
| Kael | Cane attack | 5 | 12 | No | Standard melee attack |
| Kael | Heavy strike | 6 | 10 | No | Heavy Strike skill |
| Kael | Dodge | 4 | 14 | No | Dodge input |
| Kael | Guard | 2 | 6 | Yes | Guard held |
| Kael | Hit | 2 | 12 | No | Damage received |
| Kael | Defeat | 6 | 8 | No | Health reaches zero |
| Scout | Idle / Walk | 4 / 6 | 6 / 8 | Yes | Default / movement |
| Scout | Greet / Point | 4 / 4 | 7 / 7 | No | Conversation / waymarker clue |
| Pilgrim | Idle / Walk | 4 / 6 | 6 / 8 | Yes | Default / movement |
| Pilgrim | Examine / Present record | 4 / 4 | 7 / 7 | No | Inspecting inscription / showing record |
| Pilgrim | Dialogue | 3 | 6 | Yes | Conversation idle |
| Ashen Husk | Idle / Stalk / Approach | 4 / 6 / 6 | 7 / 7 / 9 | Yes | Waiting / tracking / chase |
| Ashen Husk | Attack wind-up / Attack | 3 / 3 | 8 / 12 | No | Telegraph / damage action |
| Ashen Husk | Hit / Defeat | 2 / 5 | 10 / 8 | No | Damage / death |

The manifest includes each of these as a separate horizontal strip. Do not combine several animations into one strip unless the manifest is explicitly revised.

## 3. Frame-strip contract

- Every character animation strip is horizontal: `width = frame_width × frame_count`, `height = frame_height`.
- Standard character frame: 64×64. A four-frame strip is 256×64; a six-frame strip is 384×64.
- Frames are ordered left-to-right in playback order.
- Do not add gutters, borders, labels, shadows outside the canvas or contact-sheet margins to runtime strips.
- Contact sheets must be delivered as separate review files and must never be imported as runtime animation textures.
- Maintain the same pivot, baseline and camera-facing direction across all frames of a given character.
- For a side-scroller, provide the requested side-facing profile consistently. Do not alternate left-facing and right-facing art inside a single strip; runtime horizontal flipping handles direction.
- Keep VFX separate from the character strip and from the weapon sprite.

## 4. Animation quality gates

Reject or request correction if any of the following occurs:

1. Feet slide vertically while the character is meant to stand or walk on level ground.
2. The body changes height, head size, coat length or silhouette between frames.
3. The character's ground contact point jumps between frames.
4. The sword-cane changes length, hand placement or grip without an intentional pose transition.
5. The attack has no readable anticipation or recovery.
6. A hit or defeat frame changes the character's identity or costume.
7. Pixel edges become blurred, anti-aliased or smoothed.
8. Transparent padding changes unexpectedly and causes the sprite to appear to jump in-engine.
9. A contact sheet, reference sheet, UI label or watermark is included in the runtime strip.
10. NPC gestures imply unapproved faction, religious or cosmological lore.

## 5. Godot integration contract

Current controllers still draw temporary greybox silhouettes. This matrix does not replace those drawings or claim that animation playback is already wired.

When the art is approved and the runtime visual adapter is implemented:

- Keep each `CharacterBody2D` / collision node as the gameplay authority.
- Attach the visual animation node as a child; do not move the physics body to animate a pose.
- Keep the body collision shape independent of transparent sprite padding.
- Place the visual origin at the ground contact point using the manifest's (32, 60) frame pivot.
- Flip the visual horizontally for facing direction; do not mirror the collision shape or alter movement direction.
- Use one-shot playback for attacks, dodge, hit and defeat; use looping playback for idle, walk and guard.
- Do not let animation completion decide whether a hit is valid. Combat rules and hit timing remain gameplay code.
- If a required texture is missing, keep the current greybox visible. Never hide the fallback merely because a resource path was configured.
- Preserve nearest-neighbour filtering and integer-scale pixel presentation.

### Proposed state priority

When multiple visual states are requested in the same frame, use this priority:

1. Defeat
2. Hit reaction
3. Dodge
4. Attack / Heavy Strike
5. Guard
6. Walk
7. Idle

This is an animation presentation priority only. It does not change combat priority, invulnerability, cooldowns or damage rules.

## 6. PixelLab delivery checklist

For each animation ID in the manifest, deliver:

- Runtime PNG strip at the exact manifest dimensions.
- Separate labeled contact sheet.
- Original editable PixelLab project or source export where supported.
- Pivot and baseline confirmation: (32, 60).
- FPS and loop confirmation matching the manifest.
- A note for any frame that intentionally changes silhouette or weapon pose.

All manifest entries remain `planned` until the PNG is received and passes automated validation. Mark an asset `approved` only after a human review at native scale and an in-engine preview.
