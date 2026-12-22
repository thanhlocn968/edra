# ELYNDRA — Development Status

## Milestone 1 — Project foundation
- [x] Godot 4.8 project configuration and startup scene.
- [x] Initial Kael greybox scene and camera.
- [x] Initial local JSON save service with temporary-file replacement and backup.
- [ ] Runtime validation in Godot 4.8 on Windows.
- [ ] Save replacement and backup recovery tests on Windows.

## Milestone 2 — Combat, character build and inventory foundation
- [x] Deterministic combat rules, player/enemy health and defeat states.
- [x] Manual movement, jump, autonomous target acquisition and attacks.
- [x] Combat HUD, damage feedback, game-over and retry greybox flow.
- [x] Data-driven Heavy Strike skill with cooldown.
- [x] Shift dodge with a brief invulnerability window.
- [x] Hold-C guard with bounded damage reduction.
- [x] CharacterStatBlock, EquipmentDefinition and EquipmentLoadout resources.
- [x] CharacterBuildRules for derived health, attack, defense, range and speed.
- [x] Kael's sword-cane and Victorian Trench Coat starting equipment data.
- [x] Runtime equipment replacement and unequip methods.
- [x] Health-percentage preservation when equipment changes maximum HP.
- [x] InventoryState ownership ledger with stack quantities and stack limits.
- [x] Equipment ownership is independent of equipped slots; equipped items remain owned.
- [x] Player controller seeds ownership for starting equipped gear.
- [x] Equipping an item requires ownership.
- [x] Removing an equipped item through the player inventory API is rejected.
- [x] GameState save schema v2 includes inventory data.
- [x] Schema v1 saves migrate to v2 with empty inventory while retaining level and experience.
- [x] SaveManager retains a valid previous-schema save as backup before replacing it.
- [x] Headless test cases for inventory stacks, remove rules, round-trip serialization and save migration.
- [ ] Verify scripts parse and Resources import in Godot 4.8.
- [ ] Execute the expanded headless test harness in Godot 4.8.
- [ ] Verify inventory ownership, equipment restrictions and save migration on Windows.

## Current limitations
- All character visuals are temporary geometric greyboxes.
- HUD and game-over/retry are greybox UI.
- Inventory has no visual panel, grid, item icons, filters or drag/drop yet.
- Loot pickups, consumables, crafting, trading and quest reward integration are not implemented.
- Equipment is not yet restored from save data into the live player loadout.
- SaveManager remains a local service and is not integrated into the active gameplay loop.
- The game follows Freeze World: no simulation advances while the application is closed.
- No claim of successful runtime testing until validated in Godot 4.8 on Windows.

## Next implementation priorities
1. Validate inventory model and schema migration in Godot 4.8.
2. Add an inventory screen and item inspection/equip actions.
3. Connect safe save/load with live player state.
4. Add loot pickups and quest reward integration.
5. Add XP/level progression as a separate tested milestone.
