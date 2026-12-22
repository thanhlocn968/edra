# ELYNDRA — Development Status

## Milestone 1 — Project foundation
- [x] Godot 4.8 project configuration and startup scene.
- [x] Initial Kael greybox scene and camera.
- [x] Versioned in-memory GameState and first JSON save service.
- [ ] Runtime validation in Godot 4.8 on Windows.
- [ ] Save replacement and backup recovery tests on Windows.

## Milestone 2 — Core combat loop and character build (greybox)
- [x] Separate mutable CombatantState from deterministic CombatRules.
- [x] Kael scans for the nearest living enemy, approaches and attacks automatically.
- [x] Manual left/right movement and jump remain available.
- [x] Kael has health, defense, a visible health bar and a defeated state.
- [x] Kael defeat pauses the world and displays a game-over overlay.
- [x] Retry reloads the current scene and restores the encounter.
- [x] Ashen Husk detects and pursues Kael.
- [x] Ashen Husk attacks at melee range on a cooldown.
- [x] Ashen Husk has health, a visible health bar and defeat handling.
- [x] Shared deterministic damage and defense calculations.
- [x] Add a persistent HUD for player and current enemy health.
- [x] Add brief damage flash feedback for non-lethal hits.
- [x] Add a reusable CombatSkillDefinition resource.
- [x] Add Heavy Strike: Q input, 2× base attack damage, +10 range and 5-second cooldown.
- [x] Display Heavy Strike readiness and cooldown in the HUD.
- [x] Add Shift dodge with a short movement burst, brief invulnerability and 1-second cooldown.
- [x] Add hold-C guard with 60% damage reduction and a minimum damage floor.
- [x] Display dodge and guard state in the HUD.
- [x] Add deterministic headless test cases for guard damage calculations.
- [x] Add deterministic tests for combat damage and guard calculations.
- [x] Add reusable CharacterStatBlock, EquipmentDefinition and EquipmentLoadout resources.
- [x] Add CharacterBuildRules to combine base statistics with one item per equipment slot.
- [x] Add Kael's starting Sword-Cane and Victorian Trench Coat as data resources.
- [x] Connect derived health, attack, defense, range and movement speed to Kael's combat controller.
- [x] Add runtime equip/unequip methods that replace an existing item in the same slot.
- [x] Preserve the current health percentage when maximum health changes from equipment.
- [x] Display derived attack, defense and range in the combat HUD.
- [x] Add headless test cases for derived stats, slot replacement, armor removal and health-ratio preservation.
- [x] Add InventoryState ownership ledger with stack quantities and stack limits.
- [x] Keep equipment ownership separate from equipped slots; equipped gear remains owned.
- [x] Seed Kael's starting equipped gear into owned inventory.
- [x] Require ownership before a player can equip an item.
- [x] Prevent removing currently equipped gear through the player inventory API.
- [x] Upgrade GameState save schema to v2 with inventory serialization.
- [x] Migrate schema v1 saves forward while preserving player level and experience.
- [x] Keep a valid v1 or v2 save as backup during a schema upgrade.
- [x] Add headless tests for inventory stacks, removal, serialization and save migration.
- [ ] Verify scripts parse and resources import in Godot 4.8.
- [ ] Verify equipment changes, combat stat effects and health preservation in a Windows run.
- [ ] Execute the expanded headless test harness in Godot 4.8.

## Current limitations
- All character visuals are temporary geometric greyboxes.
- Game-over/retry and HUD are greybox UI; visual polish and runtime verification remain pending.
- Only one prototype active skill exists.
- Dodge and guard currently have no stamina cost; tuning will follow the first runtime playtest.
- Equipment data and equip/unequip logic exist, but inventory UI, loot, crafting, durability, rarity, random affixes and save integration do not.
- XP, leveling, boss systems and final pixel art are not implemented.
- SaveManager is not integrated into the live gameplay loop; saved inventory is not yet restored into the live player loadout.
- The game follows Freeze World: no world simulation advances while the application is closed.
- No claim of successful runtime testing until validated in Godot 4.8 on Windows.

## Next implementation priorities
1. Validate Save/Load button interactions, pause behavior and backup recovery in Godot 4.8 Windows build.
2. Add item definitions, loot pickups and quest reward integration.
3. Add autosave checkpoints and persist player level/experience as progression is implemented.
4. Add XP/level progression as a separate tested milestone.


## Loot milestone (PR #23)
- Added data-driven ItemDefinition and ItemCatalog resources.
- Added Ashen Shard material definition with a 99-item stack limit.
- Ashen Husk drops 1–3 Ashen Shards at a configurable 75% default chance.
- World pickups grant inventory ownership on player contact; failed/full-stack collection does not consume the pickup.
- Added a dedicated headless loot test suite to Godot CI.
- Pending: verify CI result and test pickup visuals/physics in a Windows graphical build.

## Next implementation priorities
1. Add a quest reward service that grants items through the same inventory API.
2. Add item detail/tooltip UI and category filtering.
3. Add deterministic encounter reward tables and additional material definitions.
4. Add XP/level progression and persist it through the existing save schema.


## Quest reward and progression milestone (PR #24)
- Added QuestDefinition Resources and a QuestRewardService for one-time reward claims.
- Added the Ashen Wastes prototype quest reward: five Ashen Shards and 40 XP.
- Item capacity and item validity are checked before XP or claim state is committed; partial item grants are rolled back.
- Kael now tracks current XP progress, level, and claimed quest IDs. XP required for the next level is 100 multiplied by the current level.
- Save schema v4 persists claimed quest IDs and retains v1–v3 migration support.
- Added dedicated headless tests for reward grants, duplicate-claim rejection and save/restore persistence.
- Quest objective tracking, journal UI, NPC dialogue hand-in and branching quest logic remain future work; this PR supplies the tested reward foundation only.
