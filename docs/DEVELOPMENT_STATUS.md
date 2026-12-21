# ELYNDRA — Development Status

## Milestone 1 — Project foundation
- [x] Godot 4.8 project configuration and startup scene.
- [x] Initial Kael greybox scene and camera.
- [x] Versioned in-memory GameState and first JSON save service.
- [ ] Runtime validation in Godot 4.8 on Windows.
- [ ] Save replacement and backup recovery tests on Windows.

## Milestone 2 — Core auto-combat prototype
- [x] Separate mutable CombatantState from deterministic CombatRules.
- [x] Enemy prototype with health, defense, pursuit and defeat handling.
- [x] Kael scans for the nearest enemy, approaches and attacks automatically.
- [x] Manual left/right movement remains available for testing.
- [ ] Verify scripts parse and scenes import in Godot 4.8.
- [ ] Verify combat, collision and target reacquisition in a Windows run.

## Current limitations
- All character visuals are temporary geometric greyboxes.
- No enemy attack, player damage, skills, drops, XP or progression yet.
- Combat math is deterministic but not yet connected to offline simulation.
- No claim of successful runtime testing until validated in Godot.

## Follow-up correction branch
- [x] Add jump handling using the default `ui_accept` action.
- [x] Align architecture notes with the approved Freeze World rule (no simulation while closed).
- [ ] Validate jump and movement in Godot 4.8 on Windows.
