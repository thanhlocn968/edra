# Pixel Character Visual Adapter

**Status:** Implemented as an optional runtime adapter; real sprite playback is pending approved PixelLab strips.

## Purpose

`PixelCharacterVisual` is a presentation-only child of a character body. It does not own movement, collision, attack timing, damage, invulnerability, cooldowns, or quest events. The parent `CharacterBody2D` remains authoritative.

## Current integration

- Kael's scene includes `PixelCharacterVisual`.
- The adapter accepts an optional `SpriteFrames` resource through its Inspector export.
- Expected animation names: `idle`, `walk`, `cane_attack`, `heavy_strike`, `dodge`, `guard`, `hit`, `defeat`.
- The sprite origin is the ground contact point. The default frame offset is `(-32, -60)` for the approved 64×64 / (32,60) pivot.
- Horizontal facing is applied to the visual sprite only.
- Nearest-neighbour texture filtering is set on the animated sprite.

## Safe fallback

The adapter does not create or invent artwork. If no `SpriteFrames` resource is assigned, or if it does not contain an `idle` animation, it reports no usable visual. Kael's existing greybox body remains drawn. Once a usable idle animation exists, the sprite is shown and the duplicate greybox body silhouette is suppressed; the health bar remains drawn.

A missing optional action animation does not break gameplay; the adapter retains the current available visual state.

## State priority

`defeat > hit > dodge > cane_attack / heavy_strike > guard > walk > idle`.

Action animations are one-shots and return to the latest locomotion state when playback finishes. Idle, walk and guard are loop states. This priority affects presentation only and never changes combat outcomes.

## Asset handoff requirements

PixelLab strips remain separate files per manifest entry. They must be assembled into a `SpriteFrames` resource only after image validation and human approval. Do not mark manifest entries approved based on this adapter or on placeholder resources. No PixelLab artwork is included in this change.
