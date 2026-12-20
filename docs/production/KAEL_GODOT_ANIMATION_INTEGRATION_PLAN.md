# ELYNDRA — THE LAST ECLIPSE
# KAEL VARYN — GODOT 4.8 ANIMATION INTEGRATION PLAN

- **Status:** IMPLEMENTATION PLAN — not yet executed
- **Target:** Godot 4.8 Standard, GDScript
- **Scope:** Import and validate the sword-cane animation pilot (Revision B)
- **Controlling visual brief:** `KAEL_VARYN_MODEL_SHEET_REVISION_B.md`
- **Owners:** Godot AI / GitHub Copilot for implementation; Game Director for acceptance
- **Related:** Weapon Proficiency & Combat Animation Spec, PNG RGBA Export Spec, Animation Visual QA Checklist

---

## 1. Objective and safety boundary

Build an isolated Godot test that proves the art pipeline works before replacing the current player visuals or connecting animations to live combat.

This plan does not authorize:
- Replacing the active Kael scene or controller.
- Rewriting combat logic.
- Changing save data or game architecture.
- Introducing final production art before the visual review gate passes.
- Treating estimated storyboard frame counts as approved gameplay timing.

All work must occur on a dedicated feature branch and in a test scene. Preserve existing scenes and scripts.

## 2. Inputs required before implementation

Do not begin the import test until the following exist:
1. Actual PNG RGBA body frames or a sprite sheet.
2. Frame map with exact frame order and animation identifiers.
3. Confirmed canvas dimensions and anchor / baseline.
4. Approved sword-cane detail reference.
5. Weapon-layer decision: baked into body or separate.
6. If separate: weapon image, grip anchor, pivot, and alignment data.
7. Game Director approval of the relevant key poses.

If any input is missing, report the missing item rather than inventing it.

## 3. Recommended isolated project structure

The following paths are proposed and must be reconciled with the current repository structure before creation:

```text
scenes/
  tests/
    animation/
      kael_swordcane_pilot_test.tscn

scripts/
  tests/
    animation/
      kael_swordcane_pilot_test.gd

assets/
  art/
    characters/
      kael/
        sword_cane_pilot/
    weapons/
      sword_cane/
        pilot/
```

Do not move or rename existing assets as part of this pilot.

## 4. Import and playback stages

### Stage A — Asset inspection
- Inspect the real PNG files and manifest.
- Verify RGBA, alpha, dimensions, naming, frame order, and baseline.
- Reject any checkerboard or matte background.
- Record source asset paths and checksums in the test notes if useful.
- Confirm that the sprite matches the approved Revision B identity and sword-cane detail reference.

### Stage B — Isolated visual scene
- Create a dedicated test scene with a neutral background and floor reference.
- Place Kael at a fixed origin.
- Align the feet to the declared Y=60 baseline.
- Add a visible baseline / pivot guide in the test scene only.
- Use nearest-neighbor texture filtering.
- Display Beginner and Advanced previews at the same scale and playback speed for direct comparison.
- Keep all debug guides out of production scenes.

### Stage C — Animation playback
Create playback entries only for animations that have actually been supplied:
- Beginner idle, attack light 01, recovery, guard.
- Advanced idle, attack light 01, recovery, guard.
- Shared dodge and hurt, if supplied.
- Walk only if the corresponding approved frames are supplied.

Do not create empty placeholder animations that imply missing assets are complete.

### Stage D — Sword-cane alignment
If the sword-cane is a separate layer:
- Define one stable grip anchor and weapon pivot.
- Attach the cane/weapon to the correct hand pivot.
- Verify no visible gap or hand penetration across every frame.
- Confirm cane/blade orientation, exposed/concealed state, and depth ordering against the approved weapon reference.
- Do not use per-frame code offsets to conceal inconsistent art pivots.

If the sword-cane is baked into body frames:
- Verify grip continuity in every frame.
- Ensure the cane and any exposed blade are not clipped by the sprite-sheet cell.
- Keep the body anchor stable.

### Stage E — Combat event markers
Only after visual playback is stable, add event markers for:
- Attack started.
- Hitbox enabled.
- Hitbox disabled.
- Recovery started.
- Attack finished.

The art contact pose is a visual reference, not automatic authorization to apply damage. Hitbox windows must be tuned against the actual combat update loop and enemy movement.

## 5. AnimationPlayer and code responsibilities

Godot AI / Copilot may choose AnimationPlayer, AnimatedSprite2D, or a small wrapper after inspecting the current project architecture. Do not introduce a second competing animation authority.

Implementation requirements:
- One clear owner for animation state changes.
- Deterministic transition rules.
- No animation callback that repeatedly applies damage every rendered frame unless explicitly guarded by attack-instance state.
- Hitbox enable/disable must be paired and safe if an animation is interrupted.
- Death, hit-stun, dodge, attack lock, and weapon swap restrictions must be respected by the existing combat state model.
- Animation playback must not silently change combat stats.
- Proficiency presentation and gameplay bonuses must remain separate concerns.
- Weapon swap must use the approved transition and remain blocked during defined locked action states.

Exact node names, script APIs, state enums, FPS, and transition timings are implementation details to be decided after inspecting the current project. Do not invent them in this document.

## 6. Required test cases

### Visual
- [ ] Idle loop has no foot jitter.
- [ ] Locomotion has believable foot contact and no sliding at intended speed, if supplied.
- [ ] Attack anticipation is readable.
- [ ] Contact pose is visible at native game scale.
- [ ] Follow-through and recovery are distinguishable.
- [ ] Guard ends in a stable pose.
- [ ] Beginner and Advanced differences remain clear at equal playback speed.
- [ ] Sword-cane remains attached to the hand.
- [ ] Cane/blade state and depth ordering remain consistent.
- [ ] No texture blur or transparency artifacts.
- [ ] Trench-coat tails and high collar do not flicker or change shape unintentionally.

### Runtime / state
- [ ] Attack starts only from a permitted state.
- [ ] Hitbox is enabled at the intended event.
- [ ] Hitbox is disabled on normal completion.
- [ ] Hitbox is also disabled if attack is interrupted.
- [ ] One attack instance cannot apply unintended repeated damage.
- [ ] Hit-stun and death cannot be overridden by ordinary idle / walk playback.
- [ ] Weapon swap is blocked during locked action states.
- [ ] Dodge and hurt playback do not detach or teleport the sword-cane.
- [ ] Returning to idle restores a valid stance and weapon alignment.

### Regression / safety
- [ ] Existing main scene remains unchanged.
- [ ] Existing player controller remains unchanged unless separately approved.
- [ ] Existing saves are not modified by the animation test.
- [ ] No new parser errors.
- [ ] No runtime errors in the test scene.
- [ ] No production asset is replaced by a placeholder.

## 7. Acceptance evidence

The implementation handoff must include:
1. Feature branch name and commit SHA.
2. List of files added or modified.
3. Godot version used for testing.
4. Test scene launch instructions.
5. Results for each test group above.
6. Screenshots or short capture of Beginner and Advanced at equal scale.
7. Any known limitations.
8. Explicit confirmation that production scenes and save data were not altered.

Do not report “tested” unless the project was actually opened and run in Godot 4.8.

## 8. Completion gates

| Gate | Requirement | State |
|---|---|---|
| Art Gate A | Key poses and sword-cane design visually approved | Pending actual images |
| Art Gate B | PNG RGBA export verified | Pending files |
| Engine Gate C | Isolated Godot import and playback passes | Not started |
| Integration Gate D | Combat event markers and state transitions pass | Not started |
| Production Gate E | Game Director authorizes production use | Not approved |

## 9. Next actionable task

**Current next task belongs to the art-production stage:** provide the actual Beginner and Advanced seven-pose contact sheets and a sword-cane detail reference for direct review. After Gate A, provide individual PNG RGBA frames and a manifest.

Until then, Godot AI / Copilot may review this plan and inspect the existing project architecture, but must not wire unverified art into the active player scene.

**Production rule:** Prove the new design, then prove the exported art, then prove the import, then integrate combat events. Never reverse that order.
