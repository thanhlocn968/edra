# Kael Pixel Visual Integration

**Status:** Runtime adapter wiring implemented; visual assets remain unapproved / absent.

## Scope

Kael's `CharacterBody2D` controller remains the sole gameplay authority. The child `PixelCharacterVisual` is a presentation-only adapter and can be populated later with approved PixelLab `SpriteFrames`.

## Animation mapping

| Gameplay event/state | Presentation animation |
|---|---|
| No horizontal movement | `idle` |
| Horizontal movement | `walk` |
| Sword-cane basic attack | `cane_attack` |
| Primary skill / Heavy Strike | `heavy_strike` |
| Dodge | `dodge` |
| Holding Guard | `guard` loop |
| Receives damage | `hit` |
| Defeated | `defeat` terminal one-shot |

Facing is derived from the controller's horizontal facing direction. The existing controller continues to own movement, jump, collision, target selection, attack timing, damage, dodge cooldown/invulnerability, guard mitigation, equipment, inventory, quests and saves.

## State priority

The shared adapter enforces this order:

`idle/walk < guard < cane_attack/heavy_strike < dodge < hit < defeat`

The adapter remembers locomotion intent while a one-shot action is playing. Defeat is terminal: when its non-looping animation finishes, the final frame remains displayed and later locomotion updates cannot return the character to idle.

## Asset contract

Use the existing Chapter 01 manifest and Kael character ID. Animation names must match the mapping above; looping states (`idle`, `walk`, `guard`) must be configured to loop, while action clips should be one-shot. The approved Kael pixel frame contract remains 64×64 with the established ground pivot. No generated or approved PixelLab artwork is included by this change.

## Fallback and validation

If `SpriteFrames` or the required `idle` animation is missing, the existing greybox remains visible. This change does not affect combat calculations or game-state persistence. CI validates scene import, the shared visual adapter, and the terminal defeat-state regression. Windows CI export verifies packaging only; it is not a real-device runtime playtest.
