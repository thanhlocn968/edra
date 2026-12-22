# Chapter 01 Pilgrim Pixel Visual Integration

**Status:** Dedicated scene and presentation hooks implemented. PixelLab strips remain planned; no artwork is claimed as generated or approved.

## Identity and scene

- Stable NPC ID: `ch01.pilgrim`
- Dedicated scene: `scenes/world/pilgrim.tscn`
- Script: `scripts/world/pilgrim.gd`
- Shared base: `QuestGiver` interaction, dialogue, quest catalog and save-compatible systems.
- Shared visual child: `PixelCharacterVisual`

The Chapter 01 proposal preview now instantiates this dedicated Pilgrim scene rather than reusing the Scout prototype scene. The Scout continues to use `quest_giver.tscn`.

## Presentation mapping

| Story moment | Visual state | Behavior |
|---|---|---|
| Default | idle | Shared adapter fallback |
| Conversation | dialogue | Looping conversation posture after action |
| Examining inscription | examine | One-shot action requested on conversation start |
| Presenting recovered record | present_record | Explicit presentation hook for a future story beat |

`present_record_to(player)` is presentation-only. It does not grant the Echo Fragment, reveal story facts, accept/complete quests, or alter relationship values. A narrative event must explicitly call it when that beat is authored.

## Art contract

Manifest entries already define the Pilgrim's idle, walk, examine, present_record and dialogue strips at 64×64 per frame. The shared importer will generate the character SpriteFrames resource only after those strips are received and marked approved. Assign that resource to the Pilgrim scene's `PixelCharacterVisual.sprite_frames` field when it exists.

Until then, the original greybox silhouette remains visible and gameplay interaction is unchanged.

## Validation

Godot CI checks:
- Dedicated Pilgrim scene loads and exposes stable NPC ID `ch01.pilgrim`.
- Shared visual adapter is present.
- Dialogue loop intent is accepted even without artwork.
- Examine and present-record states have action priorities above locomotion.
- Existing Scout, Kael and Ashen Husk visual adapter checks remain intact.

This integration does not promote proposed Chapter 01 dialogue or lore to locked canon.
