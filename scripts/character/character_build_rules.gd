extends RefCounted
class_name CharacterBuildRules

## Pure stat calculation: base values plus one item per equipment slot.
static func calculate(base_stats: CharacterStatBlock, equipment: EquipmentLoadout) -> Dictionary:
	var result: Dictionary = {
		"max_health": 100,
		"attack_power": 10,
		"defense": 0,
		"attack_range": 38.0,
		"move_speed": 220.0
	}

	if base_stats != null:
		result["max_health"] = base_stats.max_health
		result["attack_power"] = base_stats.attack_power
		result["defense"] = base_stats.defense
		result["attack_range"] = base_stats.attack_range
		result["move_speed"] = base_stats.move_speed

	if equipment != null:
		for item in equipment.get_equipped_items():
			if item == null:
				continue
			result["max_health"] = int(result["max_health"]) + item.max_health_bonus
			result["attack_power"] = int(result["attack_power"]) + item.attack_power_bonus
			result["defense"] = int(result["defense"]) + item.defense_bonus
			result["attack_range"] = float(result["attack_range"]) + item.attack_range_bonus
			result["move_speed"] = float(result["move_speed"]) + item.move_speed_bonus

	result["max_health"] = maxi(1, int(result["max_health"]))
	result["attack_power"] = maxi(0, int(result["attack_power"]))
	result["defense"] = maxi(0, int(result["defense"]))
	result["attack_range"] = maxf(1.0, float(result["attack_range"]))
	result["move_speed"] = maxf(1.0, float(result["move_speed"]))
	return result

## Convert current health to a new maximum while preserving its percentage.
static func preserve_health_ratio(current_health: int, previous_max_health: int, new_max_health: int) -> int:
	var safe_previous_max: int = maxi(1, previous_max_health)
	var safe_new_max: int = maxi(1, new_max_health)
	var ratio: float = clampf(float(current_health) / float(safe_previous_max), 0.0, 1.0)
	return clampi(roundi(float(safe_new_max) * ratio), 0, safe_new_max)
