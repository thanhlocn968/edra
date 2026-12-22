extends RefCounted
class_name InventoryState

## Serializable ownership ledger. Equipped gear remains owned; it is not duplicated.
var item_quantities: Dictionary = {}
var stack_limits: Dictionary = {}

func add_item(item_id: StringName, quantity: int = 1, max_stack: int = 99) -> int:
	var key: String = String(item_id).strip_edges()
	if key.is_empty() or quantity <= 0 or max_stack < 1:
		return 0

	var current: int = int(item_quantities.get(key, 0))
	var saved_limit: int = int(stack_limits.get(key, max_stack))
	var resolved_limit: int = maxi(1, mini(saved_limit, max_stack))
	var accepted: int = mini(quantity, maxi(0, resolved_limit - current))
	if accepted <= 0:
		return 0

	item_quantities[key] = current + accepted
	stack_limits[key] = resolved_limit
	return accepted

func remove_item(item_id: StringName, quantity: int = 1) -> bool:
	var key: String = String(item_id).strip_edges()
	if key.is_empty() or quantity <= 0:
		return false

	var current: int = int(item_quantities.get(key, 0))
	if current < quantity:
		return false

	var remaining: int = current - quantity
	if remaining == 0:
		item_quantities.erase(key)
		stack_limits.erase(key)
	else:
		item_quantities[key] = remaining
	return true

func get_quantity(item_id: StringName) -> int:
	return int(item_quantities.get(String(item_id).strip_edges(), 0))

func has_item(item_id: StringName, quantity: int = 1) -> bool:
	return quantity > 0 and get_quantity(item_id) >= quantity

func get_total_item_count() -> int:
	var total: int = 0
	for value in item_quantities.values():
		total += maxi(0, int(value))
	return total

func get_unique_item_count() -> int:
	return item_quantities.size()

func get_item_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for key in item_quantities.keys():
		ids.append(String(key))
	ids.sort()
	return ids

func clear() -> void:
	item_quantities.clear()
	stack_limits.clear()

func to_dictionary() -> Dictionary:
	return {
		"item_quantities": item_quantities.duplicate(true),
		"stack_limits": stack_limits.duplicate(true)
	}

static func from_dictionary(data: Dictionary) -> InventoryState:
	var state := InventoryState.new()
	var raw_quantities: Variant = data.get("item_quantities", {})
	var raw_limits: Variant = data.get("stack_limits", {})
	if not raw_quantities is Dictionary:
		return state
	if not raw_limits is Dictionary:
		raw_limits = {}

	for raw_key in raw_quantities.keys():
		var key: String = String(raw_key).strip_edges()
		var quantity: int = maxi(0, int(raw_quantities[raw_key]))
		var limit: int = maxi(1, int(raw_limits.get(key, 99)))
		if key.is_empty() or quantity <= 0:
			continue
		state.item_quantities[key] = mini(quantity, limit)
		state.stack_limits[key] = limit
	return state
