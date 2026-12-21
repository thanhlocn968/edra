# ELYNDRA — THE LAST ECLIPSE

A 2D side-scrolling Gothic dark-fantasy RPG built with Godot 4.8 Standard and GDScript.

## Current milestone

**Milestone 2 — Core combat loop and HUD (greybox prototype)**
- Godot 4.8 project configuration and main scene.
- Kael can move, jump, acquire the nearest enemy and attack automatically.
- Kael has health, defense and a defeat state; defeat pauses the encounter and offers a retry.
- Ashen Husk detects and pursues Kael, attacks at melee range, has health/defense and is removed when defeated.
- Combat damage uses the shared deterministic `CombatRules` helper.
- A persistent combat HUD displays Kael's and the current enemy's health, Heavy Strike cooldown and defense state.
- Heavy Strike is a data-driven active skill resource, triggered with Q.
- Kael can dodge with Shift, gaining a short invulnerability window and a 1-second cooldown.
- Holding C guards against incoming damage, reducing a hit by 60%; guarding does not yet consume a resource.
- Kael and Ashen Husk briefly flash when taking non-lethal damage.
- World simulation follows Freeze World: no simulation advances while the game is closed.

## Run

1. Open Godot 4.8 Standard.
2. Import this repository by selecting the `project.godot` file.
3. Press **F5** to run the configured main scene.

Controls: **A/D** or **Left/Right** to move; **Space** to jump; **Q** to use Heavy Strike when an enemy is within skill range; **Shift** to dodge; hold **C** to guard. Heavy Strike deals 2× base attack damage and has a 5-second cooldown. If no movement input is held and Kael is not guarding or dodging, he automatically approaches and attacks the nearest enemy.

## Project structure

- `scenes/` — Godot scenes.
- `scripts/core/` — application state and save services.
- `scripts/combat/` — deterministic combat rules and combat state.
- `scripts/player/` — player controller.
- `scripts/enemies/` — enemy behavior.
- `docs/` — architecture and development notes.
- `tests/` — headless combat-rule test harness.

## Automated combat math checks

After Godot has imported the project, run this from the repository root:

```sh
godot --headless --path . --script res://tests/test_combat_rules.gd
```

The current harness checks deterministic damage, defense mitigation, guard reduction and non-total guard mitigation, zero/negative attack power, health bounds, defeated-state damage rejection and the Heavy Strike resource values. It has been added but not executed in this environment.

## Validation status and limitations

This is still a greybox prototype. The source has been updated for the first complete player/enemy exchange, but Godot 4.8 parsing, physics behavior, collision tuning, dodge timing, guard input and Windows runtime validation have **not** yet been performed. Do not treat a GitHub commit as proof that the project runs.

Not implemented yet: additional skills, stamina/resource costs, full hit/attack animations, loot, XP, leveling, inventory, boss logic, final pixel art, and integrated save/load. The combat HUD and game-over/retry flow are greybox UI and still require Godot runtime validation.
