extends Resource
class_name EquipmentLoadout

@export var weapon: EquipmentDefinition
@export var armor: EquipmentDefinition
@export var accessory: EquipmentDefinition

func get_equipped_items() -> Array[EquipmentDefinition]:
	var items: Array[EquipmentDefinition] = []
	if weapon != null:
		items.append(weapon)
	if armor != null:
		items.append(armor)
	if accessory != null:
		items.append(accessory)
	return items

func set_item(item: EquipmentDefinition) -> bool:
	if item == null:
		return false
	match item.slot:
		EquipmentDefinition.Slot.WEAPON:
			weapon = item
		EquipmentDefinition.Slot.ARMOR:
			armor = item
		EquipmentDefinition.Slot.ACCESSORY:
			accessory = item
		_:
			return false
	return true

func clear_slot(slot: int) -> bool:
	match slot:
		EquipmentDefinition.Slot.WEAPON:
			weapon = null
		EquipmentDefinition.Slot.ARMOR:
			armor = null
		EquipmentDefinition.Slot.ACCESSORY:
			accessory = null
		_:
			return false
	return true
