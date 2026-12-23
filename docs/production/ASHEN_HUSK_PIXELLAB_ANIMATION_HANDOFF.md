# ELYNDRA — Ashen Husk PixelLab Animation Handoff

**Status:** Production handoff specification; artwork has not been generated, received, or approved.
**Source of truth:** `data/art/chapter_01_asset_manifest.json`
**Related:** `docs/production/CHAPTER_01_CHARACTER_ANIMATION_MATRIX.md`, `docs/production/ASHEN_HUSK_PIXEL_VISUAL_INTEGRATION.md`, `docs/production/PIXELLAB_SPRITE_STRIP_IMPORT_PIPELINE.md`.

## 1. Purpose and identity lock

Create the first complete runtime animation set for the Ashen Husk enemy in Chapter 01: *Ashes That Remember*.

Use the approved Ashen Husk design/reference already established for ELYNDRA as the only character-identity source. This handoff defines motion; it does not authorize redesigning the creature.

**Identity must remain stable in every frame:**
- Preserve the same head and torso silhouette, limb proportions, surface treatment, damage marks, and any approved identifying details from the reference.
- Keep the creature recognizably the same enemy in idle, movement, attack, hit, and defeat poses.
- Do not add armor, weapons, horns, extra limbs, glowing eyes, symbols, runes, faction marks, or lore-bearing details unless those details already exist in the approved reference.
- Do not make the Husk look like a skeleton, zombie from another franchise, armored knight, or generic fantasy demon.
- Maintain the established ELYNDRA handcrafted pixel-art language: hard pixel clusters, deliberate value grouping, restrained palette, readable silhouette, hard shadows, grounded dark-fantasy mood.
- No vector shapes, smooth digital painting, gradients used as a substitute for pixel shading, 3D rendering, anti-aliasing, blur, or AI-smoothed edges.

### Shared technical lock

- Frame canvas: **64×64 px**.
- Ground pivot: **(32, 60)** in every frame.
- Side-scrolling side profile; choose one facing direction for the complete strip. Runtime horizontal flipping handles the opposite direction.
- Horizontal strip, frames ordered left-to-right.
- Transparent RGBA background.
- Nearest-neighbour pixel edges; no semi-transparent glow haze around the body.
- Keep feet/ground contact on the same baseline. The pivot is the ground contact anchor, not the visual center.
- Keep the creature inside the 64×64 cell. Do not let a limb, claw, or effect spill into an adjacent frame.
- No labels, frame numbers, borders, gutters, contact-sheet layout, watermark, or background scenery in runtime strips.

**Global PixelLab prompt prefix (paste before each animation prompt):**

> ELYNDRA: THE LAST ECLIPSE, Chapter 01 Ashen Wastes. Animate the exact supplied approved Ashen Husk character reference; strict identity preservation across every frame. Handcrafted dark-fantasy pixel art, deliberate readable pixel clusters, hard shadows, restrained soot-black / ash-grey / cold-stone palette with only the reference's existing muted accents. 64x64 pixel cell, transparent RGBA, side-scrolling side profile, fixed ground pivot at x=32 y=60, consistent baseline and scale. Crisp nearest-neighbour pixel edges, no anti-aliasing, no blur, no vector art, no painterly smoothing, no 3D, no background, no text, no watermark. Output one clean horizontal runtime sprite strip with the exact requested frame count and no spacing between cells.

## 2. Authoritative asset specifications

Do not alter these values in PixelLab exports or the manifest.

| Animation | Asset ID | Frames | Strip size | FPS | Loop |
|---|---|---:|---:|---:|---|
| Idle | `ENM_ASH_HUSK_IDLE` | 4 | 256×64 | 7 | Yes |
| Stalk | `ENM_ASH_HUSK_STALK` | 6 | 384×64 | 7 | Yes |
| Approach | `ENM_ASH_HUSK_APPROACH` | 6 | 384×64 | 9 | Yes |
| Attack Wind-up | `ENM_ASH_HUSK_ATTACK_WINDUP` | 3 | 192×64 | 8 | No |
| Attack | `ENM_ASH_HUSK_ATTACK` | 3 | 192×64 | 12 | No |
| Hit | `ENM_ASH_HUSK_HIT` | 2 | 128×64 | 10 | No |
| Defeat | `ENM_ASH_HUSK_DEFEAT` | 5 | 320×64 | 8 | No |

All seven entries already exist in the manifest as `kind: animation`, `character_id: ashen_husk`. Their status must remain `planned` until real files are delivered and reviewed.

## 3. Animation prompts

### A. Idle — `ENM_ASH_HUSK_IDLE`

**Prompt:**

> Create a restrained four-frame idle loop for the exact Ashen Husk reference. The creature is stationary and barely alive, with a faint uneven rise and fall through the upper torso and a tiny delayed movement in one shoulder or hand. Keep the feet planted and the silhouette nearly still. Frame 1 is the neutral resting pose; frame 2 shows a subtle inward contraction; frame 3 reaches the smallest held breath; frame 4 eases back toward frame 1. The loop must be seamless, with no walking displacement, no attack anticipation, and no dramatic particles. Motion should feel unsettling through stillness rather than exaggerated shaking.

**Readability gate:** At native 64×64, the creature must still read as stationary. No foot sliding or baseline movement.

### B. Stalk — `ENM_ASH_HUSK_STALK`

**Prompt:**

> Create a six-frame slow stalking loop for the exact Ashen Husk reference. The creature advances with a low, cautious, predatory weight shift. Use small alternating foot placements, a forward-leaning torso, and restrained arm movement. Keep the head and shoulders slightly compressed, as if tracking a distant living target. Frame 1 establishes the low pose; frames 2–3 transfer weight and move one foot; frames 4–5 complete the opposite weight transfer; frame 6 returns to a pose that loops cleanly into frame 1. The motion is slow and deliberate, not a fast chase. Preserve the ground pivot and keep apparent world displacement suitable for an in-place loop.

**Readability gate:** Stalk must look slower and more deliberate than Approach. It must not drift horizontally inside the strip.

### C. Approach — `ENM_ASH_HUSK_APPROACH`

**Prompt:**

> Create a six-frame aggressive approach loop for the exact Ashen Husk reference. This is the enemy's faster pursuit gait: a forward-pitched torso, longer alternating steps, stronger arm counter-swing, and a more urgent body rhythm than Stalk. Frame 1 compresses into the forward gait; frames 2–3 show the first decisive step and weight transfer; frames 4–5 show the opposite step with a slight torso recoil; frame 6 returns naturally to the opening stride. Keep the creature's size and ground contact stable. The creature must not attack, leap, or travel across the canvas.

**Readability gate:** At normal playback speed, players must distinguish Approach from Stalk immediately, even without changing the enemy's scale.

### D. Attack Wind-up — `ENM_ASH_HUSK_ATTACK_WINDUP`

**Prompt:**

> Create a three-frame non-looping attack telegraph for the exact Ashen Husk reference. This is the readable warning before the strike, not the damaging strike itself. Frame 1: abruptly stop the locomotion and gather the body inward. Frame 2: pull the attacking shoulder and arm back while shifting weight onto the rear foot; expose a clear pause and tension in the silhouette. Frame 3: lean forward and begin committing toward the player, ending immediately before contact. Keep the attack direction consistent with the side profile. Do not show impact, damage sparks, blood, or a completed hit. Preserve the pivot and do not move the creature's root position.

**Readability gate:** The wind-up must communicate danger before the hitbox/damage event. Do not make the warning so brief or visually subtle that it is unreadable.

### E. Attack — `ENM_ASH_HUSK_ATTACK`

**Prompt:**

> Create a three-frame non-looping attack action for the exact Ashen Husk reference, following the separate Wind-up animation. Frame 1: the body drives forward from the prepared pose. Frame 2: the attacking limb reaches its clearest extension and the silhouette communicates the strike's active moment. Frame 3: recoil and begin recovery, returning the body toward a stable combat stance. Keep the motion compact and threatening, with no exaggerated screen-wide lunge. No weapon or projectile may be invented. Do not include a separate impact effect in the character strip; VFX, if later approved, will be a separate asset.

**Readability gate:** The active strike pose must be unmistakable. Recovery must not look like a second attack.

### F. Hit — `ENM_ASH_HUSK_HIT`

**Prompt:**

> Create a two-frame non-looping damage reaction for the exact Ashen Husk reference. Frame 1 shows a sharp recoil away from the incoming hit, with a compact shoulder and torso snap. Frame 2 shows the creature catching itself and beginning to recover to its prior stance. Keep the reaction short, readable, and grounded. Do not add blood, gore, detached body parts, new wounds, or a flash overlay. Preserve the original character silhouette and fixed ground pivot.

**Readability gate:** The reaction must read as received damage, not attack preparation or defeat.

### G. Defeat — `ENM_ASH_HUSK_DEFEAT`

**Prompt:**

> Create a five-frame non-looping defeat animation for the exact Ashen Husk reference. Frame 1: the creature loses tension and its upper body falters. Frame 2: its posture buckles as the legs begin to fail. Frame 3: it drops toward the ground in a controlled collapse. Frame 4: the body settles into a low, defeated shape. Frame 5: hold a final readable collapsed pose suitable for a terminal final frame. Keep the entire creature within the 64×64 cell and preserve the ground anchor as much as the collapse permits. No disintegration, dramatic explosion, loot, camera movement, or new particles; those are separate presentation systems.

**Readability gate:** Frame 5 must remain a clear defeated silhouette. It must not visually imply that the enemy is merely crouching or preparing another attack.

## 4. Export contract and filenames

Export seven separate transparent PNG strips using the exact paths below:

- `assets/chapter_01/enemies/ENM_ASH_HUSK_IDLE.png` — 256×64.
- `assets/chapter_01/enemies/ENM_ASH_HUSK_STALK.png` — 384×64.
- `assets/chapter_01/enemies/ENM_ASH_HUSK_APPROACH.png` — 384×64.
- `assets/chapter_01/enemies/ENM_ASH_HUSK_ATTACK_WINDUP.png` — 192×64.
- `assets/chapter_01/enemies/ENM_ASH_HUSK_ATTACK.png` — 192×64.
- `assets/chapter_01/enemies/ENM_ASH_HUSK_HIT.png` — 128×64.
- `assets/chapter_01/enemies/ENM_ASH_HUSK_DEFEAT.png` — 320×64.

Also deliver separate labeled contact sheets for human review. Contact sheets are review-only and must not be placed at runtime manifest paths. If PixelLab supports an editable source/project export, include it alongside the PNGs.

## 5. Review checklist

Review each strip at native 1× scale and in a nearest-neighbour enlarged view.

- [ ] Correct exact dimensions and frame count.
- [ ] Transparent RGBA background; no opaque matte.
- [ ] All frames use the same 64×64 cell and pivot (32, 60).
- [ ] No frame gutters, borders, labels, or watermark.
- [ ] Character identity and silhouette remain consistent.
- [ ] No anti-aliasing, blur, painterly smoothing, or stray pixels.
- [ ] Stalk is visibly slower than Approach.
- [ ] Wind-up is distinct from the active Attack.
- [ ] Hit is distinct from Defeat.
- [ ] Defeat ends in a stable final pose.
- [ ] Looping strips loop without a visible jump.
- [ ] Non-looping strips have a clear start and finish.
- [ ] The contact sheet is separate from runtime exports.

Do not change manifest status to `approved` merely because a PNG passes dimension validation. Approval requires human visual review and an in-engine preview.

## 6. Runtime integration notes and known gap

The current Ashen Husk controller remains the gameplay authority for detection, movement, attack range/cooldown, damage, health, loot, quest events, and removal. The optional visual adapter is presentation-only.

The current controller requests `attack` when its damage action resolves and requests `hit` on non-lethal damage. It updates generic locomotion through the shared adapter. The visual adapter supports the `stalk` and `approach` looping states, but the current controller does not yet explicitly select those two states; its generic locomotion currently requests `idle` / `walk`. The controller also does not yet request `attack_windup` before damage resolution.

Therefore:
- Delivering these PNGs does **not** mean all seven states are already triggered by gameplay.
- A later controller integration task must explicitly map enemy AI states to `stalk` / `approach`, request `attack_windup` before the damage event, and request `attack` at the appropriate action phase.
- The wind-up animation must not itself apply damage or decide hit validity. Combat rules, attack timing, cooldowns, and hit resolution remain in gameplay code.
- The current immediate defeat/removal lifecycle must not be silently delayed to accommodate the defeat animation. A future, separately reviewed change may add a controlled defeat presentation lifetime while preserving loot/quest events exactly once.
- Missing or unapproved animation resources must leave the greybox fallback and gameplay fully functional.

## 7. Completion boundary

This document is a copy-ready PixelLab production handoff only. It does not claim that PixelLab artwork exists, that the manifest is approved, that the defeat lifecycle has been changed, or that all seven animations are wired into gameplay.
