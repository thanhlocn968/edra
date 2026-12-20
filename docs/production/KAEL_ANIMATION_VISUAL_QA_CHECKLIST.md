# ELYNDRA — THE LAST ECLIPSE
# KAEL VARYN — ANIMATION VISUAL QA CHECKLIST

- **Status:** PRODUCTION CHECKLIST — pending first image-based review
- **Owner:** Game Director / Art Direction
- **Character:** Kael Varyn
- **Engine target:** Godot 4.8
- **Related documents:**
  - `KAEL_VARYN_MODEL_SHEET_SPEC.md`
  - `WEAPON_PROFICIENCY_COMBAT_ANIMATION_SPEC.md`
  - `KAEL_ONE_HANDED_SWORD_ANIMATION_STORYBOARD.md`
  - `KAEL_PNG_RGBA_EXPORT_SPEC.md`
  - `KAEL_GODOT_ANIMATION_INTEGRATION_PLAN.md`

---

## 1. Current review status

The production artist has reported two JPEG contact sheets:
- Beginner: `kael_beginner_key_poses_1797792962593.jpg`
- Advanced: `kael_advanced_key_poses_1797792963656.jpg`

The contact sheets have not yet been supplied as image files to the Game Director for direct inspection. Their reported appearance and consistency are therefore **not independently verified**.

**Current decision:** The direction is accepted provisionally for continued preparation. The key-pose gate is NOT passed. JPEG checkerboard imagery is not valid transparency evidence and must not be imported as production sprites.

Do not mark the art as final, do not create mass in-between frames, and do not replace active game assets until the relevant gates are passed.

## 2. Identity and consistency checks

- [ ] Kael remains recognizably the same character in every frame.
- [ ] Shoulder-length messy charcoal/black hair remains consistent.
- [ ] Gaunt facial silhouette and proportions do not drift.
- [ ] Worn dark cloak retains its characteristic torn silhouette.
- [ ] Desaturated brown leather underlayer and dark trousers remain consistent.
- [ ] Wrapped ankles and worn boots retain their design.
- [ ] Palette remains within the approved Gothic dark-fantasy range.
- [ ] No unapproved armor, accessories, symbols, or redesigns appear.
- [ ] No supernatural glow or Resonance VFX appears in ordinary sword actions.
- [ ] Beginner and Advanced use the same Kael identity, costume, sword design, scale, and camera angle.

## 3. Canvas, anchor, and silhouette

- [ ] Body frame is 64×64 px.
- [ ] Visible character height is approximately 50 px, consistent with the Model Sheet.
- [ ] Bottom-center foot anchor is consistent with baseline Y=60.
- [ ] Feet do not jump vertically between adjacent frames.
- [ ] Character does not drift horizontally because of inconsistent trimming.
- [ ] Head/body proportions remain stable.
- [ ] Sword silhouette remains readable at native game scale.
- [ ] Sword may extend outside the body canvas; it must not be shrunk unnaturally to fit.
- [ ] No important body or weapon pixels are clipped by the exported frame.

## 4. Weapon handling

- [ ] Correct hand visibly grips the sword hilt.
- [ ] Grip does not slide along the handle between frames without an intentional hand adjustment.
- [ ] Blade direction and guard orientation remain coherent.
- [ ] Sword does not teleport, flip unexpectedly, or pass through Kael's body.
- [ ] Sword length and weight look consistent between Beginner and Advanced.
- [ ] Contact pose communicates a clear attack path.
- [ ] Follow-through respects believable weapon inertia.
- [ ] Return-to-guard ends in a usable defensive position.

## 5. Proficiency readability

### Beginner
- [ ] Slight shoulder / grip tension is visible without becoming comic.
- [ ] Anticipation is more pronounced than Advanced.
- [ ] Weight transfer is less efficient but still anatomically plausible.
- [ ] Follow-through shows a modest over-commitment.
- [ ] Recovery includes a visible rebalance before guard is restored.

### Advanced
- [ ] Shoulders and grip appear more relaxed.
- [ ] Anticipation is compact and economical.
- [ ] Hips, torso, feet, and weapon arm act in coordination.
- [ ] Contact path is controlled and deliberate.
- [ ] Follow-through absorbs momentum rather than eliminating physics.
- [ ] Return to guard is efficient without looking instantaneous or supernatural.

### Direct comparison
- [ ] Both versions communicate the same attack intent.
- [ ] Contact reach remains comparable; Advanced does not gain arbitrary range.
- [ ] Advanced looks more efficient, not invulnerable.
- [ ] Neither version changes body proportions or becomes a different character.
- [ ] Differences are readable when both animations play at the same preview speed.

## 6. Pixel-art quality

- [ ] Hard pixel edges; no anti-aliasing.
- [ ] No blur, painterly texture, smooth gradients, or faux pixel filter.
- [ ] Pixel clusters are intentional and stable between frames.
- [ ] No stray pixels, color noise, or accidental outline breaks.
- [ ] Palette usage is controlled.
- [ ] Nearest-neighbor scaling preserves crisp edges.

## 7. Required review evidence

For each review submission, provide:
1. Original contact sheet for visual comparison.
2. Individual frame files or sprite sheet.
3. PNG RGBA originals, not JPEG substitutes.
4. Frame map with animation ID and frame order.
5. Canvas dimensions and anchor/baseline declaration.
6. Confirmation whether weapon is baked into the body or on a separate layer.
7. A preview at native size and a nearest-neighbor enlarged preview.
8. A short statement listing any frames that could not be generated exactly as specified.

A written claim that an image exists is not sufficient evidence for visual approval. A file name alone does not prove its format, dimensions, alpha channel, or contents.

## 8. Approval gates

| Gate | Evidence | Decision |
|---|---|---|
| A — Key poses | Actual Beginner and Advanced key-pose images | Pending direct visual review |
| B — Sprite export | PNG RGBA files, frame map, anchor, transparency | Pending Gate A |
| C — Godot technical test | Isolated test scene, playback, pivot, filtering, hitbox markers | Pending Gate B |
| D — Production template | Visual and technical review passed | Not approved |

**Stop rule:** If identity, grip, baseline, or transparency fails, return to the art stage. Do not hide a structural defect with code offsets or post-processing.

---

## 9. Review decision record

| Date | Item | Decision |
|---|---|---|
| 2026-12-21 | Beginner / Advanced concept as described in artist report | Provisionally accepted for preparation |
| 2026-12-21 | JPEG contact sheets | Not approved as game assets |
| 2026-12-21 | Direct visual key-pose review | Pending actual image files |
| 2026-12-21 | Full animation production | Not yet authorized |

**Production rule:** A key-pose report is not the same as a passed key-pose review.