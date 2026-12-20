# ELYNDRA Architecture — Foundation

## Principles

- Godot 4.8 Standard, GDScript, 2D-first.
- Offline single-player; no required network service.
- Static definitions and mutable runtime state must remain separate.
- Gameplay rules should be deterministic and shared by live combat and later offline simulation.
- Save data is versioned and validated. Never treat a successful file write as proof that data is valid.

## Initial boundaries

- **Main scene** owns scene composition only.
- **Player controller** owns player input and movement only.
- **GameState** owns in-memory session state.
- **SaveManager** owns serialization, validation, backup and recovery.
- **EventBus** carries notifications; it is not a service locator.

## Dependency direction

`Main Scene -> Player Controller`

`UI / Gameplay systems -> explicit service interfaces`

`SaveManager <-> serializable state data`

Event notifications may flow outward through EventBus. Core services should not discover one another through EventBus.

## Save format

The first save format uses a schema version and JSON payload. The implementation must validate required fields before applying data and preserve a previous valid save as a backup. Atomic replacement behavior differs by platform and must be verified on Windows.

## Planned systems (not yet implemented)

Character progression, autonomous targeting, deterministic combat, skill configuration, equipment, inventory, roguelite death/recovery, and bounded offline simulation (default maximum 24 hours) are later milestones.
