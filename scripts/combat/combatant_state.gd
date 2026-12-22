extends RefCounted
class_name CombatantState

## Mutable combat values. Static balance data belongs in Resources.
var max_health: int = 100
var health: int = 100
var attack_power: int = 10
var defense: int = 0

func setup(p_max_health: int, p_attack: int, p_defense: int) -> void:
	max_health = maxi(1, p_max_health)
	health = max_health
	attack_power = maxi(0, p_attack)
	defense = maxi(0, p_defense)

func is_alive() -> bool:
	return health > 0
