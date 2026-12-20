# ELYNDRA — THE LAST ECLIPSE
# KAEL VARYN — PNG RGBA EXPORT SPECIFICATION

- **Status:** REQUIRED HANDOFF STANDARD — subject to first Godot import validation
- **Target engine:** Godot 4.8
- **Controlling visual brief:** `KAEL_VARYN_MODEL_SHEET_REVISION_B.md`
- **Applies to:** Kael body animation, sword-cane layers, and future weapon-family pilots

---

## 1. Purpose

Define a predictable, lossless handoff from PixelLab / art-generation tools to the Godot project. This document prevents JPEG checkerboards, inconsistent frame trimming, alpha loss, and drifting character pivots from entering the production asset pipeline.

## 2. File format requirements

### Character frames
- Required format: PNG.
- Required color mode: RGBA (8 bits per channel is the preferred standard).
- Alpha: real transparency in the alpha channel.
- Background: fully transparent outside the sprite.
- No checkerboard pattern, white matte, black matte, or colored matte baked into the image.
- No JPEG as a source production frame.
- No palette-indexed or RGB-only export unless the art lead explicitly validates and converts it without loss of transparency.

### Contact sheets
- A contact sheet may be PNG or JPEG for review convenience.
- A contact sheet is a review reference only; it is not a substitute for individual frames or the production sprite sheet.
- A neutral presentation background is acceptable on a contact sheet.
- If transparency is shown on a contact sheet, the underlying individual exports must still contain actual alpha.

## 3. Canvas and anchor conventions

### Body canvas
- Standard body frame: 64×64 px for the initial pilot.
- Approximate visible body height: 50 px, pending direct visual confirmation against Revision B.
- Shared foot baseline: Y=60.
- Shared anchor: bottom-center of the feet.
- Facing direction for the pilot: right.
- Every frame in one animation set must use the same canvas dimensions and anchor convention.

The visible character may occupy less than the full canvas. Transparent padding is intentional and must not be trimmed away per frame.

### Sword-cane / weapon extension
- The sword-cane may extend beyond the 64×64 body canvas.
- Never distort the cane, handle, or blade length merely to fit the body canvas.
- If the sword-cane is a separate layer, document its canvas dimensions, grip anchor, pivot, and alignment relative to the body anchor.
- If the sword-cane is combined with the body, provide enough canvas space to avoid clipping and document the body anchor within that larger canvas.
- The sword-cane's exact construction and blade-exposure state are OPEN until the approved weapon detail reference is available. Do not invent a mechanism in the export manifest.

## 4. Export layout

Preferred delivery structure (proposed; align with the repository's existing asset conventions before committing files):

```text
assets/art/characters/kael/
  sword_cane_pilot/
    beginner/
      idle/
      attack_light_01/
      attack_recovery/
      guard/
    advanced/
      idle/
      attack_light_01/
      attack_recovery/
      guard/
    shared/
      dodge/
      hurt/

assets/art/weapons/sword_cane/pilot/
  sword_cane_preview.png
  sword_cane_detail.png
```

The art handoff may instead use sprite sheets, provided the frame map, frame dimensions, order, and anchor are explicit. Do not create a plain short-sword asset as a substitute for the approved sword-cane pilot.

## 5. Naming convention

Use lowercase snake_case and stable animation identifiers.

Examples:
- `kael_swordcane_beginner_idle_000.png`
- `kael_swordcane_beginner_attack_light_01_000.png`
- `kael_swordcane_advanced_attack_light_01_004.png`
- `kael_swordcane_shared_dodge_000.png`
- `kael_swordcane_shared_hurt_000.png`

Frame numbering starts at 000 and increments without gaps. Do not encode temporary timestamps or generation-session IDs into the canonical animation identifier. Preserve the original tool output separately if provenance requires it.

## 6. Required handoff manifest

Every delivery must include a manifest, for example:

| Field | Example |
|---|---|
| Character | Kael Varyn |
| Weapon family | Sword-cane pilot |
| Proficiency | Beginner / Advanced / Shared |
| Animation ID | swordcane_beginner_idle |
| File list | Exact PNG filenames |
| Frame count | Actual count |
| Frame dimensions | 64×64 px body frames, or documented larger canvas |
| Color mode | RGBA |
| Alpha | True alpha channel |
| Facing | Right |
| Foot baseline | Y=60 |
| Anchor | Bottom-center feet |
| Weapon layout | Baked-in / separate layer |
| Weapon grip anchor | Exact coordinate if separate |
| Blade state | Exposed / concealed / not applicable / not supplied |
| FPS | Proposed value, clearly labeled until approved |
| Loop | Yes / No |
| Notes | Known limitations |

Do not fill a field with an assumed value. Use “not supplied” where the art tool cannot report it.

## 7. Validation before handoff

Check every file:
- [ ] File opens as PNG.
- [ ] Image mode is RGBA.
- [ ] Alpha channel exists.
- [ ] Background pixels are transparent, not checkerboard-colored.
- [ ] Dimensions match the manifest.
- [ ] Frame count and order match the manifest.
- [ ] No per-frame trimming changes the anchor.
- [ ] No clipping of body, coat tails, cane, handle, or blade.
- [ ] No accidental resampling, blur, or anti-aliasing.
- [ ] No duplicate, missing, or corrupt frames.
- [ ] Weapon grip and blade state match the approved reference.

A file extension is not proof of its internal format. Validation must inspect the actual image metadata and alpha values.

## 8. Godot import expectations

- Use lossless PNG source files.
- Keep pixel-art filtering set to nearest-neighbor / nearest as appropriate to the project's Godot 4.8 settings.
- Do not resize source frames with linear filtering.
- Verify the imported texture retains transparency.
- Verify frame slicing does not shift the anchor.
- Keep source art separate from generated/imported cache files.
- Test assets in an isolated scene before replacing any existing player visuals.

Exact Godot import flags and project-wide texture settings must be confirmed against the actual project configuration during the integration test.

## 9. Rejection conditions

Reject and return the delivery if:
- JPEG is supplied as the only source.
- Checkerboard is baked into the sprite.
- Alpha channel is absent or opaque.
- Frame dimensions vary without an explicit layered-canvas specification.
- Baseline or anchor drifts.
- Sword-cane is clipped or grip alignment is inconsistent.
- Frame map is missing.
- The delivery claims a format or dimension that the actual file does not have.

**Production rule:** No sprite enters the production asset folder until its source format, alpha, dimensions, frame order, and anchor have been verified.
