# Ashen Husk Pixel Visual Integration

**Status:** Optional adapter wired; approved PixelLab sprite strips are still pending.

## Runtime mapping

The Ashen Husk scene now contains the shared `PixelCharacterVisual` child. Its parent `EnemyController` remains authoritative for pursuit, attack range, attack cooldown, damage, health, loot, quest events and removal.

| Runtime condition | Requested animation |
|---|---|
| Stationary / outside detection | `stalk` (falls back to `idle` if unavailable) |
| Moving toward player | `approach` (falls back to `idle` if unavailable) |
| Enemy attack resolves | `attack` |
| Enemy receives non-lethal damage | `hit` |
| Enemy defeated | Existing immediate defeat/removal flow; no delayed animation lifetime is introduced |

The adapter only plays an animation when the matching animation exists. Missing optional action strips never block gameplay. If no `idle` animation is assigned, the original greybox body remains visible. The health bar remains drawn above either visual.

## Coordinate and asset contract

Use the manifest's 64×64 horizontal strips and the shared ground-contact origin convention. Do not assign unreviewed images or mark any manifest entry approved merely because the adapter is wired. The current manifest remains the production source of truth for planned assets.

## Validation boundary

Headless CI verifies script parsing, scene loading, adapter presence and state-priority rules. It does not prove the final sprite composition, animation readability or runtime visual quality with real PixelLab artwork.
