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
