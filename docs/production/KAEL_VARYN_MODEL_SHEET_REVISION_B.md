# ELYNDRA — THE LAST ECLIPSE
# KAEL VARYN — APPROVED VISUAL DESIGN REVISION B

- **Decision status:** APPROVED BY GAME DIRECTOR
- **Approval date:** 2026-12-21
- **Supersedes:** The earlier Kael Varyn Model Sheet visual identity description wherever it conflicts with this revision.
- **Does not supersede:** World canon, character history, gameplay rules, weapon proficiency principles, pixel-art technical requirements, or Godot integration safety rules.
- **Target:** Godot 4.8; 2D side-scrolling Gothic dark-fantasy pixel art.

---

## 1. Formal decision

The project owner has explicitly selected **Option B — Victorian Gothic Trench Coat and sword-cane** as Kael Varyn's new primary visual identity.

This is a deliberate redesign, not an alternate costume, temporary disguise, weapon skin, or proficiency-tier transformation. It applies consistently to Kael across the game unless a later explicit design decision changes it.

The earlier shoulder-length messy charcoal hair, torn travel cloak, leather-underlayer and short-sword visual brief is no longer the controlling appearance specification where it conflicts with this revision. Retain any non-conflicting production constraints from the earlier documents.

## 2. Newly approved identity features

The following elements are confirmed from the approved decision and the submitted artist report:

1. **Outer garment:** Victorian Gothic trench coat.
2. **Collar:** high, upright collar.
3. **Inner garment:** beige waistcoat.
4. **Hair:** voluminous, curly hair.
5. **Signature weapon:** sword-cane.

These five features form the new recognizable silhouette and must remain consistent across Beginner and Advanced proficiency variants, ordinary combat, idle, locomotion, hurt, and story presentation.

The submitted report describes the same five features in both Beginner and Advanced contact sheets. This consistency is reported, but has not been visually verified because the actual images have not been supplied for direct inspection.

## 3. Design details still OPEN

Do not invent or silently lock the following details. The art director must resolve them using actual visual references:

- Exact hair length, curl pattern, hairline, and color ramp.
- Exact trench-coat length, cut, lapels, seams, buttons, tails, lining, and wear.
- Exact beige waistcoat shape, shirt, trousers, gloves, and footwear.
- Face shape, age impression, skin palette, expression, and body proportions.
- Full personal color palette and outline/shadow ramps.
- Sword-cane construction: handle, pommel, guard, blade length, sheath/scabbard behavior, and how the blade is exposed or concealed.
- Whether the cane body and blade are one combined sprite, separate layers, or state-dependent assets.
- Grip anchor, hand placement, weapon pivot, and weapon depth ordering.
- Whether the cane is used as a walking aid in idle/locomotion or only as a weapon. This must be decided from the intended character concept, not assumed.
- Any story-specific reason for the sword-cane. No lore explanation is authorized by this visual approval.

## 4. Continuity and proficiency rules

- Beginner and Advanced are the same Kael, wearing the same approved outfit and using the same sword-cane design.
- Proficiency changes posture, grip confidence, preparation, weight transfer, weapon control, follow-through, and recovery.
- Proficiency does not change Kael's anatomy, costume, hair, weapon identity, or apparent supernatural power.
- Advanced must remain physically believable; no teleporting, invulnerability, or impossible instant recovery.
- No Resonance glow, runes, or supernatural effects in ordinary sword-cane actions unless separately specified and approved.
- Do not reintroduce the previous short sword as the pilot weapon. The sword-cane is now the required pilot weapon.

## 5. Technical constraints retained provisionally

The following previously established pipeline conventions remain in force unless a later technical test demonstrates a necessary revision:

- 64×64 px body canvas for the initial character-frame pilot.
- Approximately 50 px visible body height.
- Foot baseline Y=60 and bottom-center foot anchor.
- Side view facing right for the initial gameplay reference.
- Hard pixel edges and nearest-neighbor presentation.
- Production sprites must be PNG RGBA with real alpha transparency.
- A weapon may extend beyond the body canvas. Do not distort or crop the sword-cane to force it into 64×64.
- If the sword-cane requires a larger combined canvas or separate weapon layer, document its dimensions and anchor explicitly. Do not silently change the body scale or foot anchor.

These are production conventions, not proof that the reported contact sheets meet them.

## 6. Current review status

| Item | Status |
|---|---|
| Option B visual direction | APPROVED |
| Five identity features listed in Section 2 | APPROVED |
| Actual contact-sheet visual review | PENDING |
| Exact costume and palette details | OPEN |
| Sword-cane construction and grip | OPEN |
| PNG RGBA individual frames | NOT VERIFIED |
| Godot 4.8 import test | NOT STARTED |
| Full animation production | NOT AUTHORIZED |

The artist's report names two JPEG contact sheets. They are review artifacts only and have not been independently inspected. A written report or filename does not prove image content, dimensions, alpha, or technical compliance.

## 7. Required next art submission

Before full animation production:

1. Supply the actual Beginner and Advanced seven-pose contact sheets for direct visual review.
2. Confirm that both sheets depict the same new Kael identity and same sword-cane construction.
3. Provide a dedicated sword-cane turnaround/detail view showing the handle, cane body, blade state, grip, and scale.
4. Resolve the OPEN details in Section 3 or explicitly mark them as intentionally undecided for the pilot.
5. After Gate A approval, export individual PNG RGBA frames and a manifest.
6. Only after Gate B, begin the isolated Godot 4.8 import test.

Do not mass-produce in-between frames, other weapon families, or final production sprites before these gates pass.

---

## 8. Decision record

| Date | Decision | Result |
|---|---|---|
| 2026-12-21 | Project owner selected Option B — Victorian Gothic Trench Coat and sword-cane | APPROVED |
| 2026-12-21 | Previous Kael visual identity where conflicting | SUPERSEDED |
| 2026-12-21 | Direct inspection of Beginner/Advanced contact sheets | PENDING |
| 2026-12-21 | PNG RGBA and Godot validation | PENDING |

**Controlling rule:** This revision controls Kael's visual identity. It does not authorize production use of uninspected images or unverified sprite files.
