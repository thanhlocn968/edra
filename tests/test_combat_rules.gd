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
