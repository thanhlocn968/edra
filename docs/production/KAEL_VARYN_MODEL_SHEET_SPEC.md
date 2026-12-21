# ELYNDRA — THE LAST ECLIPSE
# KAEL VARYN — CHARACTER MODEL SHEET SPECIFICATION

- **Document status:** Approved design specification for the next art-production stage
- **Project:** ELYNDRA — THE LAST ECLIPSE
- **Engine target:** Godot 4.8
- **Primary format:** 2D side-scrolling pixel art
- **Character canvas:** 64×64 px
- **Scope:** Character visual specification and animation constraints. This document does not contain production sprites or game code.

> **Review note:** The project owner has expressed approval of the current visual direction and the three Style Test concepts. The original PNG files have not yet been independently inspected in this review, so exact pixel placement, alpha transparency, sprite readability, and in-engine scale remain pending asset verification. Treat this document as the approved production brief, not as proof that the source images passed technical QA.

---

## 1. Body proportions and pixel grid

- **Canvas:** 64×64 pixels per frame.
- **Visible character height:** approximately 50 pixels, from the top of the head to the bottom of the boots.
- **Head-to-total-body ratio:** approximately 1:4.5. Avoid chibi proportions; the intended look is grounded, semi-realistic gothic pixel art.
- **Baseline / foot anchor:** Y = 60, with the bottom-center of the feet as the reference point.
- **Transparent padding:** preserve sufficient clear space around the silhouette; do not crop hair, cloak, or weapon during export.

The Y=60 baseline is an art-sheet convention. The final Godot pivot, collision shape, and camera framing must be checked in the actual scene and adjusted independently if needed. Do not assume the existing greybox collision dimensions are final.

## 2. View directions

### 2.1 Side view — primary gameplay view

- Facing right for the initial approved reference.
- Keep the near shoulder partially overlapping the far shoulder to establish depth.
- Sword arm rests naturally in front of the body.
- Cloak hangs behind Kael and reacts to movement through controlled follow-through.
- Preserve the same head, hair, cloak, belt, sword, and boot proportions in all side-view frames.

### 2.2 Front and back views — proposed supplementary views

These views are proposed for cutscenes, turnarounds, or future presentation needs. They are not required for the initial side-scrolling gameplay sprite set and are not yet locked as production-ready designs.

- Front: tired, angular face; worn travel clothing; cloak framing the body.
- Back: cloak covers most of the back; retain the recognizable torn hem and shoulder silhouette.

Do not invent new costume insignia, symbols, or lore-bearing markings without a separate approved brief.

## 3. Head, clothing, armor, and body details

### Head and hair

- Black / charcoal hair, roughly shoulder length.
- Messy, uneven strands; ash and dust may be suggested through restrained grey pixels.
- Off-center parting; unkempt rather than styled.
- Angular, gaunt face with a weary but determined expression.

### Cloak

- Main color: Soot Black (#171c22).
- Torn, uneven lower hem.
- Rough dark repairs or stitching may be used sparingly.
- Cloak covers the back and part of the right shoulder as described in the side-view design.
- The cloak must remain a recognizable silhouette feature in idle, walk, run, attack, hurt, and death animations.

### Garments and armor

- Worn leather underlayer in Desaturated Brown (#4e382f).
- Aged leather chest protection with small, dull iron fittings.
- Dark coarse-fabric trousers.
- Wrapped ankles and worn, high leather boots.
- Avoid polished plate armor, royal clothing, ornate decoration, or a pristine heroic appearance.

### Hands and legs

- Leather wrist wraps.
- Rough, practical hands.
- Heavy boots and grounded foot placement.
- Movement should communicate weight and fatigue without making controls feel sluggish.

## 4. Weapon system, grip, and proficiency

Kael is not restricted to a single weapon. He can use multiple weapon families, and his stance, grip, handling, and combat animation must respond to both the equipped weapon and his proficiency with it. The short sword in the initial Style Test is one early visual reference, not a permanent weapon lock.

### 4.1 Weapon-family presentation

The following are proposed weapon families for the art and animation system. The final playable list and combat rules must be confirmed separately against the game design:

- **One-handed swords:** compact or extended guard, one-hand grip, adaptable ready stance.
- **Two-handed swords / great weapons:** two-hand grip, wider stance, visible weapon weight and slower recovery.
- **Daggers / short blades:** close grip, compact guard, quick directional changes.
- **Axes / blunt weapons:** weight-led stance, stronger wind-up and follow-through.
- **Spears / polearms:** longer reach, two-hand spacing, thrust-oriented alignment.
- **Bows / ranged weapons:** distinct aiming posture, draw/release/recovery poses.
- **Shields:** off-hand equipment changes arm placement, torso angle, guard silhouette, and defensive animations.

Do not assume every family is available at the start. This list is an art-system planning reference, not a declaration of the final inventory.

### 4.2 Proficiency-driven stance and handling

Weapon type defines the base grip and movement vocabulary. Proficiency changes how naturally and skillfully Kael performs those movements. Use clear visual progression, not arbitrary costume changes:

- **Untrained / low proficiency:** hesitant grip, imperfect alignment, guarded or awkward preparation, slower recovery, occasional overcommitment. The pose must remain readable and must not make the character look comically incompetent.
- **Developing proficiency:** more stable grip, improved balance, cleaner transitions between ready, attack, and recovery poses.
- **High proficiency:** confident weapon control, efficient movement, precise spacing, controlled follow-through, and distinct advanced techniques where supported by gameplay.

Exact proficiency tiers, numeric thresholds, attack speed, damage, and unlock rules belong to the gameplay specification and are not defined here. Art must not imply a gameplay bonus that the systems do not implement.

### 4.3 Idle and ready stance rules

There is no single universal weapon-holding idle pose. The idle pose is selected from the equipped weapon family and Kael's proficiency. Each weapon-family/proficiency combination must have a coherent ready stance and a consistent loop. Do not alternate between unrelated grips within one idle animation.

### 4.4 Initial short-sword reference

For the short-sword Style Test only:
- **Blade:** Tarnished Iron (#8fa3b0), with restrained signs of age and wear.
- **Grip:** dark leather wrap.
- **Guard:** simple straight crossguard.
- **Scabbard:** worn and attached diagonally at the left side of the belt, where visible in the chosen view.

The final short-sword idle pose will be selected after inspecting the actual source PNG and planning the weapon's proficiency variants.

## 5. Kael personal palette

| Palette group | Color | Intended use |
|---|---|---|
| Soot Black | #171c22 | Cloak, deepest outlines |
| Ash Grey | #52606d / #9fb0b5 | Hair, cloak shadow/highlights, ash details |
| Desaturated Brown | #4e382f | Leather, belt, worn garments |
| Tarnished Iron | #8fa3b0 | Sword, armor fittings |
| Skin | #a2836e / #6b5242 | Face and hands, light/shadow |
| Echo Ember | #f59e0b / #d97706 | Resonance / memory-echo accents only |

Use a restrained, consistent ramp within these palette groups. Do not introduce unrelated saturated colors. Echo Ember is not a general decoration color and must not be applied to ordinary clothing or equipment.

## 6. Unchangeable identity features

1. Messy, shoulder-length black / charcoal hair.
2. Distinctive torn cloak covering the back, with an uneven hem.
3. Gaunt, weathered appearance; no polished knight armor or royal costume.
4. Kael's weapons must retain a believable, timeworn survival-world design. The short, aged sword is the initial Style Test weapon, not a permanent restriction on his arsenal.

These identity features must remain recognizable across animation states and future equipment variations unless a later story-approved design explicitly changes them.

## 7. Expressions and combat states

- **Idle / breathing:** alert eyes; subtle chest or shoulder movement, approximately 1–2 pixels where practical. Avoid whole-body pixel jitter.
- **Light attack:** decisive weapon-family-appropriate action initiated from the hips and torso; the equipped weapon and cloak follow through with believable timing.
- **Weapon proficiency:** grip, stance, anticipation, execution, and recovery should visibly reflect Kael's proficiency with the currently equipped weapon.
- **Hurt:** brief recoil or half-step, head lowered, expression tightened by pain.
- **Resonance Without Origin:** restrained Echo Ember glow around the temple and hand when Kael hears an echo of erased history. The effect should feel anomalous and costly, not like a routine fire spell.
- **Death:** collapse with clear loss of balance and weight; avoid a weightless or cartoonish fall.

## 8. Animation consistency rules

- Keep the foot baseline at Y=60 across frames in a given grounded animation. Intentional airborne or falling poses may move relative to the baseline but must preserve a consistent anchor convention.
- Keep the character's center of mass and overall silhouette volume coherent.
- Do not arbitrarily change cloak length, hair length, head size, sword length, or body proportions between frames.
- Prevent pixel jitter: features should move deliberately, not flicker due to inconsistent redraws.
- Use hard pixel edges. No blur, soft vector gradients, or smoothing filters.
- Keep outlines and shading consistent with the approved palette.
- Export sprite frames at native pixel resolution; do not use AI upscaling as a substitute for native pixel-art detail.
- Keep transparent backgrounds for character sprites and verify the alpha channel in the exported PNG.
- Use a consistent frame naming convention and document frame order, frame duration, and animation origin.

## 9. Initial animation list

The list below is the first baseline set for the initial weapon implementation. It must not be interpreted as a sword-only animation architecture. Weapon-family-specific animation sets or reusable motion layers will be planned separately. At minimum, weapon-ready idle, locomotion, attack, hurt, and recovery poses must account for the equipped weapon and proficiency.

| Animation ID | Purpose | Initial frame target |
|---|---|---:|
| idle | Standing, breathing, observing | 4–6 |
| walk | Slow, heavy walk across ash | 6–8 |
| run | Faster movement / escape | 6–8 |
| attack_light_1 | First standard slash | 4–6 |
| attack_light_2 | Second standard slash | 4–6 |
| hurt | Receive damage | 3 |
| death | Kneel / collapse to ground | 6 |

Frame counts are initial production targets, not rigid limits. Prioritize readable anticipation, contact, follow-through, and recovery over adding frames without purpose.

## 10. Production handoff and acceptance checklist

Before approving the complete Kael model sheet:

- [ ] Confirm the actual Style Test PNG is available and inspect it at native 1× scale.
- [ ] Verify 64×64 dimensions and RGBA/alpha transparency.
- [ ] Confirm the idle sword pose (lowered or 45-degree loose hold).
- [ ] Produce a side-view turnaround reference before front/back views are treated as final.
- [ ] Confirm silhouette readability against both light and dark backgrounds.
- [ ] Check the sprite in Godot 4.8 at intended camera zoom and nearest-neighbor display.
- [ ] Tune the Godot pivot and collision shape independently from the art canvas.
- [ ] Review animation loops for baseline drift, pixel jitter, and inconsistent weapon placement.
- [ ] Obtain Game Director approval before mass-producing additional Kael animations or alternate equipment.

---

## 11. Canon and design boundaries

This document describes Kael's visual presentation. It does not establish new world lore, explain the origin of Resonance Without Origin, define new factions, or alter the confirmed story canon.

Where a detail is not established by the current project canon, this document treats it strictly as a visual design instruction or a proposal requiring later approval.
