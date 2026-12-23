# ELYNDRA — Kael Varyn PixelLab Animation Handoff

**Status:** Copy-ready production brief. Artwork has not been generated, received or approved.
**Character ID:** `kael_varyn`
**Runtime target:** Godot 4.8 / `PixelCharacterVisual`
**Authority:** `data/art/chapter_01_asset_manifest.json` and `CHAPTER_01_CHARACTER_ANIMATION_MATRIX.md`

## 1. Identity lock — include with every generation

Create animation frames for the same approved Kael Varyn model. Do not reinterpret or redesign him.

- Victorian Gothic trench coat with a high standing collar.
- Beige waistcoat visible beneath the coat.
- Voluminous curly hair; preserve the approved hair silhouette and face.
- Sword-cane: a restrained, elegant cane with a concealed blade; never turn it into an oversized fantasy sword.
- Lean, vulnerable early-game build; grounded proportions, not chibi.
- Same coat length, collar shape, waistcoat, hair volume, face, boots, hand size and cane design in every frame.
- Side-facing profile for a 2D side-scroller. Create one facing direction only; Godot flips the sprite for the opposite direction.
- Pixel style: handcrafted clusters, hard shadows, clean pixel edges, no anti-aliasing, no vector look, no smooth digital painting, no 3D.
- Palette anchors: Soot Black #171c22, Ash Grey #52606d / #9fb0b5, Cold Stone #243035, Desaturated Brown #4e382f, Tarnished Iron #8fa3b0, Echo Ember #f59e0b. Keep Echo Ember extremely restrained on Kael.
- No new insignia, faction symbols, religious symbols, runes, text, watermark, UI, background, weapon glow or invented lore.

**Reference rule:** Use the approved Kael model sheet as the primary image reference for every generation. If PixelLab supports character consistency/reference strength, keep it high. Generate one animation at a time from that same reference. Do not use a previous animation's last frame as the sole identity reference.

## 2. Shared technical contract

| Property | Required value |
|---|---|
| Frame cell | 64×64 px |
| Ground pivot | (32, 60) in every cell |
| Strip layout | Horizontal, left-to-right |
| Background | Transparent RGBA |
| Edge quality | Hard pixel edges; nearest-neighbour |
| Facing | One consistent side-facing direction |
| Runtime strip | Exact manifest dimensions; no margins/gutters |
| Contact sheet | Separate review image; never runtime input |
| Canvas outside character | Transparent; no ground shadow extending outside cell |
| Consistency | Same baseline, scale, silhouette and costume in every frame |

The world position of Kael is the ground contact point. Keep both feet and all coat/cane motion inside each 64×64 cell. Do not move the baseline to fake body motion. Do not add transparent padding that differs between frames.

## 3. Animation production cards

Generate each card as its own strip. The exact ID, filename, dimensions, FPS, frame count and loop flag below match the current manifest.

### A. Idle — `CHR_KAEL_IDLE.png`

- Manifest: 256×64; 4 frames; 6 FPS; loop.
- Animation name: `idle`.
- Prompt: Create a restrained breathing idle for the locked Kael Varyn model. Across four subtle frames, show a small chest/shoulder breath, minimal coat-tail settling and a tiny natural hair movement. Keep both feet planted on the same baseline. Kael holds the sword-cane in a relaxed but ready position. The pose must communicate fatigue and alertness, not confidence or triumph. Frame 1 and frame 4 should connect seamlessly.
- Avoid: exaggerated breathing, bobbing baseline, blinking that changes eye identity, large coat flutter.

### B. Walk — `CHR_KAEL_WALK.png`

- Manifest: 384×64; 6 frames; 9 FPS; loop.
- Animation name: `walk`.
- Prompt: Create a six-frame cautious side-view walk cycle for Kael. Show clear alternating foot contact, passing and lift poses. His long Victorian trench coat follows the movement with restrained delayed motion; the waistcoat, collar and curly hair remain consistent. Keep the sword-cane controlled in one hand, with a believable walking grip. Preserve the ground contact line and make frame 6 transition smoothly back to frame 1.
- Avoid: running speed, exaggerated bounce, foot sliding, cane changing length or switching hands.

### C. Sword-cane basic attack — `CHR_KAEL_CANE_ATTACK.png`

- Manifest: 320×64; 5 frames; 12 FPS; one-shot.
- Animation name: `cane_attack`.
- Prompt: Create a five-frame compact melee attack using Kael's sword-cane. Sequence: (1) brief weight shift and readable anticipation, (2) controlled draw/extension of the concealed blade from the cane, (3) decisive short horizontal thrust or cut, (4) follow-through with the coat responding to momentum, (5) recovery to a stable ready stance. Keep the blade aligned to the cane and the hand grip anatomically consistent. The motion should feel precise and economical, not like a broad greatsword swing.
- Avoid: extra weapon, blade duplication, oversized slash arc, detached particles, gore, changing costume.

### D. Heavy Strike — `CHR_KAEL_HEAVY_STRIKE.png`

- Manifest: 384×64; 6 frames; 10 FPS; one-shot.
- Animation name: `heavy_strike`.
- Prompt: Create a six-frame heavier sword-cane attack. Sequence: (1) lower stance and draw the cane-blade back, (2) visible loading of weight through legs and torso, (3) strongest committed strike with clear silhouette, (4) impact follow-through, (5) controlled recovery with coat and hair settling, (6) return to ready stance. Distinguish it clearly from the basic attack through deeper weight transfer and a longer commitment, not through a larger weapon. Keep Kael grounded and vulnerable.
- Avoid: magic explosion, glowing blade, huge shockwave, airborne spin, changing body proportions.

### E. Dodge — `CHR_KAEL_DODGE.png`

- Manifest: 256×64; 4 frames; 14 FPS; one-shot.
- Animation name: `dodge`.
- Prompt: Create a four-frame quick grounded evasive step for Kael. Sequence: (1) compress knees and shift weight, (2) low quick lateral displacement pose, (3) coat trails behind while the cane stays close to the body, (4) regain balance in a guarded ready pose. The sprite itself must not travel across the strip; show the pose only, with feet and ground pivot consistently aligned. Godot handles world movement.
- Avoid: teleport afterimages, duplicated bodies, long roll, changing facing direction, leaving the cell.

### F. Guard — `CHR_KAEL_GUARD.png`

- Manifest: 128×64; 2 frames; 6 FPS; loop.
- Animation name: `guard`.
- Prompt: Create a subtle two-frame looping defensive guard stance. Kael turns his shoulders slightly toward the threat, keeps the sword-cane close and angled defensively, bends his knees and braces his weight. Frame 2 adds only a small breathing/coat adjustment. The pose should read as active defense, not an attack wind-up. Both frames share the exact ground baseline.
- Avoid: shield, new weapon, glowing barrier, large motion, changing cane grip.

### G. Hit reaction — `CHR_KAEL_HIT.png`

- Manifest: 128×64; 2 frames; 12 FPS; one-shot.
- Animation name: `hit`.
- Prompt: Create a restrained two-frame non-graphic damage reaction. Frame 1: a sharp recoil through the shoulders and torso, with the cane hand reacting but not losing the weapon. Frame 2: Kael catches his balance and begins returning to control. Keep the face, costume and body identity unchanged. This is a brief reaction, not a defeat.
- Avoid: blood, dismemberment, large knockback displacement, dropped cane, changing silhouette.

### H. Defeat — `CHR_KAEL_DEFEAT.png`

- Manifest: 384×64; 6 frames; 8 FPS; one-shot.
- Animation name: `defeat`.
- Prompt: Create a six-frame grounded defeat sequence for early-game Kael. Sequence: (1) loss of balance and weakened posture, (2) knees buckle, (3) cane slips downward but remains visibly associated with Kael, (4) Kael drops to one knee or collapses in a readable side-view silhouette, (5) settles into a still defeated pose, (6) final still pose held for the final frame. Keep all frames inside the same 64×64 cell and maintain the ground pivot. No gore. The last frame must be visually stable because the game holds it after the one-shot finishes.
- Avoid: disappearing character, dramatic explosion, body leaving frame, resurrection pose, looping motion.

## 4. Output filenames and manifest gate

| Asset ID | Filename | Dimensions | Frames | FPS | Loop |
|---|---|---:|---:|---:|---|
| CHR_KAEL_IDLE | `CHR_KAEL_IDLE.png` | 256×64 | 4 | 6 | Yes |
| CHR_KAEL_WALK | `CHR_KAEL_WALK.png` | 384×64 | 6 | 9 | Yes |
| CHR_KAEL_CANE_ATTACK | `CHR_KAEL_CANE_ATTACK.png` | 320×64 | 5 | 12 | No |
| CHR_KAEL_HEAVY_STRIKE | `CHR_KAEL_HEAVY_STRIKE.png` | 384×64 | 6 | 10 | No |
| CHR_KAEL_DODGE | `CHR_KAEL_DODGE.png` | 256×64 | 4 | 14 | No |
| CHR_KAEL_GUARD | `CHR_KAEL_GUARD.png` | 128×64 | 2 | 6 | Yes |
| CHR_KAEL_HIT | `CHR_KAEL_HIT.png` | 128×64 | 2 | 12 | No |
| CHR_KAEL_DEFEAT | `CHR_KAEL_DEFEAT.png` | 384×64 | 6 | 8 | No |

Expected folder: `assets/chapter_01/characters/`.

Keep every entry's manifest status as `planned` until the actual PNG has been received, dimension-checked, reviewed at native scale and previewed in Godot. Do not mark an asset `approved` merely because PixelLab completed generation.

## 5. Review checklist before approval

- [ ] All eight strips use the same approved Kael model reference.
- [ ] Correct filename, exact dimensions and transparent RGBA.
- [ ] Every cell is 64×64 with the same pivot/baseline (32, 60).
- [ ] No frame contains labels, grid lines, contact-sheet margins or watermark.
- [ ] Hair, face, collar, waistcoat, coat length, boots and cane remain consistent.
- [ ] Cane is the same size and design; grip changes only when the pose requires it.
- [ ] Idle/walk/guard loop cleanly; actions are non-looping.
- [ ] Dodge poses do not imply world displacement; Godot owns movement.
- [ ] Hit remains distinct from defeat.
- [ ] Defeat's final frame is stable and readable.
- [ ] Pixel edges remain crisp at native scale.
- [ ] All strips pass the manifest validator and headless importer.
- [ ] In-engine preview reviewed before status changes to `approved`.

## 6. Copy-ready PixelLab master instruction

Use this before each individual animation request:

> You are producing one runtime animation strip for ELYNDRA — THE LAST ECLIPSE. Use the supplied approved Kael Varyn model sheet as the immutable character identity reference. Preserve the Victorian Gothic trench coat, high standing collar, beige waistcoat, voluminous curly hair, face, proportions and sword-cane exactly. Create only the animation named in the task. Output a horizontal transparent RGBA PNG with the exact requested dimensions, one 64×64 frame per cell, ordered left-to-right. Keep the ground pivot at (32,60) in every cell. Use handcrafted hard-edged pixel clusters, nearest-neighbour pixel treatment and the established muted Gothic palette. No background, no text, no contact-sheet border, no watermark, no invented symbols, no additional props, no extra character, no anti-aliasing and no smooth painting. Also provide a separate labeled contact sheet for review. If any requirement cannot be met, report it instead of silently changing the specification.

## 7. Godot integration boundary

Once the eight strips are received and approved:

1. Place files in `assets/chapter_01/characters/` using exact filenames.
2. Change only the corresponding manifest entries from `planned` to `received` during review.
3. Validate PNG metadata and dimensions.
4. After human approval, change the entries to `approved`.
5. Run `godot --headless --path . --script res://tools/import_pixel_animations.gd`.
6. Assign generated `resources/art/characters/kael_varyn.tres` to Kael's `PixelCharacterVisual.sprite_frames` in a separate integration change.
7. Run Godot CI and inspect the Chapter 01 preview.

The importer does not auto-approve art or edit the scene. Do not replace the greybox until the approved resource is assigned and the in-engine result has been reviewed.
