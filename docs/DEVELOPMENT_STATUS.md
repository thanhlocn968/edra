# ELYNDRA — Development Status

## Milestone 1 — Project foundation
- [x] Godot 4.8 project configuration and startup scene.
- [x] Initial Kael greybox scene and camera.
- [x] Versioned in-memory GameState and first JSON save service.
- [ ] Runtime validation in Godot 4.8 on Windows.
- [ ] Save replacement and backup recovery tests on Windows.

## Milestone 2 — Core combat loop (greybox)
- [x] Separate mutable CombatantState from deterministic CombatRules.
- [x] Kael scans for the nearest living enemy, approaches and attacks automatically.
- [x] Manual left/right movement and jump remain available.
- [x] Kael has health, defense, a visible health bar and a defeated state.
- [x] Kael defeat pauses the world and displays a game-over overlay.
- [x] Retry reloads the current scene and restores the encounter.
- [x] Ashen Husk detects and pursues Kael.
- [x] Ashen Husk attacks at melee range on a cooldown.
- [x] Damage is reduced by the defender's defense through shared combat math.
- [x] Ashen Husk has health, a visible health bar and defeat handling.
- [x] Add a persistent HUD for player and current enemy health.
- [x] Add brief damage flash feedback for non-lethal hits.
- [x] Add a reusable CombatSkillDefinition resource.
- [x] Add Heavy Strike: Q input, 2× base attack damage, +10 range and 5-second cooldown.
- [x] Display Heavy Strike readiness and cooldown in the HUD.
- [x] Add Shift dodge with a short movement burst, brief invulnerability and 1-second cooldown.
- [x] Add hold-C guard with 60% damage reduction and a minimum damage floor.
- [x] Display dodge and guard state in the HUD.
- [x] Add deterministic headless test cases for guard damage calculations.
- [ ] Verify scripts parse and scenes import in Godot 4.8.
- [ ] Verify movement, jump, dodge timing, guard timing, collisions, damage exchange and target reacquisition in a Windows run.
- [x] Add a headless test harness for deterministic damage, defense mitigation, guard reduction, zero/negative power, health bounds and defeated-state damage rejection.
- [ ] Execute the headless test harness in Godot 4.8.

## Current limitations
- All character visuals are temporary geometric greyboxes.
- Game-over/retry and HUD are greybox UI; visual polish and runtime verification remain pending.
- Only one prototype active skill exists; stamina/resource costs, skill tree, full hit/attack animations, loot, XP, leveling, inventory and boss systems are not implemented.
- Dodge and guard currently have no stamina cost; tuning will follow the first runtime playtest.
- SaveManager is not integrated into the live gameplay loop.
- The game follows Freeze World: no world simulation advances while the application is closed.
- No claim of successful runtime testing until validated in Godot 4.8 on Windows.

## Next implementation priorities
1. Verify the complete defense/combat state transitions in Godot 4.8.
2. Add a focused test for player defeat/retry behavior and input remapping support.
3. Integrate save/load only after the runtime state model is stable.
4. Begin the Chapter 1 vertical slice after the core loop is validated.
