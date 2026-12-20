# ELYNDRA — THE LAST ECLIPSE
# KAEL VARYN — SWORD-CANE PILOT KEY-POSE STORYBOARD (REVISION B)

- **Status:** PRODUCTION BRIEF — visual key-pose review pending
- **Approved identity:** Victorian Gothic trench coat, high upright collar, beige waistcoat, voluminous curly hair, sword-cane
- **Controlling document:** `KAEL_VARYN_MODEL_SHEET_REVISION_B.md`
- **Engine target:** Godot 4.8
- **Purpose:** Review seven key poses for Beginner and Advanced sword-cane handling.
- **Boundary:** This document does not approve the reported JPEGs, PNG exports, final animation production, combat balance, or weapon lore.

---

## 1. Controlling design decision

The project owner approved Option B on 2026-12-21. This Revision B storyboard replaces the earlier plain one-handed short-sword pilot wherever the weapon or character appearance conflicts.

Kael must use the same Victorian Gothic trench coat, high collar, beige waistcoat, voluminous curly hair, and same sword-cane in both proficiency variants. The earlier torn travel cloak / leather-underlayer / short-sword design is superseded.

The exact colors, coat cut, hair color/length, face, body proportions, footwear, and sword-cane mechanism remain open until the actual visual references are inspected. Do not invent details.

## 2. Seven required key poses

Each proficiency sheet must contain exactly these seven poses in this order:

| # | Pose | Required visual purpose |
|---:|---|---|
| 1 | Idle / Ready | Establish Kael's new identity and natural sword-cane holding posture. |
| 2 | Attack Anticipation | Show the preparation before the attack; Beginner is more tense and broad, Advanced more compact. |
| 3 | Attack Initiation | Show the beginning of the attack path with believable body-weight transfer. |
| 4 | Sword Contact | Show the sword-cane blade/weapon at the intended contact line, consistent with the approved construction. |
| 5 | Follow-through | Show believable momentum; Beginner may over-commit modestly, Advanced controls the follow-through. |
| 6 | Return-to-Guard | Show the weapon returning to a usable defensive line. |
| 7 | Guard Pose | Establish a stable defensive pose that can be held or transitioned from. |

The artist must not replace any of these with a different action or omit one. If a pose cannot be generated, report that explicitly rather than silently substituting it.

## 3. Beginner vs Advanced direction

### Beginner
- Slightly tense shoulders and grip.
- More pronounced preparation before initiating the attack.
- Weight transfer is less economical but remains anatomically believable.
- Contact line is functional and readable.
- Follow-through shows modest over-commitment, not slapstick.
- Recovery includes a visible correction before guard is restored.

### Advanced
- Relaxed but alert posture.
- Compact preparation and coordinated body mechanics.
- Clear, deliberate contact line.
- Follow-through absorbs momentum instead of eliminating it.
- Return-to-guard is efficient but not instantaneous or supernatural.
- Remains physically vulnerable; no invulnerability pose or impossible range.

Both variants must share the same attack intent, comparable reach, costume, hair identity, body scale, camera angle, and sword-cane design. Proficiency changes handling, not character identity or weapon construction.

## 4. Sword-cane reference requirements

The artist must provide a separate detail / turnaround reference before Gate A can fully pass. It must make clear, without invented lore:

- Overall cane silhouette and proportions.
- Handle and grip area.
- Cane body and any visible seams or fittings.
- Blade appearance when exposed, if the concept includes an exposed blade state.
- How the hand grips the weapon in each pose.
- Whether the weapon is drawn, already exposed, or kept concealed during the seven-pose attack sequence.
- Whether the cane also functions as a walking aid in idle or locomotion. This is an open design decision until confirmed.

Do not invent a spring mechanism, hidden trigger, ornate mechanism, magical property, or lore explanation. The term “sword-cane” establishes the signature weapon concept, not its exact engineering.

## 5. Technical presentation constraints

Retain the existing pilot conventions provisionally:
- Body canvas: 64×64 px.
- Visible character height: approximately 50 px.
- Foot baseline: Y=60.
- Anchor: bottom-center of feet.
- Side view, facing right.
- Hard pixel edges; no blur or anti-aliasing.
- Neutral contact-sheet presentation background is acceptable.
- Contact sheet is for review only. Production frames must be individual PNG RGBA with true alpha.
- The sword-cane may extend beyond the body canvas. Do not shrink, crop, or distort it to fit.
- If the weapon uses a separate layer or larger canvas, document the grip anchor, pivot, dimensions, and alignment.

The reported JPEG contact sheets have not been visually inspected and are not evidence of production transparency or exact pixel dimensions.

## 6. Review evidence required

Submit:
1. Beginner seven-pose contact sheet.
2. Advanced seven-pose contact sheet.
3. Sword-cane detail / turnaround reference.
4. Actual source images at the best available quality.
5. A short note confirming the order of all seven poses.
6. Confirmation of any details that remain unresolved.

After Gate A only:
- Export individual PNG RGBA frames.
- Provide frame map and manifest.
- Declare body and weapon canvas sizes, anchors, weapon-layer approach, and blade state.
- Do not begin mass in-betweening until the Game Director approves the key poses.

## 7. Approval gates

| Gate | Requirement | State |
|---|---|---|
| A — Key poses | Direct visual review of both seven-pose sheets and sword-cane reference | Pending |
| B — Export | Individual PNG RGBA, alpha, dimensions, frame map, anchor | Pending Gate A |
| C — Engine | Isolated Godot 4.8 import and playback test | Pending Gate B |
| D — Production | Game Director authorizes full animation production | Not approved |

**Stop rule:** Approval of Option B locks the new design direction only. It does not pass the visual review of generated assets or authorize production use.
