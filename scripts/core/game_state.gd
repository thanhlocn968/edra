extends RefCounted
class_name GameState

## Minimal serializable runtime state. Static game definitions belong in Resources.

const CURRENT_SCHEMA_VERSION: int = 1

var schema_version: int = CURRENT_SCHEMA_VERSION
var player_level: int = 1
var experience: int = 0

func to_dictionary() -> Dictionary:
	return {
		"schema_version": schema_version,
		"player_level": player_level,
		"experience": experience
	}

static func from_dictionary(data: Dictionary) -> GameState:
	if int(data.get("schema_version", -1)) != CURRENT_SCHEMA_VERSION:
		push_error("Unsupported save schema version.")
		return null
	var state := GameState.new()
	state.player_level = maxi(1, int(data.get("player_level", 1)))
	state.experience = maxi(0, int(data.get("experience", 0)))
	return state
