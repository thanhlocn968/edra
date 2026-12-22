# ELYNDRA — Chapter 01 Pixel Asset Pipeline

**Status:** Import contract and automated metadata checks are implemented. No generated art is included or approved by this change.

## Purpose

This pipeline turns PixelLab exports into predictable Godot-ready inputs. It catches incorrect canvas dimensions, non-RGBA exports, malformed horizontal animation strips, invalid tileset grids, duplicate identifiers and unsafe paths before assets are wired into scenes.

## Handoff folders

Place exports at the exact paths declared in `data/art/chapter_01_asset_manifest.json`:

- `assets/chapter_01/environment/` — terrain and modular environment atlases.
- `assets/chapter_01/characters/` — Scout and Pilgrim sprites/animation strips.
- `assets/chapter_01/enemies/` — Ashen Husk sprites/animation strips.
- `assets/chapter_01/props/` — inspectable world props.
- `assets/chapter_01/vfx/` — small, separate effect strips.

The manifest currently marks every entry `planned`. This is intentional: it records target specifications and does not pretend that PixelLab assets have already been generated.

## Status lifecycle

1. `planned`: specification only; file is not required.
2. `received`: PixelLab export has arrived; CI requires the file and validates its PNG metadata.
3. `approved`: art review passed; CI continues to validate the file before scene integration.

Do not set an asset to `approved` merely to bypass a missing-file check. Approval also requires a visual review at native scale, identity consistency across animation frames, palette compliance, readable silhouette and correct baseline/pivot.

## Technical contract

- PNG, 8-bit RGBA (color type 6) when `alpha_required` is true.
- Dimensions must exactly match the manifest.
- Tileset dimensions must be divisible by the declared logical grid size.
- Animation strips are horizontal and must equal `frame_width × frame_count` by `frame_height`.
- Keep NPC, enemy, prop, terrain and VFX assets separate.
- Do not smooth-upscale pixel art or bake UI/text into sprites.
- Preserve original PixelLab project/source exports outside runtime folders when available.

## Validation

The GitHub Actions Godot validation workflow runs the standard-library Python validator and its unit tests:

```bash
python -m unittest discover -s tests -p "test_pixel_assets.py" -v
python tools/validate_pixel_assets.py
```

The validator reads PNG IHDR metadata only. It does not inspect visual quality, individual frame consistency, palette usage, collision shape, pivots or actual in-engine appearance. Those remain human/art-direction review gates.
