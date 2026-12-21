# ELYNDRA — Repository Gap Audit
**Audit date:** 2026-12-21  
**Repository:** https://github.com/thanhlocn968/edra  
**Scope:** GitHub repository structure, Godot project configuration, prototype scenes/scripts, open PR topology.  
**Important:** This is a static repository inspection. No Godot runtime, Windows build, import, or gameplay test was executed during this audit.

## Executive summary

The repository contains a Godot 4.8 project foundation and an early auto-combat greybox on feature branches, but the default `main` branch does not yet contain those game files. The playable prototype is therefore not yet integrated into the default branch. No inspected evidence establishes that the project has passed Godot 4.8 runtime validation on Windows.

## Branch and PR state observed

- `main` points to the base repository state. Its `project.godot` names the project `edra`, uses Godot 4.8 Forward Plus, and does not declare `run/main_scene`.
- PR #2, `feature/project-foundation -> main`, is open and Draft.
- PR #3, `feature/core-auto-combat -> feature/project-foundation`, is open and Draft. It is intentionally stacked on PR #2; review and integration should respect this dependency.
- PR #9, the ELYNDRA master design documentation, is open and Draft.
- None of PR #2, #3, or #9 was merged at the time of inspection.

## Implemented prototype elements observed on feature branches

- Godot 4.8 project configuration with `res://scenes/main.tscn` as startup scene.
- A main greybox scene with a floor, background, Kael, and an Ashen Husk enemy.
- Kael's controller scans for the nearest enemy, approaches, and attacks automatically; keyboard left/right movement remains available.
- Ashen Husk has health, defense, pursuit behavior, and a defeat lifecycle.
- Combat damage calculation is separated into `CombatRules`.
- Initial `GameState` and JSON `SaveManager` classes exist.

## Gaps and risks

### P0 — Integrate the game foundation safely
The default `main` branch currently lacks the prototype's `scenes/` and `scripts/` folders and has no configured startup scene. The feature branches must be reviewed and integrated before treating `main` as the playable project.

### P1 — Fix the control/documentation mismatch
The README says A/D or Left/Right to move and Space to jump. In the inspected `feature/core-auto-combat` controller, movement reads `ui_left` and `ui_right`, but no jump input handling is present. The inspected `project.godot` does not define custom A/D mappings. Update the implementation and README together.

### P1 — Connect persistence to the game loop
`GameState` and `SaveManager` exist as classes, but the inspected project configuration does not register SaveManager as an autoload, and the inspected main scene/controller do not demonstrate save/load calls. The existence of the classes is not proof that gameplay progress is persisted.

### P1 — Reconcile the world-simulation rule
The approved game direction is **Freeze World**: simulation stops while the application is closed. The inspected architecture notes on the combat branch describe bounded offline simulation, including a default maximum of 24 hours. That is a design conflict and must be removed or explicitly superseded before implementation.

### P1 — Complete the combat loop
The prototype includes player auto-targeting/attacks and enemy pursuit. The inspected enemy controller does not attack or damage Kael. Skills, drops, XP/progression, equipment, and a full combat feedback loop are not present in the inspected milestone status.

### P1 — Validate in the actual engine
The branch's development status explicitly leaves Godot parsing/import, Windows gameplay, collision/target reacquisition, and save recovery checks incomplete. Do not mark the prototype as runnable or tested until those checks have been executed in Godot 4.8 on Windows.

### P2 — Replace greybox presentation
The inspected scenes use simple geometric drawing and primitive shapes. Final pixel-art sprites, animation states, combat effects, UI, and audio are not present in this prototype slice.

### P2 — Add automated tests
No project-level automated test suite was present in the inspected feature branch tree. Add tests for deterministic combat calculations, save schema validation, backup recovery, and key movement/combat rules.

## Recommended sequence

1. Review PR #2 as the foundation; run Godot 4.8 import and Windows startup checks before merging.
2. After #2 is integrated, review PR #3 against the updated base; fix jump/control mismatch and verify combat behavior before merging.
3. Correct the Freeze World documentation conflict before building any world simulation.
4. Wire SaveManager into the runtime and test primary-save/backup recovery on Windows.
5. Establish a Chapter 1 vertical slice: responsive Kael movement, one enemy with a complete attack/defeat loop, one interaction/dialogue, one quest objective, and one tested save/load path.
6. Only then expand progression, inventory, skills, factions, simulation, and additional regions in staged milestones.

## Audit boundary

This report records only what was visible in the inspected GitHub trees and file contents. It does not assert that uninspected local files do not exist, and it does not claim any runtime test has passed. No gameplay source files were modified by this audit.
