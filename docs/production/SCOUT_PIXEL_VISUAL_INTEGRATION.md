# Scout Pixel Visual Integration

**Status:** Optional presentation adapter wired. Approved PixelLab sprite strips have not yet been supplied.

## Runtime behavior

The Chapter 01 quest-giver scene (the current Scout prototype) owns a child `PixelCharacterVisual`. The `QuestGiver` Area2D remains authoritative for interaction range, NPC identity, quest catalog, dialogue data and conversation signaling.

When `NPCInteractionController` emits `conversation_started`, the Scout adapter:
- Faces the player horizontally.
- Requests the optional one-shot `greet` animation.
- Returns to the adapter's idle locomotion state when the one-shot animation finishes.

The adapter also recognizes `dialogue` as a looping NPC state for future authored conversation presentation. It is not currently forced by the dialogue UI, so no dialogue timing or pause behavior is changed.

## Asset contract

- Scout idle/walk/greet strips follow `data/art/chapter_01_asset_manifest.json`.
- Character frames remain 64×64 with the ground pivot at (32, 60).
- Runtime strips are separate from contact sheets.
- Missing or unapproved art must not hide the temporary greybox silhouette.
- The adapter must never modify Area2D interaction geometry or quest state.

## Validation boundary

Headless CI verifies scene loading, adapter presence and state priority metadata. It does not verify visual quality or playback with final PixelLab artwork. The Pilgrim remains a separately authored NPC and is not represented by this generic Scout quest-giver scene.
