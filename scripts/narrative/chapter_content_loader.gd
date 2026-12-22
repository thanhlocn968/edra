extends RefCounted
class_name ChapterContentLoader

## Converts validated chapter data into existing runtime Resources.
## It does not create scenes, spawn NPCs, execute world events, or approve canon.

const Validator = preload("res://scripts/narrative/chapter_content_validator.gd")

static func build_quest_catalog(manifest: Dictionary, locale: String = "en") -> QuestCatalog:
	if not Validator.validate_manifest(manifest).is_empty():
		return null
	var catalog := QuestCatalog.new()
	var localization: Dictionary = _as_dictionary(manifest.get("localization", {}))
	for raw_quest in manifest.get("quests", []):
		var quest := QuestDefinition.new()
		quest.quest_id = StringName(str(raw_quest.get("quest_id", "")))
		quest.display_name = _resolve_text(raw_quest.get("display_name_key", ""), localization, locale, str(raw_quest.get("display_name", "")))
		quest.description = _resolve_text(raw_quest.get("narrative_summary_key", ""), localization, locale, str(raw_quest.get("description", "")))
		quest.prerequisite_quest_ids.clear()
		for prerequisite in raw_quest.get("prerequisite_quest_ids", []):
			quest.prerequisite_quest_ids.append(StringName(str(prerequisite)))
		quest.reward_item_id = StringName(str(raw_quest.get("reward_item_id", "")))
		quest.reward_item_quantity = int(raw_quest.get("reward_item_quantity", 0))
		quest.experience_reward = int(raw_quest.get("experience_reward", 0))
		for raw_objective in raw_quest.get("objectives", []):
			var objective := QuestObjectiveDefinition.new()
			objective.objective_id = StringName(str(raw_objective.get("objective_id", "")))
			objective.event_type = StringName(str(raw_objective.get("event_type", "")))
			objective.target_id = StringName(str(raw_objective.get("target_id", "")))
			objective.title = _resolve_text(raw_objective.get("title_key", ""), localization, locale, str(raw_objective.get("title", "")))
			objective.description = _resolve_text(raw_objective.get("description_key", ""), localization, locale, str(raw_objective.get("description", "")))
			objective.required_count = int(raw_objective.get("required_count", 1))
			quest.objectives.append(objective)
		quest.dialogue_nodes = _build_dialogue_nodes(raw_quest.get("dialogue_nodes", []), localization, locale)
		catalog.quests.append(quest)
	return catalog

static func build_npc_dialogue(npc_entry: Dictionary, localization: Dictionary = {}, locale: String = "en") -> Array[QuestDialogueNodeDefinition]:
	return _build_dialogue_nodes(npc_entry.get("dialogue_nodes", []), localization, locale)

static func _build_dialogue_nodes(raw_nodes: Array, localization: Dictionary = {}, locale: String = "en") -> Array[QuestDialogueNodeDefinition]:
	var nodes: Array[QuestDialogueNodeDefinition] = []
	for raw_node in raw_nodes:
		if not raw_node is Dictionary:
			continue
		var node := QuestDialogueNodeDefinition.new()
		node.node_id = StringName(str(raw_node.get("node_id", "")))
		node.speaker_text = _resolve_text(raw_node.get("text_key", ""), localization, locale, str(raw_node.get("speaker_text", "")))
		node.required_fact_ids = _string_name_array(raw_node.get("required_fact_ids", []))
		node.revealed_fact_ids = _string_name_array(raw_node.get("revealed_fact_ids", []))
		for raw_choice in raw_node.get("choices", []):
			if not raw_choice is Dictionary:
				continue
			var choice := QuestDialogueChoiceDefinition.new()
			choice.choice_id = StringName(str(raw_choice.get("choice_id", "")))
			choice.display_text = _resolve_text(raw_choice.get("text_key", ""), localization, locale, str(raw_choice.get("display_text", "")))
			choice.next_node_id = StringName(str(raw_choice.get("next_node_id", "")))
			choice.consequence_flags = _dictionary_copy(raw_choice.get("consequence_flags", {}))
			choice.relationship_changes = _dictionary_copy(raw_choice.get("relationship_changes", {}))
			choice.faction_influence_changes = _dictionary_copy(raw_choice.get("faction_influence_changes", {}))
			choice.world_state_changes = _dictionary_copy(raw_choice.get("world_state_changes", {}))
			node.choices.append(choice)
		nodes.append(node)
	return nodes

static func _resolve_text(key_value: Variant, localization: Dictionary, locale: String, fallback: String) -> String:
	var key := str(key_value)
	if key.is_empty():
		return fallback
	var preferred: Dictionary = _as_dictionary(localization.get(locale, {}))
	if preferred.has(key) and not str(preferred[key]).strip_edges().is_empty():
		return str(preferred[key])
	var english: Dictionary = _as_dictionary(localization.get("en", {}))
	if english.has(key) and not str(english[key]).strip_edges().is_empty():
		return str(english[key])
	return fallback if not fallback.is_empty() else key

static func _string_name_array(value: Variant) -> Array[StringName]:
	var result: Array[StringName] = []
	if not value is Array:
		return result
	for entry in value:
		var identifier := StringName(str(entry).strip_edges())
		if not identifier.is_empty() and not result.has(identifier):
			result.append(identifier)
	return result

static func _dictionary_copy(value: Variant) -> Dictionary:
	return value.duplicate(true) if value is Dictionary else {}

static func _as_dictionary(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}
