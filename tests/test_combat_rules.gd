extends SceneTree

## Run with:
## godot --headless --path . --script res://tests/test_combat_rules.gd
func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures: int = 0
	failures += _expect_equal("positive attack without defense", CombatRules.calculate_damage(12, 0), 12)
	failures += _expect_equal("odd defense rounds mitigation down", CombatRules.calculate_damage(12, 3), 11)
	failures += _expect_equal("high defense cannot reduce positive hit below one", CombatRules.calculate_damage(5, 100), 1)
	failures += _expect_equal("zero attack deals zero damage", CombatRules.calculate_damage(0, 0), 0)
	failures += _expect_equal("negative attack deals zero damage", CombatRules.calculate_damage(-5, 0), 0)

	failures += _expect_equal("guard reduces a 10 damage hit by 60 percent", CombatRules.calculate_guarded_damage(10, 0, 0.60), 4)
	failures += _expect_equal("guard applies after defense mitigation", CombatRules.calculate_guarded_damage(12, 4, 0.60), 4)
	failures += _expect_equal("guard cannot turn zero damage into damage", CombatRules.calculate_guarded_damage(0, 0, 0.60), 0)
	failures += _expect_equal("guard reduction is capped below total immunity", CombatRules.calculate_guarded_damage(10, 0, 1.0), 1)
	failures += _expect_equal("health percentage remains stable when max health changes", CharacterBuildRules.preserve_health_ratio(55, 110, 100), 50)
	failures += _expect_equal("full health remains full after equipment changes", CharacterBuildRules.preserve_health_ratio(110, 110, 120), 120)
	failures += _expect_equal("zero health remains zero after equipment changes", CharacterBuildRules.preserve_health_ratio(0, 110, 120), 0)

	var inventory := InventoryState.new()
	failures += _expect_equal("add item grants requested quantity", inventory.add_item(&"ashen_shard", 20, 99), 20)
	failures += _expect_equal("inventory stores quantity", inventory.get_quantity(&"ashen_shard"), 20)
	failures += _expect_equal("inventory recognizes owned item", inventory.has_item(&"ashen_shard", 20), true)
	failures += _expect_equal("inventory item lookup ignores surrounding whitespace", inventory.get_quantity(&" ashen_shard "), 20)
	failures += _expect_equal("inventory stack respects max stack", inventory.add_item(&"ashen_shard", 90, 99), 79)
	failures += _expect_equal("inventory stack is capped at maximum", inventory.get_quantity(&"ashen_shard"), 99)
	failures += _expect_equal("unique equipment grants one copy", inventory.add_item(&"kael_sword_cane", 2, 1), 1)
	failures += _expect_equal("unique equipment cannot stack", inventory.add_item(&"kael_sword_cane", 1, 1), 0)
	failures += _expect_equal("remove rejects insufficient quantity", inventory.remove_item(&"ashen_shard", 100), false)
	failures += _expect_equal("remove subtracts requested quantity", inventory.remove_item(&"ashen_shard", 4), true)
	failures += _expect_equal("remove updates item quantity", inventory.get_quantity(&"ashen_shard"), 95)
	failures += _expect_equal("invalid item id cannot be added", inventory.add_item(&"", 1, 99), 0)
	failures += _expect_equal("zero quantity cannot be added", inventory.add_item(&"invalid_zero", 0, 99), 0)
	failures += _expect_equal("inventory total counts stack quantities", inventory.get_total_item_count(), 96)

	var restored_inventory := InventoryState.from_dictionary(inventory.to_dictionary())
	failures += _expect_equal("inventory serialization preserves item quantity", restored_inventory.get_quantity(&"ashen_shard"), 95)
	failures += _expect_equal("inventory serialization preserves unique equipment", restored_inventory.get_quantity(&"kael_sword_cane"), 1)

	var migrated_state := GameState.from_dictionary({
		"schema_version": 1,
		"player_level": 4,
		"experience": 125
	})
	failures += _expect_equal("schema v1 save migrates", migrated_state != null, true)
	if migrated_state != null:
		failures += _expect_equal("schema migration preserves player level", migrated_state.player_level, 4)
		failures += _expect_equal("schema migration preserves experience", migrated_state.experience, 125)
		failures += _expect_equal("schema migration starts with empty inventory", migrated_state.inventory.get_unique_item_count(), 0)
		failures += _expect_equal("migrated state uses current schema", migrated_state.schema_version, GameState.CURRENT_SCHEMA_VERSION)

	var populated_state := GameState.new()
	populated_state.player_level = 7
	populated_state.experience = 640
	populated_state.inventory.add_item(&"ashen_shard", 31, 99)
	var restored_state := GameState.from_dictionary(populated_state.to_dictionary())
	failures += _expect_equal("schema v2 save restores", restored_state != null, true)
	if restored_state != null:
		failures += _expect_equal("schema v2 preserves player level", restored_state.player_level, 7)
		failures += _expect_equal("schema v2 preserves experience", restored_state.experience, 640)
		failures += _expect_equal("schema v2 preserves inventory", restored_state.inventory.get_quantity(&"ashen_shard"), 31)

	failures += _expect_equal("future save schema is rejected", GameState.from_dictionary({"schema_version": 999}) == null, true)

	var legacy_v2 := GameState.from_dictionary({
		"schema_version": 2,
		"player_level": 5,
		"experience": 210,
		"inventory": {"item_quantities": {"ashen_shard": 8}, "stack_limits": {"ashen_shard": 99}}
	})
	failures += _expect_equal("schema v2 save migrates to v3", legacy_v2 != null, true)
	if legacy_v2 != null:
		failures += _expect_equal("schema v2 migration preserves inventory", legacy_v2.inventory.get_quantity(&"ashen_shard"), 8)
		failures += _expect_equal("schema v2 migration marks loadout as legacy", legacy_v2.has_equipment_snapshot, false)

	var sword_definition := EquipmentCatalog.load_item(&"kael_sword_cane")
	var coat_definition := EquipmentCatalog.load_item(&"victorian_trench_coat")
	failures += _expect_equal("equipment catalog resolves sword-cane", sword_definition != null, true)
	failures += _expect_equal("equipment catalog resolves trench coat", coat_definition != null, true)
	failures += _expect_equal("equipment catalog rejects unknown IDs", EquipmentCatalog.load_item(&"unknown_relic") == null, true)
	failures += _expect_equal("equipment catalog maps armor slot", EquipmentCatalog.expected_slot_for_key("armor"), EquipmentDefinition.Slot.ARMOR)

	var save_roundtrip := GameState.new()
	save_roundtrip.player_level = 6
	save_roundtrip.experience = 455
	save_roundtrip.player_health = 73
	save_roundtrip.inventory.add_item(&"ashen_shard", 14, 99)
	save_roundtrip.equipped_item_ids = {"weapon": "kael_sword_cane", "armor": "victorian_trench_coat"}
	var loaded_roundtrip := GameState.from_dictionary(save_roundtrip.to_dictionary())
	failures += _expect_equal("schema v3 state round-trips", loaded_roundtrip != null, true)
	if loaded_roundtrip != null:
		failures += _expect_equal("schema v3 preserves health", loaded_roundtrip.player_health, 73)
		failures += _expect_equal("schema v3 preserves weapon ID", loaded_roundtrip.equipped_item_ids.get("weapon", ""), "kael_sword_cane")
		failures += _expect_equal("schema v3 preserves armor ID", loaded_roundtrip.equipped_item_ids.get("armor", ""), "victorian_trench_coat")
		failures += _expect_equal("schema v3 preserves inventory quantity", loaded_roundtrip.inventory.get_quantity(&"ashen_shard"), 14)

	var save_manager := SaveManager.new()
	save_manager.save_path = "user://elyndra_ci_roundtrip_save.json"
	save_manager.backup_path = "user://elyndra_ci_roundtrip_backup.json"
	save_manager.temp_path = "user://elyndra_ci_roundtrip_temp.json"
	var first_save := GameState.new()
	first_save.player_level = 3
	first_save.experience = 90
	first_save.player_health = 61
	first_save.inventory.add_item(&"ashen_shard", 7, 99)
	failures += _expect_equal("SaveManager writes a valid save", save_manager.save_state(first_save), true)
	var disk_state := save_manager.load_state()
	failures += _expect_equal("SaveManager reads its saved state", disk_state != null, true)
	if disk_state != null:
		failures += _expect_equal("disk save preserves player health", disk_state.player_health, 61)
		failures += _expect_equal("disk save preserves inventory", disk_state.inventory.get_quantity(&"ashen_shard"), 7)

	var second_save := GameState.new()
	second_save.player_level = 4
	second_save.player_health = 42
	second_save.inventory.add_item(&"ashen_shard", 2, 99)
	failures += _expect_equal("SaveManager replaces an existing save", save_manager.save_state(second_save), true)
	var corrupt_file := FileAccess.open(save_manager.save_path, FileAccess.WRITE)
	if corrupt_file != null:
		corrupt_file.store_string("{corrupt-json")
		corrupt_file.close()
	var recovered_state := save_manager.load_state()
	failures += _expect_equal("SaveManager falls back to a valid backup", recovered_state != null, true)
	if recovered_state != null:
		failures += _expect_equal("backup restores the previous save", recovered_state.player_health, 61)
		failures += _expect_equal("backup retains previous inventory", recovered_state.inventory.get_quantity(&"ashen_shard"), 7)

	var kael_scene_for_save := load("res://scenes/player/kael.tscn") as PackedScene
	var kael_for_save := kael_scene_for_save.instantiate() as KaelController if kael_scene_for_save != null else null
	failures += _expect_equal("Kael scene instantiates for live save test", kael_for_save != null, true)
	if kael_for_save != null:
		get_root().add_child(kael_for_save)
		kael_for_save.inventory.add_item(&"ashen_shard", 30, 99)
		kael_for_save.health = 68
		var player_snapshot: GameState = kael_for_save.create_game_state()
		failures += _expect_equal("player snapshot stores current health", player_snapshot.player_health, 68)
		failures += _expect_equal("player snapshot stores current weapon", player_snapshot.equipped_item_ids.get("weapon", ""), "kael_sword_cane")
		kael_for_save.inventory.remove_item(&"ashen_shard", 20)
		kael_for_save.unequip_slot(EquipmentDefinition.Slot.WEAPON)
		kael_for_save.health = 10
		failures += _expect_equal("player snapshot restores live state", kael_for_save.restore_game_state(player_snapshot), true)
		failures += _expect_equal("live restore restores health", kael_for_save.health, 68)
		failures += _expect_equal("live restore restores inventory quantity", kael_for_save.inventory.get_quantity(&"ashen_shard"), 30)
		var restored_weapon_id: StringName = kael_for_save.starting_equipment.weapon.item_id if kael_for_save.starting_equipment.weapon != null else &""
		failures += _expect_equal("live restore resolves and equips sword-cane", restored_weapon_id, &"kael_sword_cane")
		failures += _expect_equal("live restore recalculates sword-cane attack", kael_for_save.attack_power, 15)

		var live_save_manager := SaveManager.new()
		live_save_manager.save_path = "user://elyndra_ci_live_player_save.json"
		live_save_manager.backup_path = "user://elyndra_ci_live_player_backup.json"
		live_save_manager.temp_path = "user://elyndra_ci_live_player_temp.json"
		failures += _expect_equal("SaveManager saves live player snapshot", live_save_manager.save_player(kael_for_save), true)
		kael_for_save.health = 9
		kael_for_save.inventory.remove_item(&"ashen_shard", 12)
		failures += _expect_equal("SaveManager restores live player snapshot", live_save_manager.load_player(kael_for_save), true)
		failures += _expect_equal("live SaveManager restores player health", kael_for_save.health, 68)
		failures += _expect_equal("live SaveManager restores inventory ownership", kael_for_save.inventory.get_quantity(&"ashen_shard"), 30)
		for cleanup_path in [live_save_manager.save_path, live_save_manager.backup_path, live_save_manager.temp_path]:
			if FileAccess.file_exists(cleanup_path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(cleanup_path))
		live_save_manager.free()

		var malicious_snapshot := GameState.new()
		malicious_snapshot.inventory.add_item(&"ashen_shard", 5, 99)
		malicious_snapshot.equipped_item_ids = {"weapon": "victorian_trench_coat", "armor": "unknown_relic"}
		failures += _expect_equal("restore rejects invalid or wrong-slot equipment IDs", kael_for_save.restore_game_state(malicious_snapshot), true)
		failures += _expect_equal("wrong-slot gear is not equipped as a weapon", kael_for_save.starting_equipment.weapon == null, true)
		failures += _expect_equal("unknown gear is not equipped", kael_for_save.starting_equipment.armor == null, true)
		kael_for_save.queue_free()

	for cleanup_path in [save_manager.save_path, save_manager.backup_path, save_manager.temp_path]:
		if FileAccess.file_exists(cleanup_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(cleanup_path))

	var inventory_scene := load("res://scenes/ui/inventory_panel.tscn") as PackedScene
	failures += _expect_equal("inventory panel scene loads", inventory_scene != null, true)

	var main_scene := load("res://scenes/main.tscn") as PackedScene
	failures += _expect_equal("main scene loads with SaveManager connected", main_scene != null, true)

	var kael_scene := load("res://scenes/player/kael.tscn") as PackedScene
	failures += _expect_equal("Kael scene loads for inventory ownership checks", kael_scene != null, true)
	if kael_scene != null:
		var kael := kael_scene.instantiate() as KaelController
		get_root().add_child(kael)
		failures += _expect_equal("starting sword-cane is owned", kael.inventory.has_item(&"kael_sword_cane"), true)
		failures += _expect_equal("starting trench coat is owned", kael.inventory.has_item(&"victorian_trench_coat"), true)
		failures += _expect_equal("equipped sword-cane cannot be removed from ownership", kael.remove_inventory_item(&"kael_sword_cane"), false)
		failures += _expect_equal("starting weapon can be unequipped", kael.unequip_slot(EquipmentDefinition.Slot.WEAPON), true)
		failures += _expect_equal("unequipped sword-cane remains owned", kael.inventory.has_item(&"kael_sword_cane"), true)
		failures += _expect_equal("unequipped sword-cane can be removed", kael.remove_inventory_item(&"kael_sword_cane"), true)
		failures += _expect_equal("unowned sword-cane cannot be equipped", kael.equip_item(load("res://resources/equipment/kael_sword_cane.tres") as EquipmentDefinition), false)
		kael.queue_free()

	var base_stats := load("res://resources/characters/kael_base_stats.tres") as CharacterStatBlock
	var loadout := load("res://resources/equipment/kael_starting_loadout.tres") as EquipmentLoadout
	failures += _expect_equal("Kael base stats resource loads", base_stats != null, true)
	failures += _expect_equal("Kael starting loadout resource loads", loadout != null, true)
	if base_stats != null and loadout != null:
		var derived: Dictionary = CharacterBuildRules.calculate(base_stats, loadout)
		failures += _expect_equal("starting equipment adds max health", derived["max_health"], 110)
		failures += _expect_equal("sword-cane adds attack power", derived["attack_power"], 15)
		failures += _expect_equal("trench coat adds defense", derived["defense"], 2)
		failures += _expect_equal("sword-cane adds attack range", derived["attack_range"], 40.0)
		failures += _expect_equal("equipment does not change base movement speed", derived["move_speed"], 220.0)
		failures += _expect_equal("starting loadout contains weapon and armor", loadout.get_equipped_items().size(), 2)

		var mutable_loadout := loadout.duplicate(true) as EquipmentLoadout
		var replacement_weapon := EquipmentDefinition.new()
		replacement_weapon.item_id = &"test_replacement_weapon"
		replacement_weapon.display_name = "Test Replacement Weapon"
		replacement_weapon.slot = EquipmentDefinition.Slot.WEAPON
		replacement_weapon.attack_power_bonus = 5
		failures += _expect_equal("replacement weapon equips", mutable_loadout.set_item(replacement_weapon), true)
		var replaced_stats: Dictionary = CharacterBuildRules.calculate(base_stats, mutable_loadout)
		failures += _expect_equal("same-slot weapon replaces rather than stacks", replaced_stats["attack_power"], 17)

		failures += _expect_equal("armor slot clears", mutable_loadout.clear_slot(EquipmentDefinition.Slot.ARMOR), true)
		var unarmored_stats: Dictionary = CharacterBuildRules.calculate(base_stats, mutable_loadout)
		failures += _expect_equal("unequipping armor removes health bonus", unarmored_stats["max_health"], 100)
		failures += _expect_equal("unequipping armor removes defense bonus", unarmored_stats["defense"], 0)

	var skill := load("res://resources/skills/heavy_strike.tres") as CombatSkillDefinition
	failures += _expect_equal("Heavy Strike resource loads", skill != null, true)
	if skill != null:
		failures += _expect_equal("Heavy Strike damage multiplier", skill.damage_multiplier, 2.0)
		failures += _expect_equal("Heavy Strike cooldown", skill.cooldown_seconds, 5.0)
		failures += _expect_equal("Heavy Strike range bonus", skill.range_bonus, 10.0)

	var state := CombatantState.new()
	state.setup(20, 8, 2)
	failures += _expect_equal("setup initializes health", state.health, 20)
	failures += _expect_equal("setup preserves attack", state.attack_power, 8)
	failures += _expect_equal("setup preserves defense", state.defense, 2)
	failures += _expect_equal("damage applies within health bound", CombatRules.apply_damage(state, 7), 7)
	failures += _expect_equal("health decreases after damage", state.health, 13)
	failures += _expect_equal("overkill is clamped to remaining health", CombatRules.apply_damage(state, 99), 13)
	failures += _expect_equal("health never becomes negative", state.health, 0)
	failures += _expect_equal("defeated combatant cannot take more damage", CombatRules.apply_damage(state, 5), 0)
	failures += _expect_equal("negative damage is ignored", CombatRules.apply_damage(_make_living_state(), -10), 0)

	if failures == 0:
		print("Combat rules tests passed.")
	else:
		push_error("Combat rules tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _make_living_state() -> CombatantState:
	var state := CombatantState.new()
	state.setup(10, 1, 0)
	return state

func _expect_equal(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
