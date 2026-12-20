# Narrative-Driven Pixel Art Asset Requirements

Version 0.1.0-foundation. Audience: Google AI Studio + PixelLab.

## Art direction
ELYNDRA is a 2D side-scrolling Gothic dark-fantasy RPG with pixel-art presentation. Production art must support readable silhouettes, coherent animation, and approved lore.

## Asset request template
- Asset ID and approved name.
- Type: character, enemy, NPC, weapon, tileset, prop, VFX, UI icon, portrait.
- Canon status and source document.
- Narrative and gameplay roles.
- Silhouette and distinguishing features.
- Palette and material notes.
- Required directions, poses, and animation states.
- Pixel dimensions, frame size, pivots, and import constraints confirmed with Godot settings.
- Transparent/opaque background requirement.
- Variants and equipment compatibility.
- File naming, export format, acceptance checklist, revision notes.

## Character/enemy requirements
- Silhouette recognizable at gameplay scale.
- Animation supports idle, locomotion, attack, hit, death, and role-specific states.
- Weapon/equipment changes preserve character identity and body proportions.
- VFX must not obscure attack tells or player readability.
- Sprite sheets use consistent frame dimensions and alignment.

## Environment requirements
- Tilesets tile cleanly and include collision/interaction notes.
- Foreground, gameplay plane, and background are distinguishable.
- Landmarks support navigation and environmental storytelling.
- Repeated props do not contradict location history.
- Each chapter has a palette/mood brief linked to the World Bible.

## Workflow
1. Narrative approves concept and ID.
2. AI Studio turns the brief into a generation task.
3. PixelLab generates sprites/animations.
4. Art is reviewed for silhouette, animation, palette, and lore accuracy.
5. Godot imports and tests art in the actual scene.
6. Lore-affecting changes return to narrative review.

Do not generate final faction insignia, Firstborn likenesses, or major character designs from unapproved placeholders.
