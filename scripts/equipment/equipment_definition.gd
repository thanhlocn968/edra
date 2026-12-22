extends Resource
class_name EquipmentDefinition

enum Slot {
	WEAPON,
	ARMOR,
	ACCESSORY
}

@export var item_id: StringName = &""
@export var display_name: String = "Unnamed Equipment"
@export var slot: Slot = Slot.WEAPON

## Flat modifiers applied to Kael's derived character statistics.
@export var max_health_bonus: int = 0
@export var attack_power_bonus: int = 0
@export var defense_bonus: int = 0
@export var attack_range_bonus: float = 0.0
@export var move_speed_bonus: float = 0.0
