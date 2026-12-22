# Chapter 01 Enemy and NPC Visual Integration

**Status:** Optional visual adapter wired to Ashen Husk and the Scout quest-giver prototype. Sprite strips remain planned and are not bundled.

## Ashen Husk

- Uses the shared `PixelCharacterVisual` child; the physics body and existing collision capsule remain unchanged.
- Locomotion mapping: `idle` outside detection, `approach` while pursuing, `stalk` when within attack range.
- Attack and damage reactions request `attack` and `hit`.
- The existing enemy defeat flow still records the quest event, rolls loot, and removes the enemy immediately. The `defeat` animation is not played because this prototype currently frees the enemy in the same death call; a future death-lifecycle change must explicitly preserve gameplay timing and loot idempotency before enabling it.
- Health bar remains visible. Greybox body remains when there is no approved idle animation.

## Scout quest-giver

- Uses the same adapter and optional SpriteFrames export.
- The existing `conversation_started` signal requests the configured `greet` animation and faces the player.
- Conversation, quest acceptance, reward and relationship logic remain unchanged.
- Greybox silhouette remains until an idle animation exists.

## Asset and runtime rules

- Ashen Husk strips use manifest names: `idle`, `stalk`, `approach`, `attack_windup`, `attack`, `hit`, `defeat`.
- Scout strips use: `idle`, `walk`, `greet`, `point`.
- The shared adapter supports these states but only plays a state when its corresponding animation exists in the assigned SpriteFrames.
- No art is generated or approved by this code change. Manifest entries remain `planned`.
