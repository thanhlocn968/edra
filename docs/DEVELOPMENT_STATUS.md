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
- [ ] Verify scripts parse and scenes import in Godot 4.8.
- [ ] Verify movement, jump, collisions, damage exchange and target reacquisition in a Windows run.
- [x] Add a headless test harness for deterministic damage, defense mitigation, zero/negative power, health bounds and defeated-state damage rejection.
- [ ] Execute the headless test harness in Godot 4.8.

## Current limitations
- All character visuals are temporary geometric greyboxes.
- Game-over/retry and HUD are greybox UI; visual polish and runtime verification remain pending.
- Only one prototype active skill exists; a full skill tree, resource costs, full hit/attack animations, loot, XP, leveling, inventory and boss systems are not implemented.
- SaveManager is not integrated into the live gameplay loop.
- The game follows Freeze World: no world simulation advances while the application is closed.
- No claim of successful runtime testing until validated in Godot 4.8 on Windows.

## Next implementation priorities
1. Add a focused skill resource/cooldown test and input remapping support.
2. Add focused tests for combat state transitions and player defeat/retry behavior.
3. Integrate save/load only after the runtime state model is stable.
4. Begin the Chapter 1 vertical slice after the core loop is validated.
