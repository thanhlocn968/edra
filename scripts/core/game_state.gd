extends RefCounted
class_name GameState

## Versioned runtime snapshot. Static item definitions remain in Godot Resources.
const CURRENT_SCHEMA_VERSION: int = 12
const OLDEST_SUPPORTED_SCHEMA_VERSION: int = 1

var schema_version: int = CURRENT_SCHEMA_VERSION
var player_level: int = 1
## Current progress toward the next level, not lifetime accumulated XP.
var experience: int = 0
var player_health: int = 100
var inventory: InventoryState = InventoryState.new()
var equipped_item_ids: Dictionary = {}
var claimed_quest_ids: Array[String] = []
var quest_progress: Dictionary = {}
var interacted_world_ids: Array[String] = []
var npc_relationship_scores: Dictionary = {}
var faction_influence_scores: Dictionary = {}
var world_state_flags: Dictionary = {}
var npc_dialogue_progress: Dictionary = {}
var story_fact_ids: Array[String] = []
var world_event_ids: Array[String] = []
## False for legacy v1/v2 saves, which did not store a character loadout snapshot.
var has_equipment_snapshot: bool = true

func to_dictionary() -> Dictionary:
	return {
		"schema_version": CURRENT_SCHEMA_VERSION,
		"player_level": player_level,
		"experience": experience,
		"player_health": player_health,
		"inventory": inventory.to_dictionary() if inventory != null else InventoryState.new().to_dictionary(),
		"equipped_item_ids": equipped_item_ids.duplicate(true),
		"claimed_quest_ids": claimed_quest_ids.duplicate(),
		"quest_progress": quest_progress.duplicate(true),
		"interacted_world_ids": interacted_world_ids.duplicate(),
		"npc_relationship_scores": npc_relationship_scores.duplicate(true),
		"faction_influence_scores": faction_influence_scores.duplicate(true),
		"world_state_flags": world_state_flags.duplicate(true),
		"npc_dialogue_progress": npc_dialogue_progress.duplicate(true),
		"story_fact_ids": story_fact_ids.duplicate(),
		"world_event_ids": world_event_ids.duplicate()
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

	var raw_inventory: Variant = data.get("inventory", {})
	if raw_inventory is Dictionary:
		state.inventory = InventoryState.from_dictionary(raw_inventory)

	state.has_equipment_snapshot = saved_schema >= 3
	if state.has_equipment_snapshot:
		state.player_health = maxi(0, int(data.get("player_health", 100)))
		var raw_equipped: Variant = data.get("equipped_item_ids", {})
		if raw_equipped is Dictionary:
			for raw_slot in raw_equipped.keys():
				var slot_key: String = String(raw_slot)
				var item_id: String = String(raw_equipped[raw_slot]).strip_edges()
				if EquipmentCatalog.expected_slot_for_key(slot_key) >= 0 and not item_id.is_empty():
					state.equipped_item_ids[slot_key] = item_id
	else:
		state.player_health = 100
		state.equipped_item_ids.clear()

	if saved_schema >= 4:
		var raw_claimed: Variant = data.get("claimed_quest_ids", [])
		if raw_claimed is Array:
			for raw_id in raw_claimed:
				var quest_id: String = String(raw_id).strip_edges()
				if not quest_id.is_empty() and not state.claimed_quest_ids.has(quest_id):
					state.claimed_quest_ids.append(quest_id)

	if saved_schema >= 5:
		var raw_progress: Variant = data.get("quest_progress", {})
		if raw_progress is Dictionary:
			state.quest_progress = raw_progress.duplicate(true)

	if saved_schema >= 6:
		var raw_interacted: Variant = data.get("interacted_world_ids", [])
		if raw_interacted is Array:
			for raw_id in raw_interacted:
				var target_id: String = String(raw_id).strip_edges()
				if not target_id.is_empty() and not state.interacted_world_ids.has(target_id):
					state.interacted_world_ids.append(target_id)
	if saved_schema >= 7:
		var raw_relationships: Variant = data.get("npc_relationship_scores", {})
		if raw_relationships is Dictionary:
			for raw_npc_id in raw_relationships.keys():
				var npc_id: String = String(raw_npc_id).strip_edges()
				if npc_id.is_empty():
					continue
				state.npc_relationship_scores[npc_id] = clampi(int(raw_relationships[raw_npc_id]), -100, 100)
	if saved_schema >= 8:
		var raw_influence: Variant = data.get("faction_influence_scores", {})
		if raw_influence is Dictionary:
			for raw_faction_id in raw_influence.keys():
				var faction_id: String = String(raw_faction_id).strip_edges()
				if faction_id.is_empty():
					continue
				state.faction_influence_scores[faction_id] = clampi(int(raw_influence[raw_faction_id]), 0, 100)
	if saved_schema >= 9:
		var raw_world_flags: Variant = data.get("world_state_flags", {})
		if raw_world_flags is Dictionary:
			for raw_flag_id in raw_world_flags.keys():
				var flag_id: String = String(raw_flag_id).strip_edges()
				var flag_value: Variant = raw_world_flags[raw_flag_id]
				if flag_id.is_empty():
					continue
				if flag_value is bool or flag_value is int or flag_value is float or flag_value is String:
					state.world_state_flags[flag_id] = flag_value
	if saved_schema >= 10:
		var raw_npc_dialogue: Variant = data.get("npc_dialogue_progress", {})
		if raw_npc_dialogue is Dictionary:
			state.npc_dialogue_progress = raw_npc_dialogue.duplicate(true)
	if saved_schema >= 11:
		var raw_story_facts: Variant = data.get("story_fact_ids", [])
		if raw_story_facts is Array:
			for raw_fact_id in raw_story_facts:
				var fact_id := str(raw_fact_id).strip_edges()
				if not fact_id.is_empty() and not state.story_fact_ids.has(fact_id):
					state.story_fact_ids.append(fact_id)
	if saved_schema >= 12:
		var raw_world_events: Variant = data.get("world_event_ids", [])
		if raw_world_events is Array:
			for raw_event_id in raw_world_events:
				var event_id := str(raw_event_id).strip_edges()
				if not event_id.is_empty() and not state.world_event_ids.has(event_id):
					state.world_event_ids.append(event_id)
	return state
