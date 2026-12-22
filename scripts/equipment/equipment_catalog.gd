extends RefCounted
class_name EquipmentCatalog

## Central mapping from stable item IDs to immutable Godot Resource definitions.
const EQUIPMENT_PATHS: Dictionary = {
	"kael_sword_cane": "res://resources/equipment/kael_sword_cane.tres",
	"victorian_trench_coat": "res://resources/equipment/victorian_trench_coat.tres"
}

static func load_item(item_id: StringName) -> EquipmentDefinition:
	var path: String = String(EQUIPMENT_PATHS.get(String(item_id), ""))
	if path.is_empty():
		return null
	return load(path) as EquipmentDefinition

static func expected_slot_for_key(slot_key: String) -> int:
	match slot_key:
		"weapon":
			return EquipmentDefinition.Slot.WEAPON
		"armor":
			return EquipmentDefinition.Slot.ARMOR
		"accessory":
			return EquipmentDefinition.Slot.ACCESSORY
		_:
			return -1

static func slot_key_for_item(item: EquipmentDefinition) -> String:
	if item == null:
		return ""
	match item.slot:
		EquipmentDefinition.Slot.WEAPON:
			return "weapon"
		EquipmentDefinition.Slot.ARMOR:
			return "armor"
		EquipmentDefinition.Slot.ACCESSORY:
			return "accessory"
		_:
			return ""
