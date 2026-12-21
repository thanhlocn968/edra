# ELYNDRA Architecture

## Runtime and platform
- Godot 4.8 Standard, typed GDScript, 2D-first.
- Single-player and offline-first. No required account, server or network.
- MVP renderer: GL Compatibility for broad Windows support.

## Boundaries
- Main scene composes world objects only.
- KaelController owns player movement, target selection and attack timing.
- EnemyController owns enemy movement, health and defeat lifecycle.
- CombatRules contains deterministic, side-effect-light combat calculations.
- CombatantState contains mutable combat values; static balance definitions will later use Resources.
- GameState owns serializable session state.
- SaveManager owns persistence, validation, backup and recovery.
- EventBus, when introduced, carries notifications only and is not a service locator.

## Deterministic combat
CombatRules.calculate_damage(attack_power, defense) is a pure calculation. Live combat and future offline simulation must call the same rules rather than implementing separate damage formulas. Random outcomes, when introduced, must use an explicit seeded RNG passed into simulation.

## Save format
The first save format uses a schema version and JSON payload. Required fields must be validated before applying data. A previous valid save should be preserved as a backup. Atomic replacement differs by platform and requires Windows runtime tests.

## Planned systems
1. Data-driven skills and cooldowns.
2. Character progression, equipment and inventory.
3. Freeze World simulation while the game is open; no offline world progress.
4. Roguelite death and The Between recovery loop.
5. Biomes, story chapters, pixel-art production and polish.
