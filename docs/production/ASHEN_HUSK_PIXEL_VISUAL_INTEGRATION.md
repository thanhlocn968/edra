# Ashen Husk Pixel Visual Integration

**Status:** Optional adapter wired; approved PixelLab sprite strips are still pending.

## Runtime state mapping

The Ashen Husk controller remains authoritative for target detection, movement, attack range/cooldown, damage, health, loot, quest events and removal. The visual adapter is presentation-only.

| Runtime condition | Requested animation |
|---|---|
| Target outside detection / enemy stationary | `idle` |
| Target detected at long distance | `stalk` at 55% of configured move speed |
| Target detected at closer pursuit distance | `approach` at configured move speed |
| Attack preparation | `attack_windup` (3 frames at 8 FPS; 0.375 s) |
| Strike active phase | `attack` (damage resolves after the first attack frame, 1/12 s) |
| Enemy receives non-lethal damage | `hit` |
| Enemy defeated | `defeat` (5 frames at 8 FPS, plus a short terminal hold before removal) |

Stalk is selected when the target is beyond 2.5× attack range but still within detection range. Approach is selected between that threshold and the attack threshold. The controller stops moving at 85% of attack range and begins the wind-up. A target that leaves attack range before the active strike phase is not damaged.

## Gameplay / presentation separation

- The attack cooldown begins when wind-up starts, preventing repeated wind-ups.
- Missing wind-up or attack art does not skip the gameplay timing or prevent the strike.
- Damage is resolved by the controller, not by animation frames or imported art.
- Defeat consequences (signal, quest event, loot roll) happen once at the start of defeat.
- If the optional defeat animation exists and can start, collision is disabled and the enemy remains only for its presentation lifetime. The adapter holds the final defeat frame. If the animation is unavailable, removal remains immediate as before.
- Greybox fallback and health bar remain available when optional art is absent.

## Coordinate and asset contract

Use the manifest's 64×64 horizontal strips and shared ground-contact origin convention. Do not assign unreviewed images or mark any manifest entry approved merely because the adapter is wired. The manifest remains the production source of truth.

## Validation boundary

Headless CI verifies script parsing, scene loading, locomotion thresholds/speeds and the shared visual adapter contract. It does not prove animation readability or runtime visual quality with real PixelLab artwork.
