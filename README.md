# ELYNDRA — THE LAST ECLIPSE

A 2D side-scrolling Gothic dark-fantasy RPG built with Godot 4.8 Standard and GDScript.

## Current milestone

**Milestone 2 — Core combat, character build and inventory foundation (greybox prototype)**
- Godot 4.8 project configuration and main scene.
- Kael can move, jump, acquire the nearest enemy and attack automatically.
- Kael has health, defense and a defeat state; defeat pauses the encounter and offers a retry.
- Ashen Husk detects and pursues Kael, attacks at melee range, has health/defense and is removed when defeated.
- Character base statistics and equipment bonuses are defined as reusable Godot Resources.
- Kael's starting sword-cane and Victorian Trench Coat modify attack, range, maximum health and defense.
- Equipment slots are weapon, armor and accessory; one item per slot replaces the previous item.
- Recalculating equipment preserves Kael's current health percentage.
- InventoryState tracks item ownership and stack quantities independently of equipment slots.
- Equipped items remain owned; a new item must be owned before it can be equipped.
- The inventory ledger supports add/remove, stack limits, quantity queries and dictionary serialization.
- Save schema v2 stores inventory data and migrates v1 saves without discarding player level or experience.
- A persistent combat HUD displays health, attack, defense, range, Heavy Strike cooldown and defense state.
- Heavy Strike is a data-driven active skill resource, triggered with Q.
- Kael can dodge with Shift and hold C to guard.

## Run

1. Open Godot 4.8 Standard.
2. Import this repository by selecting the `project.godot` file.
3. Press **F5** to run the configured main scene.

Controls: **A/D** or **Left/Right** to move; **Space** to jump; **Q** to use Heavy Strike; **Shift** to dodge; hold **C** to guard.

## Project structure

- `scenes/` — Godot scenes.
- `scripts/core/` — application state and save services.
- `scripts/character/` — base stat resources and derived-stat calculation.
- `scripts/equipment/` — equipment definitions and loadout slots.
- `scripts/inventory/` — serializable ownership and stack state.
- `scripts/combat/` — deterministic combat rules and combat state.
- `scripts/player/` — player controller.
- `scripts/enemies/` — enemy behavior.
- `resources/` — reusable character, equipment and skill data.
- `docs/` — architecture and development notes.
- `tests/` — headless combat, character-build and inventory test harness.

## Automated checks

After Godot has imported the project, run this from the repository root:

```sh
godot --headless --path . --script res://tests/test_combat_rules.gd
```

The harness checks deterministic combat math, equipment-derived statistics, inventory stack limits, ownership quantities, removal safeguards, inventory serialization and save-schema v1-to-v2 migration. It has been added but not executed in this environment.

## Validation status and limitations

This remains a greybox prototype. Godot 4.8 parsing, resource import, the headless test harness and Windows runtime validation have **not** been performed in this environment.

The inventory is currently a data/model foundation without an inventory screen, item icons, categories UI, loot pickup, crafting, trading, quest rewards or equipment-save integration with the live gameplay loop. Those features will be developed in separate steps so the data model and migration behavior can be validated first.
