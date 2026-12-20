# ELYNDRA — THE LAST ECLIPSE
# KAEL VARYN — ANIMATION VISUAL QA CHECKLIST

- **Status:** PRODUCTION CHECKLIST — pending first image-based review
- **Owner:** Game Director / Art Direction
- **Character:** Kael Varyn
- **Engine target:** Godot 4.8
- **Controlling visual brief:** `KAEL_VARYN_MODEL_SHEET_REVISION_B.md`
- **Related documents:**
  - `KAEL_VARYN_MODEL_SHEET_SPEC.md` (legacy brief; superseded where conflicting)
  - `WEAPON_PROFICIENCY_COMBAT_ANIMATION_SPEC.md`
  - `KAEL_ONE_HANDED_SWORD_ANIMATION_STORYBOARD.md` (adapt to sword-cane; no longer a plain short-sword lock)
  - `KAEL_PNG_RGBA_EXPORT_SPEC.md`
  - `KAEL_GODOT_ANIMATION_INTEGRATION_PLAN.md`

---

## 1. Current review status

The production artist has reported two JPEG contact sheets:
- Beginner: `kael_beginner_7_poses_1797793720624.jpg`
- Advanced: `kael_advanced_7_poses_1797793720918.jpg`

The contact sheets have not been supplied as image files to the Game Director for direct inspection. Their reported appearance and consistency are therefore **not independently verified**.

**Current decision:** The new visual direction (Option B) is APPROVED. The key-pose image gate is NOT passed. JPEG contact sheets are review references only; checkerboard or neutral presentation backgrounds are not evidence of sprite alpha and must not be imported as production sprites.

Do not mark the art as final, do not create mass in-between frames, and do not replace active game assets until the relevant gates are passed.

## 2. Approved identity checks — Revision B

- [ ] Kael remains recognizably the same character in every frame.
- [ ] Victorian Gothic trench coat is consistent.
- [ ] High upright collar remains a clear silhouette feature.
- [ ] Beige waistcoat remains consistent.
- [ ] Voluminous curly hair remains consistent.
- [ ] Face, body proportions, color palette, and remaining garment details match the subsequently approved visual reference.
- [ ] Sword-cane is the signature pilot weapon and remains the same design in Beginner and Advanced.
- [ ] No return to the superseded torn travel cloak / leather-underlayer / short-sword design unless separately approved.
- [ ] No unapproved insignia, symbols, armor, accessories, or redesigns appear.
- [ ] No supernatural glow or Resonance VFX appears in ordinary sword-cane actions.

The exact hair color, coat construction, full palette, footwear, and sword-cane mechanism remain OPEN until resolved by an actual visual reference. Do not invent details to make a checklist appear complete.

## 3. Canvas, anchor, and silhouette

- [ ] Body frame is 64×64 px for the initial pilot.
- [ ] Visible character height is approximately 50 px, subject to direct visual validation.
- [ ] Bottom-center foot anchor is consistent with baseline Y=60.
- [ ] Feet do not jump vertically between adjacent frames.
- [ ] Character does not drift horizontally because of inconsistent trimming.
- [ ] Head/body proportions remain stable.
- [ ] Trench-coat tails and high collar remain readable at native game scale.
- [ ] Sword-cane silhouette remains readable at native game scale.
- [ ] Sword-cane may extend outside the body canvas; it must not be shortened or distorted to fit.
- [ ] No important body or weapon pixels are clipped by the exported frame.

## 4. Sword-cane handling

- [ ] Correct hand visibly grips the intended handle / grip area.
- [ ] Grip does not slide between frames without an intentional hand adjustment.
- [ ] Cane body, handle, guard, and blade (where visible) remain geometrically coherent.
- [ ] Exposed / concealed blade state is consistent with the approved weapon design.
- [ ] Weapon does not teleport, flip unexpectedly, or pass through Kael's body.
- [ ] Sword-cane scale and construction look consistent between Beginner and Advanced.
- [ ] Contact pose communicates a clear attack path.
- [ ] Follow-through respects believable weapon inertia.
- [ ] Return-to-Guard ends in a usable defensive position.
- [ ] Whether the cane is also used as a walking aid is decided from the approved design reference, not guessed.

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
- [ ] Neither version changes body proportions, costume, hair identity, or weapon design.
- [ ] Differences are readable when both animations play at the same preview speed.

## 6. Pixel-art quality

- [ ] Hard pixel edges; no anti-aliasing.
- [ ] No blur, painterly texture, smooth gradients, or faux pixel filter.
- [ ] Pixel clusters are intentional and stable between frames.
- [ ] No stray pixels, color noise, or accidental outline breaks.
- [ ] Palette usage is controlled and consistent with the approved Revision B reference.
- [ ] Nearest-neighbor scaling preserves crisp edges.

## 7. Required review evidence

For each review submission, provide:
1. Original Beginner and Advanced contact sheets for visual comparison.
2. Sword-cane detail / turnaround image.
3. Individual frame files or sprite sheet after Gate A.
4. PNG RGBA originals, not JPEG substitutes.
5. Frame map with animation ID and frame order.
6. Canvas dimensions and anchor/baseline declaration.
7. Confirmation whether sword-cane is baked into the body or on a separate layer.
8. A preview at native size and a nearest-neighbor enlarged preview.
9. A short statement listing any frames that could not be generated exactly as specified.

A written claim that an image exists is not sufficient evidence for visual approval. A file name alone does not prove its format, dimensions, alpha channel, or contents.

## 8. Approval gates

| Gate | Evidence | Decision |
|---|---|---|
| A — Key poses | Actual Beginner and Advanced seven-pose images + sword-cane detail | Pending direct visual review |
| B — Sprite export | PNG RGBA files, frame map, anchor, transparency | Pending Gate A |
| C — Godot technical test | Isolated test scene, playback, pivot, filtering, weapon alignment and hitbox markers | Pending Gate B |
| D — Production template | Visual and technical review passed | Not approved |

**Stop rule:** If identity, weapon grip, baseline, clipping, or transparency fails, return to the art stage. Do not hide a structural defect with code offsets or post-processing.

---

## 9. Review decision record

| Date | Item | Decision |
|---|---|---|
| 2026-12-21 | Option B — Victorian Gothic trench coat, high collar, beige waistcoat, voluminous curly hair, sword-cane | APPROVED by project owner |
| 2026-12-21 | Previous Kael visual identity where conflicting | SUPERSEDED by Revision B |
| 2026-12-21 | Beginner / Advanced seven-pose count as described in artist report | Reported complete; visual content not verified |
| 2026-12-21 | JPEG contact sheets | Review-only; not approved as game assets |
| 2026-12-21 | Direct visual key-pose review | Pending actual image files |
| 2026-12-21 | Full animation production | Not yet authorized |

**Production rule:** Approval of a design direction is not the same as approval of the generated images or production sprite files.
