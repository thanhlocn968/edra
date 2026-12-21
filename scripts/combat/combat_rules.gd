extends RefCounted
class_name CombatRules

## Deterministic combat math shared by real-time combat and future simulations.
static func calculate_damage(attack_power: int, defense: int) -> int:
	var power: int = maxi(0, attack_power)
	if power == 0:
		return 0
	var mitigated: int = int(floor(float(maxi(0, defense)) * 0.5))
	return maxi(1, power - mitigated)

static func apply_damage(state: CombatantState, raw_damage: int) -> int:
	if state == null or not state.is_alive():
		return 0
	var applied: int = mini(state.health, maxi(0, raw_damage))
	state.health -= applied
	return applied
