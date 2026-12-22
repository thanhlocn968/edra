# PixelLab Strip to Godot SpriteFrames Builder

**Status:** Implemented. The builder consumes only manifest animation entries with `status: approved`.

## Commands

Validate approved strips and build SpriteFrames in memory without writing resources:

```bash
godot --headless --path . --script res://tools/build_pixel_sprite_frames.gd -- --validate-only
```

Generate resources:

```bash
godot --headless --path . --script res://tools/build_pixel_sprite_frames.gd
```

## Rules

- Only entries with `kind: animation` and `status: approved` are consumed.
- PNG dimensions must equal `frame_width × frame_count` by `frame_height`.
- Each manifest animation becomes one SpriteFrames animation using its declared FPS and loop flag.
- Frames are extracted left-to-right using AtlasTexture regions; source strips are not modified.
- Resources are grouped by `character_id` and saved under `res://resources/characters/animated/`.
- Contact sheets and planned assets are never imported into runtime animation resources.
- If there are no approved animation strips, the builder exits successfully and creates no output files.

## Current project state

All Chapter 01 manifest entries are still `planned`; therefore the builder currently reports that there are no approved strips and does not generate empty or placeholder resources. Approval still requires image validation, human review at native scale and an in-engine preview.
