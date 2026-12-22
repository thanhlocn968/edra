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

	var inventory_scene := load("res://scenes/ui/inventory_panel.tscn") as PackedScene
	failures += _expect_equal("inventory panel scene loads", inventory_scene != null, true)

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
