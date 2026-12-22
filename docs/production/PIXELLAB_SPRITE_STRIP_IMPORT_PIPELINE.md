# PixelLab Sprite Strip Import Pipeline

**Status:** Implemented as a deterministic, manifest-driven importer. No final character art is included by this tool.

## Handoff contract

- Each animation is a separate horizontal PNG strip.
- Frame cells are equal-sized and ordered left-to-right.
- The manifest is authoritative for frame size, frame count, FPS, character ID, animation name and loop behavior.
- Character sprite strips must retain the agreed transparent RGBA PNG contract and their approved frame dimensions.
- Contact sheets are review material only; never place a contact sheet in a runtime asset path.
- Only entries with `status: "approved"` are imported. `planned` and `received` entries are intentionally ignored.

## Run

After Godot has imported the project textures, run from the project root:

```sh
godot --headless --path . --script res://tools/import_pixel_animations.gd
```

The importer groups approved animation strips by `character_id` and writes one `SpriteFrames` resource per character under `resources/art/characters/`. Each strip frame becomes an `AtlasTexture` region, preserving the original PNG and avoiding destructive slicing.

Examples of generated resource names:

- `resources/art/characters/kael_varyn.tres`
- `resources/art/characters/ch01.scout.tres`
- `resources/art/characters/ashen_husk.tres`

Assign the generated resource to the matching scene's `PixelCharacterVisual.sprite_frames` export. The importer does not edit scenes or gameplay scripts automatically.

## Safety and repeatability

- The importer validates approved-entry metadata, safe project-relative paths and actual imported texture dimensions before writing.
- Duplicate animation names for the same character are rejected.
- Existing generated resource paths are deterministic and will be regenerated from the manifest. Do not hand-edit generated `.tres` files.
- A character with no approved strips produces no resource.
- If no assets are approved, the command succeeds with an explicit no-op message; this is the expected current state while PixelLab art is pending.

## Validation boundary

CI runs the importer in headless mode after project import. With the current all-planned manifest this verifies script parsing and the safe no-op path, not successful texture slicing or visual quality. Once real approved strips are added, CI will also exercise resource generation and fail on missing or dimensionally incorrect approved textures.

The importer does not claim to generate artwork, approve art, set character pivots, or visually validate animation quality.
