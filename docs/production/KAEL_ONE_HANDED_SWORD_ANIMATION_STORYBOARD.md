> **SUPERSEDED FOR CURRENT PRODUCTION:** On 2026-12-21 the project owner approved Kael Visual Design Revision B (Victorian Gothic trench coat, high collar, beige waistcoat, voluminous curly hair, sword-cane). This earlier plain one-handed short-sword storyboard is retained as historical design work only. Use `KAEL_SWORD_CANE_PILOT_STORYBOARD_REVISION_B.md` and `KAEL_VARYN_MODEL_SHEET_REVISION_B.md` for the active pilot. Do not generate new short-sword assets from this legacy brief unless explicitly requested.

---

# ELYNDRA — THE LAST ECLIPSE
# KAEL VARYN — ONE-HANDED SWORD PILOT ANIMATION STORYBOARD

- **Document status:** PROPOSED — pilot storyboard for Game Director review
- **Project:** ELYNDRA — THE LAST ECLIPSE
- **Character:** Kael Varyn
- **Engine:** Godot 4.8
- **Art style:** 2D side-view Gothic pixel art
- **Primary reference:** `docs/production/KAEL_VARYN_MODEL_SHEET_SPEC.md`
- **System reference:** `docs/production/WEAPON_PROFICIENCY_COMBAT_ANIMATION_SPEC.md`
- **Purpose:** Define the first controlled animation test comparing Beginner and Advanced one-handed sword proficiency.
- **Scope boundary:** This is a storyboard and production brief. It does not contain final sprites, gameplay code, combat balance values, or approval to mass-produce assets.

---

## 1. Pilot objective

Produce a small, reviewable animation set that proves three things:

1. Kael's identity remains consistent across every frame and proficiency state.
2. Weapon proficiency is readable from stance, grip, balance, anticipation, attack path, and recovery — not merely from playback speed.
3. The animation can be imported into Godot 4.8 with stable feet, a consistent weapon pivot, readable silhouettes, and reliable hitbox timing.

The one-handed sword is a **pipeline test only**. It does not mean Kael is permanently a swordsman or that this weapon must be his canonical starting equipment.

## 2. Non-negotiable visual constraints

- Character frame: 64×64 px.
- Approximate visible character height: 50 px.
- Foot baseline: Y = 60; bottom-center of feet is the shared anchor.
- Side view, initially facing right.
- Transparent background; hard pixel edges; nearest-neighbor presentation.
- Keep the approved Kael: shoulder-length messy charcoal hair, gaunt face, worn dark cloak, desaturated brown leather, dark trousers, wrapped ankles, worn boots.
- Initial pilot weapon: practical, timeworn one-handed sword with restrained tarnished-iron finish and dark grip. Do not turn it into an ornate legendary weapon.
- Weapon pixels may extend beyond the 64×64 body frame. Do not shrink or distort the sword to force it inside the body canvas.
- Preserve the same character scale, outfit, palette, sword design, and foot anchor between Beginner and Advanced.
- No new insignia, lore symbols, glowing runes, or supernatural VFX in this mundane weapon test.
- Do not use blur, anti-aliasing, smooth gradients, painterly rendering, 3D lighting, or fake pixel filters.

## 3. What changes between proficiency states

| Feature | Beginner | Advanced |
|---|---|---|
| Ready stance | Slightly tense shoulders; grip a little too tight; weight not perfectly settled | Relaxed shoulders; efficient grip; balanced stance ready to move |
| Feet | Small corrective steps; weight transfer can look hesitant | Deliberate foot placement; stable base and controlled pivots |
| Anticipation | More visible preparation; sword may travel a little farther than necessary | Compact preparation; movement begins from coordinated hips, torso, and arm |
| Attack path | Functional but less direct; slight over-commitment | Clear, economical path; edge alignment and body rotation look intentional |
| Follow-through | More visible loss of balance; longer recovery pose | Controlled deceleration; returns to guard without unnecessary movement |
| Defense | Guard is understandable but rigid | Guard protects a deliberate angle; transitions smoothly into movement |
| Overall impression | Learning to control the weapon | Experienced, precise, still vulnerable |

**Do not** make Beginner clumsy to the point of slapstick, and do not make Advanced move like a weightless anime character. Both must obey believable anatomy and weapon weight.

## 4. Pilot animation list

### Required for the first visual comparison

| Clip ID | Purpose | Proposed frames | Loop |
|---|---|---:|---|
| `sword1h_beginner_idle` | Beginner ready / breathing | 4–6 | Yes |
| `sword1h_advanced_idle` | Advanced ready / breathing | 4–6 | Yes |
| `sword1h_beginner_walk` | Beginner grounded movement | 6–8 | Yes |
| `sword1h_advanced_walk` | Advanced efficient movement | 6–8 | Yes |
| `sword1h_beginner_attack_light_01` | One light horizontal cut | 6–8 | No |
| `sword1h_advanced_attack_light_01` | Same attack intent, mastered execution | 6–8 | No |
| `sword1h_beginner_attack_recovery` | Return from committed attack | 2–3 | No |
| `sword1h_advanced_attack_recovery` | Controlled return to guard | 2–3 | No |
| `sword1h_beginner_guard` | Basic defensive guard | 2–3 | Yes / hold |
| `sword1h_advanced_guard` | Efficient protective guard | 2–3 | Yes / hold |
| `sword1h_dodge` | Shared baseline dodge for pilot | 5–6 | No |
| `sword1h_hurt` | Shared baseline hit reaction | 3–4 | No |

### Deferred until the pilot passes review

- Run cycle.
- Second light attack / combo transition.
- Heavy attack.
- Clean parry and counter.
- Death.
- Weapon draw / sheathe / combat swap.
- Additional facing directions.

This keeps the first test small enough to review before the asset workload multiplies.

## 5. Key-pose storyboard — light horizontal attack

The following are **pose beats**, not a locked frame-by-frame pixel drawing. PixelLab / the art tool may add in-between frames while preserving the pose intent.

### 5.1 Beginner — light attack 01

| Beat | Proposed frame | Pose and body mechanics | Gameplay phase |
|---|---:|---|---|
| B0 — Ready | 0 | Slightly tense stance; sword held defensively but grip looks unfamiliar | Startup state |
| B1 — Anticipation | 1–2 | Shoulder and elbow draw back; torso rotates a little too far; weight shifts visibly to rear foot | Anticipation |
| B2 — Initiation | 3 | Front foot begins to plant; hips start turning; sword begins its horizontal path | Startup |
| B3 — Contact path | 4 | Sword crosses the target line; arm and torso are committed; keep blade silhouette readable | Active frame candidate |
| B4 — Follow-through | 5 | Sword continues past the ideal stopping point; torso is slightly over-rotated | Recovery |
| B5 — Rebalance | 6–7 | Small corrective foot / shoulder adjustment before returning to guard | Recovery |

### 5.2 Advanced — light attack 01

| Beat | Proposed frame | Pose and body mechanics | Gameplay phase |
|---|---:|---|---|
| A0 — Ready | 0 | Relaxed, stable guard; sword aligned for a short efficient path | Startup state |
| A1 — Anticipation | 1 | Compact hip and shoulder preparation; no exaggerated wind-up | Anticipation |
| A2 — Initiation | 2–3 | Coordinated foot pressure, hip rotation, and sword-arm movement | Startup |
| A3 — Contact path | 4 | Blade passes through a clean, controlled attack line; body remains balanced | Active frame candidate |
| A4 — Follow-through | 5 | Momentum is absorbed through stance and torso rather than an uncontrolled swing | Recovery |
| A5 — Return to guard | 6–7 | Sword returns to a useful defensive line with minimal extra movement | Recovery |

**Comparison requirement:** The two versions should have the same attack intent and comparable contact reach. Advanced is more efficient and controlled; it should not gain arbitrary extra range merely because the animation looks more polished.

## 6. Idle, walk, guard, dodge, and hurt direction

### Idle

- Beginner: restrained breathing, subtle shoulder tension, grip adjustment may be visible once in the loop.
- Advanced: quieter breathing, stable weapon angle, relaxed shoulders, minimal corrective movement.
- Do not animate the whole character up and down. Keep the foot baseline stable.

### Walk

- Beginner: slightly cautious steps and a more visible weapon stabilization motion.
- Advanced: more economical stride; sword and upper body remain controlled.
- Both must preserve consistent foot contact and avoid sliding.

### Guard

- Beginner: a basic guard that covers the front but leaves a visible sense of tension.
- Advanced: more compact and deliberate guard, with the blade aligned to a plausible defensive angle.
- A held guard may use a small loop, but avoid constant weapon wobble.

### Dodge

- For the first pilot, use one shared dodge animation to validate movement readability and anchor stability.
- Future weapon-aware dodge variants may be authored if heavy weapons or shield loadouts materially change body mechanics.
- Do not let the sword detach from the hand or pass through the body.

### Hurt

- A shared baseline hit reaction is acceptable for this pilot.
- The sword hand must react plausibly; do not let the weapon teleport or disappear.
- Larger stagger reactions can be added later for weapon weight and combat rules.

## 7. Timing and gameplay event markers

The frame counts above are art planning estimates. They are not yet approved engine timing or combat-balance values.

For Godot integration, annotate the attack clip with named phases:
- `attack_started`
- `hitbox_enable`
- `hitbox_disable`
- `attack_recovery_started`
- `attack_finished`

Use Godot AnimationPlayer method tracks, call methods, or another deterministic mechanism selected by the implementation team. The art export must identify which frame is the intended active contact pose, but actual hitbox duration and damage registration must be tuned in-game.

Do not assume one active frame is automatically sufficient. Test against target movement and the actual combat update loop.

## 8. Sprite organization and export proposal

Recommended logical separation:
- Kael body / clothing.
- Head / hair, only if separation is required for equipment or animation.
- Cloak layer, if layering does not create visible seams.
- Main-hand weapon layer with a stable hand pivot.
- Optional off-hand layer reserved for future equipment combinations.

For the pilot, a complete full-body sprite sheet is acceptable if layered assembly would reduce visual quality or delay the test. The art team should not force modularity at the expense of coherent pixel clusters.

Export requirements:
- PNG with true alpha transparency.
- No matte background.
- Consistent frame dimensions and ordering within each sheet.
- A written frame map and animation name list.
- State whether the weapon is included in the body frames or exported separately.
- If weapon is separate, provide its pivot / grip anchor coordinates.
- Do not trim individual frames in a way that changes the character origin.
- Provide a preview/contact sheet and the original separate PNG sheets.

Suggested asset paths (PROPOSED):
- `assets/art/characters/kael/sword_pilot/beginner/`
- `assets/art/characters/kael/sword_pilot/advanced/`
- `assets/art/weapons/sword_1h/pilot/`

These paths are proposals and should be aligned with the repository's actual asset folder conventions before import.

## 9. Art-tool production instructions

Generate only the pilot clips listed in Section 4. Do not generate all weapon families or all proficiency states in one request.

The art tool must:
1. Use the approved Kael Model Sheet as the character identity source.
2. Use the same reference design and palette for Beginner and Advanced.
3. Produce side-view frames facing right.
4. Preserve the 64×64 body frame, Y=60 foot baseline, and consistent pivot.
5. Keep weapon length and silhouette believable; allow a separate weapon canvas if necessary.
6. Show the proficiency differences described in Sections 3 and 5.
7. Export actual PNG RGBA files and state the exact filenames and dimensions.
8. Report unavailable features honestly; never claim generation or export if the tool did not actually perform it.

If the tool cannot reliably generate a coherent multi-frame sprite sheet, request individual key poses first, then create in-between frames only after the key poses are approved. Do not accept a contact sheet as the final individual sprite files.

## 10. Godot 4.8 import and review checklist

- [ ] PNG files open correctly and contain alpha transparency.
- [ ] Every body frame uses the same 64×64 canvas.
- [ ] Feet align to Y=60 and do not jitter.
- [ ] Kael's visible height and proportions remain consistent.
- [ ] Sword grip remains attached to the correct hand.
- [ ] Sword is not clipped by the body frame.
- [ ] Beginner and Advanced are visibly different but recognizably the same character.
- [ ] Attack anticipation, contact, follow-through, and recovery read clearly.
- [ ] No unintended duplicate damage during overlapping hitbox frames.
- [ ] No texture filtering blur; pixel edges remain crisp.
- [ ] Animation is readable at native game scale.
- [ ] Existing project scenes and scripts are not overwritten during the art test.

## 11. Approval gates

**Gate A — Key-pose review**
- Approve one Beginner and one Advanced idle pose.
- Approve the six-to-eight key beats for the light attack.
- Reject inconsistent anatomy, weapon grip, or character identity before in-betweening.

**Gate B — Sprite-sheet review**
- Inspect the exported PNGs, alpha, frame order, baseline, and consistency.
- Compare Beginner and Advanced side by side.

**Gate C — Godot technical test**
- Import into a test scene or isolated branch.
- Verify playback, pivot, hitbox markers, and pixel filtering.
- Do not replace the active player assets until the test is accepted.

**Gate D — Production approval**
- Only after all three gates pass may this pilot become the template for other weapon families.

## 12. Current decisions and open items

| Topic | Status |
|---|---|
| Kael can use multiple weapon families | CONFIRMED |
| Weapon handling visibly changes with proficiency | CONFIRMED |
| Combat weapon swapping uses a transition and locked-state restrictions | APPROVED |
| Proficiency combines visual mastery, modest passive growth, and selected active techniques | APPROVED |
| One-handed sword as first animation pipeline test | PROPOSED production sequence |
| 64×64 body frame and Y=60 baseline | Existing Kael Model Sheet convention |
| Exact frame counts / playback FPS | OPEN pending style test |
| Exact hitbox duration / damage / cancel windows | OPEN pending combat implementation |
| Final sword design and exact asset export layout | OPEN pending key-pose review |

---

**Production rule:** This storyboard is a controlled pilot. Do not mass-generate the full weapon roster until the Game Director approves the key poses and the pilot passes visual and technical QA.
