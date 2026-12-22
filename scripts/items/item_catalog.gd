extends RefCounted
class_name ItemCatalog

const ITEM_PATHS: Dictionary = {
	"ashen_shard": "res://resources/items/ashen_shard.tres"
}

static func load_item(item_id: StringName) -> ItemDefinition:
	var path: String = String(ITEM_PATHS.get(String(item_id), ""))
	if path.is_empty():
		return null
	return load(path) as ItemDefinition

static func get_max_stack(item_id: StringName) -> int:
	var definition := load_item(item_id)
	return definition.max_stack if definition != null else 0
