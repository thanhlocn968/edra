extends RefCounted
class_name GameState

## Versioned serializable runtime state. Static game definitions belong in Resources.
const CURRENT_SCHEMA_VERSION: int = 2
const OLDEST_SUPPORTED_SCHEMA_VERSION: int = 1

var schema_version: int = CURRENT_SCHEMA_VERSION
var player_level: int = 1
var experience: int = 0
var inventory: InventoryState = InventoryState.new()

func to_dictionary() -> Dictionary:
	return {
		"schema_version": CURRENT_SCHEMA_VERSION,
		"player_level": player_level,
		"experience": experience,
		"inventory": inventory.to_dictionary() if inventory != null else InventoryState.new().to_dictionary()
	}

static func from_dictionary(data: Dictionary) -> GameState:
	var saved_schema: int = int(data.get("schema_version", -1))
	if saved_schema < OLDEST_SUPPORTED_SCHEMA_VERSION or saved_schema > CURRENT_SCHEMA_VERSION:
		push_error("Unsupported save schema version.")
		return null

	var state := GameState.new()
	state.schema_version = CURRENT_SCHEMA_VERSION
	state.player_level = maxi(1, int(data.get("player_level", 1)))
	state.experience = maxi(0, int(data.get("experience", 0)))

	# Schema v1 predates inventory ownership. Missing inventory migrates to an empty ledger.
	var raw_inventory: Variant = data.get("inventory", {})
	if raw_inventory is Dictionary:
		state.inventory = InventoryState.from_dictionary(raw_inventory)
	return state
