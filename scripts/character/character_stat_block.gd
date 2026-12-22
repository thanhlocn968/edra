extends Resource
class_name CharacterStatBlock

## Base combat and movement values before equipment modifiers are applied.
@export_range(1, 999999, 1) var max_health: int = 100
@export_range(0, 999999, 1) var attack_power: int = 12
@export_range(0, 999999, 1) var defense: int = 0
@export_range(1.0, 1000.0, 0.5) var attack_range: float = 38.0
@export_range(1.0, 2000.0, 1.0) var move_speed: float = 220.0
